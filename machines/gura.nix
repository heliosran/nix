{
  inputs,
  lib,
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
    # FIXME: wtf?
    initrd.systemd.enable = lib.mkForce false;
    loader.systemd-boot.enable = true;
  };

  hardware.enableRedistributableFirmware = true;

  fileSystems = {
    "/" = {
      device = "/dev/disk/by-label/root";
      fsType = "btrfs";
      options = ["subvol=@"];
    };

    "/boot" = {
      device = "/dev/disk/by-label/boot";
      fsType = "vfat";
      neededForBoot = false;
    };
  };

  powerManagement.cpuFreqGovernor = "ondemand";

  # services.xserver.displayManager.defaultSession = "steam-wayland";
}
