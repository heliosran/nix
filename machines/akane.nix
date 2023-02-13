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
    nh.asus-zephyrus-ga402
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

    asusd.enable = true;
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
      "d" = "data";
    };

  powerManagement.cpuFreqGovernor = "schedutil";
}
