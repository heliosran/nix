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
      package = pkgs.openrgb.overrideAttrs {
        version = "0.9.0-unstable-2025-06-06";

        src = pkgs.fetchFromGitLab {
          owner = "CalcProgrammer1";
          repo = "OpenRGB";
          rev = "5b1b9b011a929c6167447603dc572c5d2fd7e819";
          hash = "sha256-o/Eo1oDft9LpAW/kdRDQ3+oOlrWnypY2stWGyX3Kjrs=";
        };

        postPatch = ''
          patchShebangs scripts/build-udev-rules.sh

          substituteInPlace scripts/build-udev-rules.sh \
            --replace-fail "/usr/bin/env chmod" "${pkgs.coreutils}/bin/chmod"
        '';
      };
    };
    # udev rules for keyboard
    udev.packages = [
      pkgs.vial
      pkgs.qmk-udev-rules
    ];
  };

  fileSystems =
    {
      "/" = {
        device = "/dev/disk/by-label/nixos_root";
        fsType = "btrfs";
        options = [ "compress=zstd" ];
      };

      "/boot" = {
        device = "/dev/disk/by-label/boot";
        fsType = "vfat";
      };
    }
    // mapNtfs {
      "c" = "windows_root";
      "d" = "work";
      "e" = "backups";
      "f" = "media";
      "g" = "games1";
      "h" = "games2";
      "i" = "games3";
      "j" = "games4";
    };

  environment.systemPackages = [
    pkgs.vial
    pkgs.prusa-slicer
  ];

  programs.corectrl.enable = true;
}
