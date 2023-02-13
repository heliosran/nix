{
  pkgs,
  inputs,
  ...
}: let
  mapNtfs = import ../utils/map-ntfs.nix pkgs;
  nh = inputs.nixos-hardware.nixosModules;
in {
  imports = [
    ../shared/desktop.nix
    ../shared/homenet-builders.nix
    nh.common-pc
    nh.common-cpu-amd
    nh.common-gpu-amd
    inputs.bootis.nixosModules.default
    inputs.bootis.nixosModules.theme-regular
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

        # FIXME: WHY IS IT DOING THIS FFS
        drivers = ["hfs"];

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

        logLevel = "debug";

        refind.theme.regular = {
          enable = true;
          color = "dark";
          size = "m";
          font.size = 32;
        };
      };
      efi.canTouchEfiVariables = false;
    };
  };

  hardware = {
    enableRedistributableFirmware = true;
    # disable some useless amdgpu stuff
    amdgpu = {
      amdvlk = false;
      opencl = false;
    };
  };

  services = {
    xserver = {
      dpi = 120;
      videoDrivers = ["modesetting"];
    };

    # for udev rules
    udev.packages = [pkgs.via pkgs.qmk-udev-rules];
  };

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
      "d" = "work";
      "e" = "backups";
      "f" = "media";
      "g" = "games1";
      "h" = "games2";
      "i" = "games3";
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
