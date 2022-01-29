{ config, lib, modulesPath, pkgs, inputs, ... }:
let
  syschdemd = import "${inputs.nixos-wsl}/syschdemd.nix" {
    defaultUser = "k900";
    inherit config lib pkgs;
  };
  hack = pkgs.writeShellScriptBin "wsl-binfmt-hack" ''
    if [ ! -f /proc/sys/fs/binfmt_misc/register ]; then
      ${pkgs.mount}/bin/mount -t binfmt_misc binfmt_misc /proc/sys/fs/binfmt_misc
    fi
    ${pkgs.systemd}/lib/systemd/systemd-binfmt
  '';
in
{
  imports = [
    "${modulesPath}/profiles/minimal.nix"
    "${inputs.nixos-vscode-server}/modules/vscode-server/default.nix"
    ./linux.nix
  ];

  # WSL is closer to a container than anything else
  boot = {
    isContainer = true;
    tmpOnTmpfs = true;
    binfmt = {
      emulatedSystems = [ "aarch64-linux" ];
      registrations.wsl = {
        magicOrExtension = "MZ";
        interpreter = "/init";
        fixBinary = true;
      };
    };
  };

  environment = {
    etc = {
      hosts.enable = false;
      "resolv.conf".enable = false;
    };

    systemPackages = [ inputs.winhibit.defaultPackage."${config.nixpkgs.system}" ];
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

    # hacks to make binfmt work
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

  users.users.root = {
    shell = lib.mkForce "${syschdemd}/bin/syschdemd";
    # Otherwise WSL fails to login as root with "initgroups failed 5"
    extraGroups = [ "root" ];
  };
}
