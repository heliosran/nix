{
  pkgs,
  lib,
  ...
}: {
  imports = [
    ./base/common-config.nix
    ./base/dev-tools.nix
    ./platform/wsl.nix
  ];

  wsl = {
    nativeSystemd = true;
    docker-native.enable = true;
  };

  systemd = {
    services.systemd-resolved.enable = lib.mkForce true;
    tmpfiles.rules = ["L /tmp/.X11-unix - - - - /mnt/wslg/.X11-unix"];
  };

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
