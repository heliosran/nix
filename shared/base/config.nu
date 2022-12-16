# for more information on themes see
# https://www.nushell.sh/book/coloring_and_theming.html
let dark_theme = {
    # color for nushell primitives
    separator: white
    leading_trailing_space_bg: { attr: n } # no fg, no bg, attr none effectively turns this off
    header: green_bold
    empty: blue
    bool: white
    int: white
    filesize: white
    duration: white
    date: white
    range: white
    float: white
    string: white
    nothing: white
    binary: white
    cellpath: white
    row_index: green_bold
    record: white
    list: white
    block: white
    hints: dark_gray

    # shapes are used to change the cli syntax highlighting
    shape_garbage: { fg: "#FFFFFF" bg: "#FF0000" attr: b}
    shape_binary: purple_bold
    shape_bool: light_cyan
    shape_int: purple_bold
    shape_float: purple_bold
    shape_range: yellow_bold
    shape_internalcall: cyan_bold
    shape_external: cyan
    shape_externalarg: green_bold
    shape_literal: blue
    shape_operator: yellow
    shape_signature: green_bold
    shape_string: green
    shape_string_interpolation: cyan_bold
    shape_datetime: cyan_bold
    shape_list: cyan_bold
    shape_table: blue_bold
    shape_record: cyan_bold
    shape_block: blue_bold
    shape_filepath: cyan
    shape_globpattern: cyan_bold
    shape_variable: purple
    shape_flag: blue_bold
    shape_custom: green
    shape_nothing: light_cyan
}

let-env config = {
  color_config: $dark_theme
  completions: { algorithm: "fuzzy" }
  cd: { abbreviations: true }
  show_banner: false

  hooks: {
    pre_prompt: [{
      code: "
        let direnv = (direnv export json | from json)
        let direnv = if ($direnv | length) == 1 { $direnv } else { {} }
        $direnv | load-env
      "
    }]
  }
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

    nixos-rebuild switch --flake $realFlake --impure --use-remote-sudo $args
}

def win [...cmd] {
    with-env [PATH ($env.PATH | append $env.WSLPATH)] {
        nu -c ($cmd | str collect ' ')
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

source ~/.cache/starship/init.nu
