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
    steam = {
      enable = true;
      autoStart = true;
      user = "k900";
      # FIXME: Wayland broken by some greetd thing?
      desktopSession = "plasma";
    };
    decky-loader.enable = true;
    devices.steamdeck = {
      enable = true;
      # enableGyroDsuService = true;
    };
  };

  # used by Decky PowerTools
  programs.nix-ld.libraries = [pkgs.pciutils];

  # force steam-small for jovian stuff
  nixpkgs.overlays = [
    (_: super: {steam = super.steam-small;})
  ];

  services.xserver.displayManager = {
    sddm.enable = lib.mkForce false;
  };

  boot.loader.bootis = {
    extraEntries."SteamOS" = {
      volume = "a869a310-14c3-f048-9ebb-5a20102478ac";
      loader = "/EFI/steamos/steamcl.efi";
      icon = "/EFI/refind/themes/regular/icons/128-48/os_steam.png";
      graphics = "on";
    };

    refind.theme.regular = {
      size = "s";
      font.size = 18;
    };
  };

  fileSystems = {
    "/" = {
      device = "/dev/disk/by-label/nixos";
      fsType = "ext4";
    };

    "/boot" = {
      device = "/dev/disk/by-label/NIXOS-ESP";
      fsType = "vfat";
    };

    "/mnt/games" = {
      device = "/dev/disk/by-label/games";
      fsType = "ext4";
    };
  };

  environment.systemPackages = [
    pkgs.steamdeck-firmware
    pkgs.heroic
    pkgs.syncthingtray
    pkgs.yuzu-ea
  ];

  powerManagement.cpuFreqGovernor = "schedutil";

  system.build.sdImage = import "${inputs.nixpkgs}/nixos/lib/make-disk-image.nix" {
    name = "gura-sd-image";
    partitionTableType = "efi";
    fsType = "ext4";
    copyChannel = false;
    inherit config lib pkgs;
  };
}
