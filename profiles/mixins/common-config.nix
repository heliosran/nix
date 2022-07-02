{
  inputs,
  pkgs,
  lib,
  ...
}: let
  keys = import ../../keys.nix;
in {
  imports = [
    inputs.agenix.nixosModules.age
    inputs.home-manager.nixosModules.home-manager
  ];

  boot.initrd.systemd = {
    enable = true;
    emergencyAccess = true;

    # FIXME: HACKS!
    services = {
      kmod-static-nodes.unitConfig.ConditionFileNotEmpty = [
        ""
        "/lib/modules/%v/modules.devname"
      ];
      systemd-tmpfiles-setup-dev.wantedBy = ["sysinit.target"];
    };
  };

  i18n.defaultLocale = "en_US.UTF-8";

  services.openssh = {
    enable = true;
    passwordAuthentication = false;
    extraConfig = "AllowAgentForwarding yes";
  };

  nix = {
    distributedBuilds = true;

    gc = {
      automatic = true;
      options = "--delete-older-than 1d";
      dates = "daily";
    };

    settings = {
      trusted-users = ["k900"];
      show-trace = true;

      experimental-features = ["nix-command" "flakes"];

      builders-use-substitutes = true;
      log-lines = 9999;

      substituters = [
        "https://nix-community.cachix.org"
        "https://nixpkgs-unfree.cachix.org"
      ];
      trusted-public-keys = [
        "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="
        "nixpkgs-unfree.cachix.org-1:hqvoInulhbV4nJ9yJOEr+4wxhDV4xq2d1DK7S6Nj6rs="
      ];
    };
  };

  age.secrets.password.file = ../../secrets/password.age;

  users = {
    mutableUsers = false;

    users = {
      root = {
        shell = lib.mkOverride 999 pkgs.zsh;
        openssh.authorizedKeys.keys = [keys.k900];
      };
      k900 = {
        isNormalUser = true;
        passwordFile = "/run/agenix/password";
        extraGroups = ["wheel"];
        shell = pkgs.zsh;
        openssh.authorizedKeys.keys = [keys.k900];
        description = "Ilya K";
      };
    };
  };

  environment = {
    variables = {
      NIXPKGS_ALLOW_UNFREE = "1";
      RIPGREP_CONFIG_PATH = let
        ripgreprc = pkgs.writeTextFile {
        name = "ripgreprc";
        text = ''
          --smart-case
          --pretty
        '';
      };
      in "${ripgreprc}";
    };
    systemPackages = with pkgs; [
      git
      gitAndTools.delta
      micro
      editorconfig-core-c

      # dotfiles
      chezmoi
      ripgrep
      exa
      bat
      fd
      jq
      starship

      # utils
      htop
      ldns # drill
      zellij
      nix-tree
      rsync
    ];
  };

  system.activationScripts.diff.text = ''
    if [ -d "/run/current-system" ]; then
      echo -e "\e[1mChanges:\e[0m"
      ${pkgs.nix}/bin/nix --experimental-features nix-command store diff-closures /run/current-system $systemConfig || echo "Error: $?"
      echo
    fi
  '';

  home-manager = {
    useGlobalPkgs = true;
    users = let
      common = import ./common-home.nix;
    in {
      k900 = common;
      root = common;
    };
    extraSpecialArgs = {inherit inputs;};
  };
}
