{
  pkgs,
  lib,
  inputs,
  ...
}: let
  nh = inputs.nixos-hardware.nixosModules;
in {
  imports = [
    ../profiles/desktop.nix
    nh.common-pc
    nh.common-cpu-intel
  ];

  boot = {
    kernelPackages = pkgs.linuxPackages_latest;
    initrd.availableKernelModules = ["nvme" "xhci_pci" "ahci" "usbhid" "usb_storage" "sd_mod"];
    kernelModules = ["kvm-intel"];

    extraModprobeConfig = "options iwlwifi disable_11ax=Y";

    loader.systemd-boot = {
      enable = true;
      consoleMode = "auto";
    };

    binfmt = {
      emulatedSystems = ["aarch64-linux"];
      registrations.aarch64-linux = {
        interpreter = let
          getEmulator = system: (lib.systems.elaborate {inherit system;}).emulator pkgs;
        in
          lib.mkForce (getEmulator "aarch64-linux");
        preserveArgvZero = true;
        wrapInterpreterInShell = false;
        fixBinary = true;
        matchCredentials = true;
      };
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
