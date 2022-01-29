{ pkgs, inputs, ... }:
{
  environment.systemPackages = with pkgs; [
    git
    gitAndTools.delta
    micro

    # dotfiles
    chezmoi
    ripgrep
    exa
    bat
    fd
    jq

    # utils
    htop
    ldns # drill
    tmux
    nix-tree
  ];

  programs.zsh.enable = true;
}
