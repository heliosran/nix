default: update deploy

deploy +TARGETS=".#konata .#yui .#qb":
    # FIXME: remove impure
    @deploy --targets {{TARGETS}} --keep-result --skip-checks -- --verbose -j12 --show-trace -L --impure

update:
    @nix flake update --commit-lock-file

diff TARGET:
    @ssh {{TARGET}} nix profile diff-closures --profile /nix/var/nix/profiles/system

wat OPTION HOST="$(hostname)":
    @nix eval ".#nixosConfigurations.{{HOST}}.config.{{OPTION}}"

push:
    @nom build ".#allMachines" --verbose -j12 --show-trace -L --out-link .deploy-gc/all-machines --keep-going --impure
    @cachix push 0uptime .deploy-gc/all-machines

sd TARGET:
    @nom build ".#nixosConfigurations.{{TARGET}}.config.system.build.sdImage" --verbose -j12 --show-trace -L
