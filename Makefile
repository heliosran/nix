.PHONY: deploy init

deploy:
	nix-channel --update
	nixops deploy -j12 --show-trace --option tarball-ttl 0 --allow-reboot

init:
	nixops create ./deployment.nix -d konata
