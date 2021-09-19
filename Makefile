.PHONY: update deploy deploy-native init
.DEFAULT_GOAL := deploy

update:
	nix-channel --update

deploy: update
	nixops deploy -j12 --show-trace --option tarball-ttl 0

deploy-native: update
	nixops deploy -j0 --include yui --show-trace --option tarball-ttl 0 --option builders 'ssh://root@yui.local aarch64-linux - 4 1000'

init:
	nixops create ./deployment.nix -d konata
