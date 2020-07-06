#!/bin/sh
set -eu
git fetch && git reset --hard origin/master
nixos-rebuild --upgrade --show-trace --option tarball-ttl 0 switch
