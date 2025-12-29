{ pkgs, ... }:
let
  mapNtfs = import ../utils/map-ntfs.nix pkgs;
in
{
  imports = [
    ../shared/desktop.nix
    ../shared/homenet-builders.nix
  ];

  boot = {
    kernelPackages = pkgs.linuxPackages_latest;
    initrd = {
      kernelModules = [ "amdgpu" ];
      availableKernelModules = [
        "nvme"
        "xhci_pci"
        "ahci"
        "usbhid"
        "usb_storage"
        "sd_mod"
      ];
    };
    kernelModules = [ "kvm-amd" ];
    kernelParams = [ "amd_pstate=active" ];

    loader.bootis = {
      enable = true;
      extraEntries."Windows 11".loader = "/EFI/Microsoft/Boot/bootmgfw.efi";

      refind.theme.regular = {
        size = "m";
        font.size = 32;
      };
    };
  };

  hardware = {
    cpu.amd.updateMicrocode = true;
    enableRedistributableFirmware = true;
    amdgpu.overdrive = {
      enable = true;
      ppfeaturemask = "0xffffffff";
    };
  };

  services = {
    hardware.openrgb = {
      enable = true;
      package = pkgs.callPackage ../hacks/openrgb-qt6.nix { };
    };
    # udev rules for keyboard
    udev.packages = [
      pkgs.vial
      pkgs.qmk-udev-rules
    ];
  };

  fileSystems = {
    "/" = {
      device = "/dev/disk/by-label/nixos_root";
      fsType = "bcachefs";
      options = [
        "version_upgrade=compatible"
        "discard"
      ];
    };

    "/boot" = {
      device = "/dev/disk/by-label/boot";
      fsType = "vfat";
      options = [
        "fmask=0077"
        "umask=0077"
      ];
    };
  }
  // mapNtfs {
    # "c" = "windows_root";
    # "d" = "work";
    # "e" = "backups";
    # "f" = "media";
    # "g" = "games1";
    # "h" = "games2";
    # "i" = "games3";
    # "j" = "games4";
  };

  environment.systemPackages = [
    pkgs.vial
    pkgs.orca-slicer
  ];

  programs.corectrl.enable = true;
}
