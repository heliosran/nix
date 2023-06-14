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
    ./applications/vscode-remote.nix
  ];

  wsl = {
    enable = true;
    defaultUser = "k900";
    startMenuLaunchers = false;
    nativeSystemd = true;

    # slows down completion way too much
    interop.includePath = false;

    wslConf.network.hostname = config.networking.hostName;
  };

  environment.systemPackages = [
    inputs.winhibit.packages."${pkgs.system}".winhibit
    pkgs.wslu
  ];

  networking.firewall.enable = false;

  time.timeZone = "Europe/Moscow";

  # FIXME: hack for native systemd environment stuff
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

  # FIXME: hack for systemd WSL runtime dir race
  systemd.services."user-runtime-dir@".serviceConfig = {
    ExecStart = [""];
    ExecStop = [""];
  };
}
