.PHONY: deploy init

deploy:
	nixops deploy -j12 --show-trace --option tarball-ttl 0 --allow-reboot

init:
	nixops create ./deployment.nix -d konata
