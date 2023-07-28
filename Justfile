default: update deploy

deploy +TARGETS=".#konata .#yui .#qb":
    @deploy --targets {{TARGETS}} --skip-checks -- --verbose -j12 --show-trace -L

update:
    @nix flake update --commit-lock-file

diff TARGET:
    @ssh {{TARGET}} nix profile diff-closures --profile /nix/var/nix/profiles/system

wat OPTION HOST="$(hostname)":
    @nix eval ".#nixosConfigurations.{{HOST}}.config.{{OPTION}}"

push:
    @nom build ".#allMachines" --verbose -j12 --show-trace -L --out-link .deploy-gc/all-machines --keep-going
    @nom develop --profile .deploy-gc/shell -c true
    @cachix push 0uptime .deploy-gc/all-machines .deploy-gc/shell

sd TARGET:
    @nom build ".#nixosConfigurations.{{TARGET}}.config.system.build.sdImage" --verbose -j12 --show-trace -L
