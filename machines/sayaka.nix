{
  pkgs,
  inputs,
  ...
}: let
  mapNtfs = import ../utils/map-ntfs.nix pkgs;
  nh = inputs.nixos-hardware.nixosModules;
in {
  imports = [
    ../profiles/desktop.nix
    ../profiles/mixins/kosmos-builder.nix
    nh.common-pc
    nh.common-cpu-amd
    nh.common-gpu-amd
    inputs.bootis.nixosModules.default
  ];

  boot = {
    kernelPackages = pkgs.linuxPackages_latest;
    initrd.availableKernelModules = ["nvme" "xhci_pci" "ahci" "usbhid" "usb_storage" "sd_mod"];
    blacklistedKernelModules = ["acpi-cpufreq"];
    kernelModules = ["kvm-amd" "amd-pstate"];
    extraModprobeConfig = ''
      options amd_pstate shared_mem=1
    '';

    loader = {
      bootis = {
        enable = true;

        extraConfig = {
          use_nvram = "false";

          resolution = "max";
          use_graphics_for = ["linux" "windows"];

          showtools = ["memtest" "firmware"];
          scanfor = ["manual" "external"];

          include = "refind-theme-regular/theme.conf";
        };

        extraEntries."Windows 11" = {
          loader = "/EFI/Microsoft/Boot/bootmgfw.efi";
        };
      };
      efi.canTouchEfiVariables = false;
    };
  };

  hardware.enableRedistributableFirmware = true;

  services = {
    xserver = {
      dpi = 120;
      videoDrivers = ["amdgpu"];
    };

    # for udev rules
    udev.packages = [pkgs.via];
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
      "d" = "work";
      "e" = "backups";
      "f" = "media";
      "g" = "games1";
      "h" = "games2";
    };

  environment.systemPackages = [pkgs.via];
  programs.corectrl = {
    enable = true;
    gpuOverclock = {
      ppfeaturemask = "0xffffffff";
      enable = true;
    };
  };
}
