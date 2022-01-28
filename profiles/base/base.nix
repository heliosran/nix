{ pkgs, inputs, ... }:
{
  nixpkgs.config.allowUnfree = true;

  nix = {
    package = pkgs.nixFlakes;
    distributedBuilds = true;

    gc = {
      automatic = true;
      options = "--delete-older-than 1d";
    };

    # pin all the nixpkgs to the version in the flake
    registry = { nixpkgs.flake = inputs.nixpkgs; };
    nixPath = [ "nixpkgs=${inputs.nixpkgs}" ];

    settings = {
      trusted-users = [ "k900" ];
      show-trace = true;

      experimental-features = [ "nix-command" "flakes" ];

      builders-use-substitutes = true;

      substituters = [ "https://nix-community.cachix.org" ];
      trusted-public-keys = [
        "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="
      ];
    };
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

    # utils
    htop
    ldns # drill
    tmux
    nix-tree
  ];

  programs.zsh.enable = true;
}
