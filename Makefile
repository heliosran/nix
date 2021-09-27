.PHONY: update deploy deploy-native clean init
.DEFAULT_GOAL := deploy

update:
	nix-channel --update

deploy: update
	nixops deploy -j12 --show-trace --option tarball-ttl 0

deploy-native: update
	nixops deploy -j0 --include yui --show-trace --option tarball-ttl 0 --option builders 'ssh://root@yui.home aarch64-linux - 4 1000'

clean:
	nixops reboot
	nixops ssh-for-each 'nix-collect-garbage -d'
	nix-collect-garbage -d

init:
	nixops create -d konata
