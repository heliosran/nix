{ config, lib, modulesPath, pkgs, nixos-wsl, nixos-vscode-server, ... }:
let
  syschdemd = import "${nixos-wsl}/syschdemd.nix" { defaultUser = "k900"; inherit config lib pkgs; };
in
{
  imports = [
    "${modulesPath}/profiles/minimal.nix"
    "${nixos-vscode-server}/modules/vscode-server/default.nix"
  ];

  # WSL is closer to a container than anything else
  boot.isContainer = true;
  boot.tmpOnTmpfs = true;

  environment.etc = {
    hosts.enable = false;
    "resolv.conf".enable = false;
  };

  networking.dhcpcd.enable = false;

  security.sudo.wheelNeedsPassword = false;

  # Disable systemd units that don't make sense on WSL
  systemd = {
    services = {
      "serial-getty@ttyS0".enable = false;
      "serial-getty@hvc0".enable = false;
      "getty@tty1".enable = false;
      "autovt@".enable = false;

      firewall.enable = false;
      systemd-resolved.enable = false;
      systemd-udevd.enable = false;
    };

    # Don't allow emergency mode, because we don't have a console.
    enableEmergencyMode = false;
  };

  users.users.root = {
    shell = lib.mkForce "${syschdemd}/bin/syschdemd";
    # Otherwise WSL fails to login as root with "initgroups failed 5"
    extraGroups = [ "root" ];
  };
}
