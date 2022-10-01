{
  pkgs,
  inputs,
  ...
}: let
  nh = inputs.nixos-hardware.nixosModules;
in {
  imports = [
    ../shared/desktop.nix
    nh.common-pc
    nh.common-cpu-intel
  ];

  boot = {
    kernelPackages = pkgs.linuxPackages_latest;
    initrd.availableKernelModules = ["nvme" "xhci_pci" "ahci" "usbhid" "usb_storage" "sd_mod"];
    kernelModules = ["kvm-intel"];

    # FIXME: remove when fixed upstream
    blacklistedKernelModules = ["iwlmei"];
    extraModprobeConfig = "options iwlwifi disable_11ax=Y";

    loader.systemd-boot = {
      enable = true;
      consoleMode = "auto";
    };
  };

  hardware.enableRedistributableFirmware = true;

  services = {
    xserver = {
      dpi = 120;
      videoDrivers = ["modesetting"];
    };
    power-profiles-daemon.enable = true;
  };

  fileSystems = {
    "/" = {
      device = "/dev/disk/by-label/nixos_root";
      fsType = "btrfs";
    };

    "/boot" = {
      device = "/dev/disk/by-label/boot";
      fsType = "vfat";
    };
  };

  powerManagement.cpuFreqGovernor = "powersave";
}
