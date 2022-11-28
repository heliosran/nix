{
  config,
  pkgs,
  inputs,
  ...
}: let
  mapNtfs = import ../utils/map-ntfs.nix pkgs;
  nh = inputs.nixos-hardware.nixosModules;
in {
  imports = [
    ../shared/desktop.nix
    nh.common-pc
    nh.common-cpu-amd
    nh.common-cpu-amd-pstate
    nh.common-gpu-amd
    nh.common-pc-ssd
    inputs.bootis.nixosModules.default
    inputs.bootis.nixosModules.theme-regular
  ];

  boot = {
    kernelPackages = pkgs.linuxPackages_latest;
    kernelModules = ["kvm-amd"];

    initrd.availableKernelModules = ["nvme" "xhci_pci" "usbhid" "usb_storage" "sd_mod" "sdhci_pci"];

    loader = {
      bootis = {
        enable = true;

        extraConfig = {
          use_nvram = "false";

          resolution = "max";
          use_graphics_for = ["linux" "windows"];

          showtools = ["memtest" "firmware"];
          scanfor = ["manual" "external"];
        };

        extraEntries."Windows 11" = {
          loader = "/EFI/Microsoft/Boot/bootmgfw.efi";
        };

        refind.theme.regular = {
          enable = true;
          color = "dark";
          size = "m";
          font.size = 28;
        };
      };
      efi.canTouchEfiVariables = false;
    };
  };

  hardware.enableRedistributableFirmware = true;

  services = {
    xserver = {
      dpi = 120;
      videoDrivers = ["modesetting"];
    };

    asusctl = {
      enable = true;
      autoStartRogControlCenter = true;
    };
  };

  fileSystems =
    {
      "/" = {
        device = "/dev/disk/by-label/nixos_root";
        fsType = "btrfs";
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
