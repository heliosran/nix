{ lib, pkgs, ... }:
{
  imports = [
    ../common/environment.nix
    ../common/dev-environment.nix
  ];

  networking.hostName = "sayaka";

  boot.binfmt.emulatedSystems = [ "aarch64-linux" ];
  systemd.suppressedSystemUnits = [ "proc-sys-fs-binfmt_misc.automount" "systemd-binfmt.service" ];
}
