#!/bin/bash

# PURPOSE:  Install Copilot CLI.

URL='https://github.com/github/copilot-cli/releases/latest/download/copilot-linux-x64.tar.gz'
SHA='https://github.com/github/copilot-cli/releases/latest/download/SHA256SUMS.txt'

################################################################################

self=$(realpath -e "${BASH_SOURCE[0]}")
selfdir=$(dirname "$self")
# shellcheck source=./__common.sh
source "${selfdir}/__common.sh"
init

################################################################################

tar=$(basename "$URL")
printf -v tar '%q' "$tar"

curl -fsSL "$URL" -o "$tar"
curl -fsSL "$SHA" -o checksum
grep "$tar\$" checksum > "${tar}.sha256"
sha256sum -c "${tar}.sha256" || error "Invalid checksum"

tar xf "$tar"

install -m 0755 -d ~/bin/
install -m 0755 copilot ~/bin/copilot
