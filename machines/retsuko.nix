{ pkgs, ... }:
{
  imports = [ ../shared/desktop.nix ];

  boot = {
    kernelPackages = pkgs.linuxPackages_latest;

    kernelModules = [ "kvm-intel" ];
    initrd.availableKernelModules = [
      "xhci_pci"
      "thunderbolt"
      "nvme"
      "usb_storage"
      "sd_mod"
      "rtsx_pci_sdmmc"
    ];

    loader.bootis.refind.theme.regular = {
      size = "m";
      font.size = 28;
    };
  };

  hardware = {
    cpu.intel.updateMicrocode = true;
    enableRedistributableFirmware = true;
  };

  # enable Thunderbolt/USB4
  services.hardware.bolt.enable = true;

  fileSystems = {
    "/" = {
      device = "/dev/disk/by-label/nixos";
      fsType = "bcachefs";
      options = [ "compression=zstd,version_upgrade=compatible,discard" ];
    };

    "/boot" = {
      device = "/dev/disk/by-label/boot";
      fsType = "vfat";
    };
  };

  powerManagement.cpuFreqGovernor = "powersave";
}
