{
  inputs,
  pkgs,
  ...
}: let
  keys = import ../../keys.nix;
in {
  imports = [
    inputs.agenix.nixosModules.age
    inputs.home-manager.nixosModules.home-manager
    ./nix-settings.nix
    ../../hacks/magic-gc.nix
  ];

  boot = {
    tmp = {
      useTmpfs = true;
      # make sure we can fit builds
      tmpfsSize = "80%";
    };

    initrd.systemd = {
      enable = true;
      emergencyAccess = true;
    };

    # enable TCP BBR for hopefully better utilization
    kernel.sysctl."net.ipv4.tcp_congestion_control" = "bbr";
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
    nixPath = ["nixpkgs=flake:nixpkgs"];

    distributedBuilds = true;
    daemonCPUSchedPolicy = "batch";
  };

  programs = {
    zsh.enable = true;
    nix-ld.package = inputs.nix-ld-rs.packages.${pkgs.system}.nix-ld-rs;
  };

  users = {
    mutableUsers = false;

    users = let
      nu-wrapper = pkgs.writeShellScriptBin "nushell-wrapper" ''
        . /etc/set-environment
        hmenv=~/.nix-profile/etc/profile.d/hm-session-vars.sh
        [ -f "$hmenv" ] && . "$hmenv"
        exec ${pkgs.nushell}/bin/nu "$@"
      '';
      shell = "${nu-wrapper}/bin/nushell-wrapper";
    in {
      root = {
        inherit shell;
        openssh.authorizedKeys.keys = [keys.k900];
      };
      k900 = {
        isNormalUser = true;
        hashedPassword = "$y$j9T$vLsh8tc6J1/NNTt8qKE2N/$1CVRI/qDhSNXeAz.tUO/W0UF4jmgmS5V81ZDhgw/Xo4";
        extraGroups = ["wheel"];
        inherit shell;
        openssh.authorizedKeys.keys = [keys.k900];
        description = "Ilya K";
      };
    };
  };

  environment = {
    variables.NIXPKGS_ALLOW_UNFREE = "1";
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
    users.k900.imports = [../home];
    users.root.imports = [../home];
    extraSpecialArgs = {inherit inputs;};
  };

  # build takes forever
  documentation.nixos.enable = false;

  # oomd
  systemd.oomd = {
    enableRootSlice = true;
    enableUserServices = true;
  };

  # enable nftables based firewall
  networking.nftables.enable = true;
}
