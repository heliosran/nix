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
    ../profiles/desktop.nix
    nh.common-pc
    nh.lenovo-thinkpad-x1-extreme
  ];

  boot = {
    kernelPackages = pkgs.linuxPackages_latest;
    extraModulePackages = [pkgs.linuxPackages_latest.bbswitch];

    kernelModules = ["kvm-intel" "bbswitch"];
    blacklistedKernelModules = ["nouveau"];

    initrd.availableKernelModules = ["nvme" "xhci_pci" "ahci" "usbhid" "usb_storage" "sd_mod"];

    loader = {
      systemd-boot = {
        enable = true;
        consoleMode = "auto";
      };
      efi.canTouchEfiVariables = false;
    };

    binfmt.emulatedSystems = ["aarch64-linux"];
  };

  systemd.tmpfiles.rules = ["w /proc/acpi/bbswitch - - - - OFF"];

  hardware.enableRedistributableFirmware = true;

  services.xserver = {
    dpi = 120;
    videoDrivers = ["modesetting"];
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
      "d" = "data1";
      "e" = "data2";
    };

  powerManagement.cpuFreqGovernor = "powersave";

  environment.systemPackages = with pkgs; [skypeforlinux];
}
