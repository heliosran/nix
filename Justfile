ARCANA_FLAGS := "--nix-option max-jobs 4 --nix-option cores 16 --show-trace --verbose --keep-result --no-gzip"

default: update deploy

deploy TARGETS="konata,miyuki,qb,index,bananya" +ARGS="":
    @arcana apply --on {{TARGETS}} {{ARCANA_FLAGS}} {{ARGS}}

update:
    @nix flake update --commit-lock-file

diff TARGET:
    @ssh {{TARGET}} nix profile diff-closures --profile /nix/var/nix/profiles/system

wat OPTION HOST="$(hostname)":
    @nix eval ".#nixosConfigurations.{{HOST}}.config.{{OPTION}}"

build-all +ARGS="":
    @arcana build {{ARCANA_FLAGS}} {{ARGS}}

push +ARGS="": (build-all ARGS)
    @cachix push 0uptime .gcroots/* .direnv/flake-profile-*

sd TARGET:
    @nom build ".#nixosConfigurations.{{TARGET}}.config.system.build.sdImage" --verbose -j4 --show-trace -L

provision:
    sudo ln -s {{justfile_directory()}}/flake.nix /etc/nixos/flake.nix
