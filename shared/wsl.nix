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

  time.timeZone = "Europe/Moscow";

  # HACK for native systemd environment stuff
  users.users.k900.shell = let
    wrapper = pkgs.writeShellScriptBin "shell-wrapper" ''
      . /etc/set-environment
      exec ${pkgs.zsh}/bin/zsh "$@"
    '';
  in
    lib.mkForce "${wrapper}/bin/shell-wrapper";
}
