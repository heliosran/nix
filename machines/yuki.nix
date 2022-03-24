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
    initrd.availableKernelModules = ["nvme" "xhci_pci" "ahci" "usbhid" "usb_storage" "sd_mod"];
    kernelModules = ["kvm-intel"];

    loader = {
      systemd-boot = {
        enable = true;
        consoleMode = "auto";
      };
      efi.canTouchEfiVariables = false;
    };

    binfmt.emulatedSystems = ["aarch64-linux"];
  };

  nixpkgs.overlays = [
    (self: super: {
      # otherwise it pulls in the LTS kernel version
      bumblebee = super.bumblebee.override {
        nvidia_x11 = config.boot.kernelPackages.nvidia_x11;
      };
    })
  ];

  hardware = {
    enableRedistributableFirmware = true;
    bumblebee.enable = true;
  };

  services.xserver = {
    dpi = 120;
    videoDrivers = ["intel"];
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
