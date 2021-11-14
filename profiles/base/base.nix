{ pkgs, ... }:
{
  nixpkgs.config.allowUnfree = true;

  nix = {
    package = pkgs.nixFlakes;
    distributedBuilds = true;
    gc = {
      automatic = true;
      options = "--delete-older-than 1d";
    };
    extraOptions = ''
      experimental-features = nix-command flakes
      narinfo-cache-negative-ttl = 0
    '';
    trustedUsers = [ "k900" ];
  };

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
    atuin

    # utils
    htop
    ldns # drill
    tmux
    nix-tree
  ];

  programs.zsh = {
    enable = true;
    enableCompletion = false;
  };
}
