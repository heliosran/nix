{ pkgs, modulesPath, ... }:
{
  imports = [ "${modulesPath}/profiles/qemu-guest.nix" ];

  boot = {
    kernelPackages = pkgs.linuxPackages_latest;

    loader = {
      systemd-boot.enable = true;
      efi = {
        canTouchEfiVariables = true;
        efiSysMountPoint = "/boot/efi";
      };
    };
  };

  fileSystems = {
    "/" = {
      device = "/dev/disk/by-partlabel/root";
      fsType = "bcachefs";
      options = [ "compression=zstd,version_upgrade=compatible,discard" ];
    };
    "/boot/efi" = {
      device = "/dev/disk/by-partlabel/boot";
      fsType = "vfat";
      options = [
        "fmask=0022"
        "dmask=0022"
      ];
    };
  };

  networking.useDHCP = false;

  systemd.network = {
    enable = true;

    networks.netcup = {
      name = "ens3";
      DHCP = "yes";
    };
  };
}
