{
  config,
  inputs,
  lib,
  pkgs,
  ...
}: {
  imports = [
    ../shared/desktop.nix
    "${inputs.jovian}/modules"
  ];

  jovian = {
    steam.enable = true;
    devices.steamdeck.enable = true;
  };

  boot = {
    loader = {
      timeout = 0;
      systemd-boot.enable = true;
      # don't mess with stock bootloader
      efi.canTouchEfiVariables = false;
    };
    plymouth.enable = true;
    kernelParams = ["quiet"];
  };

  hardware.enableRedistributableFirmware = true;

  fileSystems = {
    "/" = {
      device = "/dev/disk/by-label/nixos";
      fsType = "ext4";
      autoResize = true;
    };

    "/boot" = {
      device = "/dev/disk/by-label/ESP";
      fsType = "vfat";
    };
  };

  environment.systemPackages = [pkgs.steamdeck-firmware];

  powerManagement.cpuFreqGovernor = "ondemand";

  system.build.sdImage = import "${inputs.nixpkgs}/nixos/lib/make-disk-image.nix" {
    name = "gura-sd-image";
    partitionTableType = "efi";
    fsType = "ext4";
    copyChannel = false;
    inherit config lib pkgs;
  };
}
