.PHONY: update deploy deploy-native clean init
.DEFAULT_GOAL := deploy

update:
	nix flake update

deploy: update
	nixops deploy -j12 --show-trace

deploy-native: update
	nixops deploy -j0 --include yui --show-trace --option builders 'ssh://root@yui.home aarch64-linux - 4 1000'

clean:
	nixops reboot
	nixops ssh-for-each 'nix-collect-garbage -d'
	nix-collect-garbage -d

init:
	nixops create -d konata
