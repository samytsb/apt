#!/usr/bin/env bash
# Says whether the last ten releases of Kubetaro have a package that the repository served at
# <url> does not hold yet, by their SHA-256: prints true or false.
#
#     ./is-new.sh <url>
set -euo pipefail

served=$(curl -fsSL "$1/dists/stable/main/binary-amd64/Packages" | sed -n 's/^SHA256: //p')
released=$(gh api "repos/samytsb/kubetaro/releases?per_page=10" --jq \
  '.[] | select(.draft or .prerelease | not) | .assets[] | select(.name | endswith(".deb")) | .digest | ltrimstr("sha256:")')
test -n "$released"
for package in $released; do
  if ! grep -qxF "$package" <<< "$served"; then
    echo true
    exit
  fi
done
echo false
