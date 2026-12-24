#!/usr/bin/env bash
# Makes the apt repository from Debian packages, and signs it with the only secret key of the
# gpg keyring:
#
#     ./build.sh <folder of packages> <site>
#
# The site is what GitHub Pages serves: the packages, their index, the public key and the
# source file that apt reads on the machine of a user.
set -euo pipefail

packages=$(realpath "$1")
site=$(realpath -m "$2")
here=$(realpath "$(dirname "$0")")
index=dists/stable/main/binary-amd64
umask 022

mkdir -p "$site/pool" "$site/$index/by-hash/SHA256"
for package in "$packages"/*.deb; do
  # dpkg-deb reads the name in the package: the release calls its files its own way.
  name=$(dpkg-deb --show --showformat='${Package}_${Version}_${Architecture}.deb' "$package")
  cp "$package" "$site/pool/$name"
done

cd "$site"
apt-ftparchive packages pool > "$index/Packages"
gzip -9 --keep --no-name "$index/Packages"
# By hash too: apt then never reads an index newer or older than its signature while the
# cache of GitHub Pages renews its files one by one.
for file in Packages Packages.gz; do
  cp "$index/$file" "$index/by-hash/SHA256/$(sha256sum "$index/$file" | cut -d' ' -f1)"
done

release=$(mktemp)
trap 'rm -f "$release"' EXIT
apt-ftparchive \
  -o APT::FTPArchive::Release::Origin=Kubetaro \
  -o APT::FTPArchive::Release::Label=Kubetaro \
  -o APT::FTPArchive::Release::Suite=stable \
  -o APT::FTPArchive::Release::Codename=stable \
  -o APT::FTPArchive::Release::Components=main \
  -o APT::FTPArchive::Release::Architectures=amd64 \
  -o APT::FTPArchive::Release::Acquire-By-Hash=yes \
  release dists/stable > "$release"
install -m 644 "$release" dists/stable/Release
gpg --batch --yes --digest-algo SHA512 --clearsign \
  --output dists/stable/InRelease dists/stable/Release
gpg --batch --yes --digest-algo SHA512 --armor --detach-sign \
  --output dists/stable/Release.gpg dists/stable/Release

gpg --batch --armor --export > kubetaro.asc
install -m 644 "$here/kubetaro.sources" "$here/index.html" .
