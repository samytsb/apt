#!/usr/bin/env bash
# Follows the README on a bare Ubuntu or Debian, as root in a container: adds the repository
# served at <url>, installs Kubetaro and removes it.
#
#     ./try.sh <url> [older version]
#
# With an older version of the repository, installs that one first and lets apt upgrade it.
set -euo pipefail
export DEBIAN_FRONTEND=noninteractive

url=$1
older=${2:-}
apt-get update -qq
apt-get install -y -qq --no-install-recommends ca-certificates wget > /dev/null

wget -qO /etc/apt/keyrings/kubetaro.asc "$url/kubetaro.asc"
wget -qO /etc/apt/sources.list.d/kubetaro.sources "$url/kubetaro.sources"
# The trial of this repository is served from the machine that runs it.
sed -i "s|^URIs: .*|URIs: $url|" /etc/apt/sources.list.d/kubetaro.sources
# A warning about the signature or the index is an error here.
apt-get update -qq -o APT::Update::Error-Mode=any 2>&1 | tee /tmp/update.txt
if [ -s /tmp/update.txt ]; then exit 1; fi

if [ -n "$older" ]; then
  apt-get install -y -qq --no-install-recommends "kubetaro=$older" > /dev/null
  test "$(dpkg-query -W -f '${Version}' kubetaro)" = "$older"
  apt-get upgrade -y -qq > /dev/null
else
  apt-get install -y -qq --no-install-recommends kubetaro > /dev/null
fi
newest=$(apt-cache madison kubetaro | head -1 | cut -d'|' -f2 | tr -d ' ')
installed=$(dpkg-query -W -f '${Version}' kubetaro)
echo "installed: $installed, newest: $newest"
test "$installed" = "$newest"
kubetaro --help > /tmp/help.txt
head -1 /tmp/help.txt
apt-get remove -y -qq kubetaro > /dev/null
test ! -e /usr/bin/kubetaro
