{
  config,
  inputs,
  lib,
  pkgs,
  ...
}: {
  imports = [
    ./base/common-config.nix
    ./base/dev-tools.nix
    inputs.nixos-wsl.nixosModules.wsl
  ];

  wsl = {
    enable = true;
    defaultUser = "k900";
    startMenuLaunchers = false;
    nativeSystemd = true;
    docker-native.enable = true;

    # slows down completion way too much
    interop.includePath = false;

    wslConf.network.hostname = config.networking.hostName;
  };

  environment.systemPackages = [
    inputs.winhibit.packages."${pkgs.system}".winhibit
    pkgs.wslu
  ];

  networking.firewall.enable = false;
  systemd.services.systemd-resolved.enable = lib.mkForce true;

  time.timeZone = "Europe/Moscow";

  # HACK for native systemd environment stuff
  users.users = let
    wrapper = pkgs.writeShellScriptBin "shell-wrapper" ''
      . /etc/set-environment
      exec ${pkgs.zsh}/bin/zsh "$@"
    '';
    forceWrapper = lib.mkForce "${wrapper}/bin/shell-wrapper";
  in {
    k900.shell = forceWrapper;
    root.shell = forceWrapper;
  };
}
