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

    binaryCaches = [
      "https://nix-community.cachix.org"
      "https://cache.nixos.org/"
    ];

    binaryCachePublicKeys = [
      "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="
    ];

    # pin all the nixpkgs to the version in the flake
    extraOptions = let empty_registry = builtins.toFile "empty-flake-registry.json" ''{"flakes":[],"version":2}''; in
      ''
        experimental-features = nix-command flakes
        narinfo-cache-negative-ttl = 0
        flake-registry = ${empty_registry}
      '';

    registry.nixpkgs.flake = inputs.nixpkgs;
    nixPath = [ "nixpkgs=${inputs.nixpkgs}" ];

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

  programs.zsh.enable = true;
}
