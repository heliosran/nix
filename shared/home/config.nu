let-env config = {
  completions: { algorithm: "fuzzy" }
  cd: { abbreviations: true }
  show_banner: false
}

# all very WIP
alias ll = ls -la

def up [...args] {
    let realFlake = ("/etc/nixos/flake.nix" | path expand | path dirname)
    cd $realFlake

    git pull origin master --rebase

    if (".git/hooks/pre-commit" | path exists) {
      pre-commit install
    }

    nix flake update --commit-lock-file
    git push

    nixos-rebuild switch --flake $realFlake --use-remote-sudo $args
}

def win [...cmd] {
    with-env [PATH ($env.PATH | append $env.WSLPATH)] {
        nu -c ($cmd | str join ' ')
    }
}

def bump [] {
    pre-commit install
    if ("flake.lock" | path exists) { nix flake update }
    if ("Cargo.lock" | path exists) { cargo update }
    if ("pyproject.toml" | path exists) { poetry update -vvv --lock }
    if ("yarn.lock" | path exists) { yarn upgrade }
    if (".pre-commit-config.yaml" | path exists) { pre-commit autoupdate }
    if (".envrc" | path exists) { direnv reload }
    if (".git" | path exists) { git ci -m "chore: bump" }
}

alias code = win code
alias winget = win winget.exe

let-env EDITOR = 'micro'
