{ config, pkgs, ... }:

let
  secrets = import (./secrets.nix);
in
{
  imports = [
    ./base/acme.nix
    ./base/nginx.nix
    ./base/postgres.nix
    ./base/ssh.nix
    ./base/sysctl.nix

    ./applications/fileserver.nix
    ./applications/murmur.nix
    ./applications/netdata.nix
    ./applications/vaultwarden.nix
    ./applications/wireguard.nix

    ./applications/0uptime-api.nix
    ./applications/0uptime-ui.nix
    ./applications/chinatsu.nix

    ./applications/factorio.nix

    # ./utils/upgrade-postgres.nix
  ];

  nixpkgs.config.allowUnfree = true;

  # temporary, hopefully
  boot.kernelPackages = pkgs.linuxPackages_latest;

  i18n.defaultLocale = "en_US.UTF-8";
  time.timeZone = "UTC";

  nix.gc = {
    automatic = true;
    dates = "daily";
    options = "--delete-older-than 14d";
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
    procs

    # wtf
    perl

    # misc utilities
    htop
    ldns # drill
    tmux
    nix-tree
  ];

  services.journald.extraConfig = "SystemMaxUse=100M";

  users.users = {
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

  programs.zsh.enable = true;
}
