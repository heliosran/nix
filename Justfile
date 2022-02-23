deploy +TARGETS=".": update
    @deploy {{TARGETS}} --keep-result -- --verbose -j12 --show-trace -L

update:
    @nix flake update

wat OPTION HOST="$(hostname)":
    @nix eval ".#nixosConfigurations.{{HOST}}.config.{{OPTION}}"
