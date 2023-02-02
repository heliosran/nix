default: update deploy

deploy +TARGETS=".#konata .#yui .#qb":
    @deploy --targets {{TARGETS}} --keep-result --skip-checks -- --verbose -j12 --show-trace -L --impure

update:
    @nix flake update --commit-lock-file

diff TARGET:
    @ssh {{TARGET}} nix profile diff-closures --profile /nix/var/nix/profiles/system

wat OPTION HOST="$(hostname)":
    @nix eval ".#nixosConfigurations.{{HOST}}.config.{{OPTION}}" --impure

push:
    @nom build ".#allMachines" --verbose -j12 --show-trace -L --impure --out-link .deploy-gc/all-machines --keep-going
    @cachix push 0uptime .deploy-gc/all-machines

sd TARGET:
    @nom build ".#nixosConfigurations.{{TARGET}}.config.system.build.sdImage" --verbose -j12 --show-trace -L --impure
