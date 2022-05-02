default: update deploy

deploy +TARGETS=".":
    @deploy {{TARGETS}} --keep-result -- --verbose -j12 --show-trace -L --impure

update:
    @nix flake update --commit-lock-file

wat OPTION HOST="$(hostname)":
    @nix eval ".#nixosConfigurations.{{HOST}}.config.{{OPTION}}" --impure
