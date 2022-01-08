{ pkgs, inputs, ... }:
let
  mapNtfs = import ../utils/map-ntfs.nix pkgs;
  nh = inputs.nixos-hardware.nixosModules;
in
{
  imports = [
    ../profiles/desktop.nix
    ../profiles/dev-box-linux.nix
    nh.common-pc
    nh.lenovo-thinkpad-x1-extreme
  ];

  boot = {
    kernelPackages = pkgs.linuxPackages_latest;
    initrd.availableKernelModules = [ "nvme" "xhci_pci" "ahci" "usbhid" "usb_storage" "sd_mod" ];
    kernelModules = [ "kvm-intel" ];

    loader = {
      systemd-boot = {
        enable = true;
        consoleMode = "auto";
      };
      efi.canTouchEfiVariables = false;
    };

    binfmt.emulatedSystems = [ "aarch64-linux" ];
  };

  hardware = {
    enableRedistributableFirmware = true;
    nvidia.prime = {
      offload.enable = true;
      nvidiaBusId = "PCI:1:0:0";
      intelBusId = "PCI:0:2:0";
    };
  };

  services.xserver = {
    dpi = 120;
    videoDrivers = [ "intel" ];
  };

  fileSystems = {
    "/" =
      {
        device = "/dev/nvme0n1p6";
        fsType = "btrfs";
      };

    "/boot" =
      {
        device = "/dev/disk/by-uuid/16E0-72EF";
        fsType = "vfat";
      };
  } // mapNtfs {
    "c" = "windows_root";
    "d" = "data1";
    "e" = "data2";
  };

  powerManagement.cpuFreqGovernor = "powersave";
}
