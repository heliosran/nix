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
    if ("flake.lock" | path exists) { nix flake update }
    if ("Cargo.lock" | path exists) { cargo update }
    if ("pyproject.toml" | path exists) { poetry update -vvv --lock }
    if ("yarn.lock" | path exists) { yarn upgrade }
    if (".envrc" | path exists) { direnv reload }
    if (".pre-commit-config.yaml" | path exists) {
      pre-commit install
      pre-commit autoupdate
    }
    if (".git" | path exists) { git ci -m "chore: bump" }
}

alias code = win code
alias winget = win winget.exe

let-env EDITOR = 'micro'
