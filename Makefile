.PHONY: update deploy deploy-native clean
.DEFAULT_GOAL := deploy

update:
	nix flake update

deploy: update
	deploy path:. --keep-result -- --verbose -j12 --show-trace --impure

deploy-native: update
	deploy path:.#yui --keep-result -- --verbose -j0 --show-trace --impure --option builders 'ssh://root@yui.home aarch64-linux - 4 1000'

clean:
	nix-collect-garbage -d
