{ config, pkgs, ... }:

let
  secrets = import (./secrets.nix);
in
{
  imports = [
    /etc/nixos/hardware-configuration.nix
    ./machine.nix

    ./base/acme.nix
    ./base/nginx.nix
    ./base/postgres.nix
    ./base/ssh.nix
    ./base/sysctl.nix

    ./applications/bitwarden_rs.nix
    ./applications/fileserver.nix
    ./applications/murmur.nix
    ./applications/netdata.nix
    ./applications/wireguard.nix

    ./applications/0uptime-api.nix
    ./applications/0uptime-ui.nix
    ./applications/chinatsu.nix
  ];

  i18n.defaultLocale = "en_US.UTF-8";
  time.timeZone = "UTC";

  system = {
    autoUpgrade = {
      enable = true;
      # upgrade earlier to adjust for most of our users being in Eastern Europe
      dates = "02:30";
    };

    stateVersion = "20.03";
  };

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
    keychain
    gitAndTools.delta
    bat

    # misc utilities
    htop
  ];

  users.users = {
    root = {
      shell = pkgs.zsh;
    };
    k900 = {
      isNormalUser = true;
      hashedPassword = secrets.userPasswordHash;
      extraGroups = ["wheel"];
      shell = pkgs.zsh;
    };
  };

  programs.zsh.enable = true;
}

