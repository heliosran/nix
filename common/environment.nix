{ config, pkgs, agenix, ... }:

let
  keys = import ../keys.nix;
in
{
  imports = [
    agenix.nixosModules.age
  ];

  nixpkgs.config.allowUnfree = true;

  i18n.defaultLocale = "en_US.UTF-8";
  time.timeZone = "UTC";

  nix = {
    package = pkgs.nixUnstable;
    distributedBuilds = true;
    gc = {
      automatic = true;
      dates = "daily";
      options = "--delete-older-than 1d";
    };
    extraOptions = "experimental-features = nix-command flakes";
  };

  environment.systemPackages = with pkgs; [
    git
    gitAndTools.delta
    neovim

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

  services.openssh = {
    enable = true;
    passwordAuthentication = false;
    extraConfig = "AllowAgentForwarding yes";
  };

  age.secrets.password.file = ../secrets/password.age;

  users = {
    mutableUsers = false;

    users = {
      root = {
        shell = pkgs.zsh;
        openssh.authorizedKeys.keys = [ keys.k900 ];
      };
      k900 = {
        isNormalUser = true;
        passwordFile = "/run/secrets/password";
        extraGroups = [ "wheel" ];
        shell = pkgs.zsh;
        openssh.authorizedKeys.keys = [ keys.k900 ];
      };
    };
  };

  programs.zsh.enable = true;
}
