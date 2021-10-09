{ config, pkgs, ... }:

let
  secrets = import (../secrets.nix);
in
{
  nixpkgs.config.allowUnfree = true;

  i18n.defaultLocale = "en_US.UTF-8";
  time.timeZone = "UTC";

  nix = {
    package = pkgs.nixUnstable;
    gc = {
      automatic = true;
      dates = "daily";
      options = "--delete-older-than 1d";
    };
    extraOptions = "experimental-features = nix-command flakes";
  };

  environment.systemPackages = with pkgs; [
    git
    neovim

    # dotfiles and misc niceness
    chezmoi
    ripgrep
    exa
    broot
    fzf
    jq
    gitAndTools.delta
    bat
    fd
    diskonaut
    keychain

    # misc utilities
    htop
    ldns # drill
    tmux
    nix-tree
    atuin
  ];

  users = {
    mutableUsers = false;

    users = {
      root = {
        shell = pkgs.zsh;
      };
      k900 = {
        isNormalUser = true;
        hashedPassword = secrets.userPasswordHash;
        extraGroups = [ "wheel" ];
        shell = pkgs.zsh;
      };
    };
  };

  programs.zsh.enable = true;
}
