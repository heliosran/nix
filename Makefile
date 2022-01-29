.PHONY: update deploy
.DEFAULT_GOAL := deploy

update:
	nix flake update --commit-lock-file

deploy: update
	deploy . --keep-result -- --verbose -j12 --show-trace -L
