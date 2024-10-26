default: update deploy

deploy +TARGETS=".#konata .#morgana .#qb .#index .#bananya":
    @deploy --targets {{TARGETS}} --skip-checks -- --verbose -j4 --show-trace -L

update:
    @nix flake update --commit-lock-file

diff TARGET:
    @ssh {{TARGET}} nix profile diff-closures --profile /nix/var/nix/profiles/system

wat OPTION HOST="$(hostname)":
    @nix eval ".#nixosConfigurations.{{HOST}}.config.{{OPTION}}"

build-all +ARGS="":
    @nom build ".#allMachines" --verbose -j4 --show-trace -L --out-link .deploy-gc/all-machines --keep-going {{ARGS}}
    
push +ARGS="": (build-all ARGS)
    @cachix push 0uptime .deploy-gc/all-machines

sd TARGET:
    @nom build ".#nixosConfigurations.{{TARGET}}.config.system.build.sdImage" --verbose -j4 --show-trace -L

iso:
    @nom build ".#nixosConfigurations.__iso.config.system.build.isoImage" --verbose -j4 --show-trace -L

provision:
    sudo ln -s {{justfile_directory()}}/flake.nix /etc/nixos/flake.nix
