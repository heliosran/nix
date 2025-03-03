default: update deploy

deploy +TARGETS="konata,morgana,qb,index,bananya":
    @colmena apply --on {{TARGETS}} --nix-option max-jobs 4 --nix-option cores 16 --show-trace --verbose

update:
    @nix flake update --commit-lock-file

diff TARGET:
    @ssh {{TARGET}} nix profile diff-closures --profile /nix/var/nix/profiles/system

wat OPTION HOST="$(hostname)":
    @nix eval ".#nixosConfigurations.{{HOST}}.config.{{OPTION}}"

build-all +ARGS="":
    @colmena build --keep-result --nix-option max-jobs 4 --nix-option cores 16 --show-trace --verbose

push +ARGS="": (build-all ARGS)
    @cachix push 0uptime .gcroots/*

sd TARGET:
    @nom build ".#nixosConfigurations.{{TARGET}}.config.system.build.sdImage" --verbose -j4 --show-trace -L

provision:
    sudo ln -s {{justfile_directory()}}/flake.nix /etc/nixos/flake.nix
