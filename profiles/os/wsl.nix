{ config, lib, modulesPath, pkgs, inputs, ... }:
{
  imports = [
    "${modulesPath}/profiles/minimal.nix"
    "${inputs.nixos-vscode-server}/modules/vscode-server/default.nix"
    inputs.nixos-wsl.nixosModules.wsl
    ./linux.nix
  ];

  wsl = {
    enable = true;
    defaultUser = "k900";
    startMenuLaunchers = false;
    automountOptions = "metadata,uid=1001,gid=1000";
  };

  environment.systemPackages = [
    inputs.winhibit.defaultPackage."${config.nixpkgs.system}"
  ];

  # hacks to make binfmt work
  # FIXME: upstream into nixos-wsl?
  boot.binfmt = {
    emulatedSystems = [ "aarch64-linux" ];
    registrations.wsl = {
      magicOrExtension = "MZ";
      interpreter = "/init";
      fixBinary = true;
    };
  };

  systemd = {
    suppressedSystemUnits = [ "proc-sys-fs-binfmt_misc.automount" "systemd-binfmt.service" ];

    services.wsl-binfmt-hack = {
      description = "WSL binfmt_misc hack";
      wantedBy = [ "sysinit.target" ];
      serviceConfig.RemainAfterExit = true;
      script = ''
        if [ ! -f /proc/sys/fs/binfmt_misc/register ]; then
          echo "mounting binfmt_misc..."
          ${pkgs.mount}/bin/mount -t binfmt_misc binfmt_misc /proc/sys/fs/binfmt_misc

          echo "adding formats..."
          ${pkgs.systemd}/lib/systemd/systemd-binfmt
        fi
      '';
    };
  };
}
