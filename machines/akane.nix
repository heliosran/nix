{
  pkgs,
  inputs,
  lib,
  ...
}: let
  mapNtfs = import ../utils/map-ntfs.nix pkgs;
  nh = inputs.nixos-hardware.nixosModules;
in {
  imports = [
    ../shared/desktop.nix
    nh.asus-zephyrus-ga402
    inputs.kde2nix.nixosModules.plasma6
  ];

  boot = {
    kernelPackages = pkgs.linuxPackages_latest;
    kernelModules = ["kvm-amd"];

    initrd.availableKernelModules = ["nvme" "xhci_pci" "usbhid" "usb_storage" "sd_mod" "sdhci_pci"];
    kernelParams = [
      "amd_pstate=active"
      # FIXME: workaround VP9 decoding being glitchy with IOMMU on, _somehow_
      # see https://gitlab.freedesktop.org/mesa/mesa/-/issues/8044#note_2046327
      "amd_iommu=off"
    ];

    loader.bootis = {
      extraEntries."Windows 11".loader = "/EFI/Microsoft/Boot/bootmgfw.efi";

      refind.theme.regular = {
        size = "m";
        font.size = 28;
      };
    };
  };

  hardware = {
    enableRedistributableFirmware = true;

    # disable amd vendor driver to save some space
    amdgpu.amdvlk = false;
  };

  services = {
    asusd.enable = true;

    xserver = {
      dpi = 120;
      desktopManager = {
        plasma5.enable = lib.mkForce false;
        plasma6.enable = true;
      };
      displayManager.defaultSession = lib.mkForce "plasma";
    };
  };
  home-manager.users.k900.plasma.enable = false;

  fileSystems =
    {
      "/" = {
        device = "/dev/disk/by-label/nixos_root";
        fsType = "btrfs";
        options = ["compress=zstd"];
      };

      "/boot" = {
        device = "/dev/disk/by-label/boot";
        fsType = "vfat";
      };
    }
    // mapNtfs {
      "c" = "windows_root";
      "d" = "data";
    };

  powerManagement.cpuFreqGovernor = "schedutil";
}
