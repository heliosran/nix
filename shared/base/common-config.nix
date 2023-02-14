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

  boot = {
    tmpOnTmpfs = true;
    # make sure we can fit builds
    tmpOnTmpfsSize = "80%";

    initrd.systemd = {
      enable = true;
      emergencyAccess = true;
    };
  };

  i18n.defaultLocale = "en_US.UTF-8";

  services = {
    openssh = {
      enable = true;
      settings = {
        PasswordAuthentication = false;
        AllowAgentForwarding = true;
      };
    };

    dbus.implementation = "broker";
    journald.extraConfig = "SystemMaxUse=100M";
  };

  nix = {
    distributedBuilds = true;
    daemonCPUSchedPolicy = "batch";

    gc = {
      automatic = true;
      options = "--delete-older-than 1d";
      dates = "daily";
    };

    settings = {
      trusted-users = ["k900"];
      show-trace = true;
      keep-going = true;

      experimental-features = ["nix-command" "flakes"];

      builders-use-substitutes = true;
      log-lines = 9999;

      substituters = [
        "https://nix-community.cachix.org"
        "https://nixpkgs-unfree.cachix.org"
        "https://0uptime.cachix.org"
      ];
      trusted-public-keys = [
        "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="
        "nixpkgs-unfree.cachix.org-1:hqvoInulhbV4nJ9yJOEr+4wxhDV4xq2d1DK7S6Nj6rs="
        "0uptime.cachix.org-1:ctw8yknBLg9cZBdqss+5krAem0sHYdISkw/IFdRbYdE="
      ];
    };
  };

  users = {
    mutableUsers = false;

    users = {
      root = {
        shell = lib.mkOverride 999 pkgs.zsh;
        openssh.authorizedKeys.keys = [keys.k900];
      };
      k900 = {
        isNormalUser = true;
        hashedPassword = "$y$j9T$vLsh8tc6J1/NNTt8qKE2N/$1CVRI/qDhSNXeAz.tUO/W0UF4jmgmS5V81ZDhgw/Xo4";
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
      editorconfig-core-c

      # dotfiles
      ripgrep
      exa
      bat
      fd
      jq

      # utils
      ldns # drill
      nix-tree
      nix-output-monitor
      rsync
      libarchive # bsdtar
    ];

    pathsToLink = ["/share/zsh"];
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

  # build takes forever
  documentation.nixos.enable = false;

  # oomd
  systemd.oomd = {
    enableRootSlice = true;
    enableUserServices = true;
  };

  # FIXME: remove when stable
  hardware.opengl = let
    overrideVersion = mesa:
      mesa.overrideAttrs (_: rec {
        version = "23.0.0-rc5";
        src = pkgs.fetchurl {
          url = "https://archive.mesa3d.org/mesa-${version}.tar.xz";
          hash = "sha256-rER8jsVMgUK/xLNNWpfWDW2pUJh9z2p8FrCSiLFlQ+0=";
        };
      });
    mesa23 = overrideVersion pkgs.mesa;
    mesa23_32 = overrideVersion pkgs.pkgsi686Linux.mesa;
  in {
    package = mesa23.drivers;
    package32 = mesa23_32.drivers;
  };
}
