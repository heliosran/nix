#!/bin/sh
set -eu
cd $(dirname $(readlink -f $0))
git fetch && git reset --hard origin/master
nixos-rebuild --upgrade --show-trace --option tarball-ttl 0 switch
