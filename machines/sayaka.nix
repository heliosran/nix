{ pkgs, ... }:
let
  hack = pkgs.writeShellScriptBin "wsl-binfmt-hack" ''
    if [ ! -f /proc/sys/fs/binfmt_misc/register ]; then
      ${pkgs.mount}/bin/mount -t binfmt_misc binfmt_misc /proc/sys/fs/binfmt_misc
    fi
    ${pkgs.systemd}/lib/systemd/systemd-binfmt
  '';
in
{
  imports = [
    ../base/wsl.nix
    ../common/environment.nix
    ../common/dev-environment.nix
  ];

  networking.hostName = "sayaka";

  boot.binfmt.emulatedSystems = [ "aarch64-linux" ];
  systemd = {
    suppressedSystemUnits = [ "proc-sys-fs-binfmt_misc.automount" "systemd-binfmt.service" ];

    services.wsl-binfmt-hack = {
      description = "WSL binfmt_misc hack";
      wantedBy = [ "multi-user.target" ];
      serviceConfig = {
        Type = "oneshot";
        ExecStart = "${hack}/bin/wsl-binfmt-hack";
      };
    };
  };
}
