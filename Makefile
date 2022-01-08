.PHONY: update deploy deploy-native
.DEFAULT_GOAL := deploy

update:
	nix flake update --commit-lock-file

deploy: update
	deploy . --keep-result -- --verbose -j12 --show-trace -L --no-write-lock-file

deploy-native: update
	deploy .#yui --keep-result -- --verbose -j0 --show-trace --option builders 'ssh://root@yui.home aarch64-linux - 4 1000' -L --no-write-lock-file
