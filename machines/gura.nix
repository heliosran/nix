{
  config,
  inputs,
  lib,
  pkgs,
  ...
}: {
  imports = [
    ../shared/desktop-base.nix
    "${inputs.jovian}/modules"
  ];

  boot.extraModulePackages = [config.boot.kernelPackages.rtw88];

  jovian = {
    steam = {
      enable = true;
      autoStart = true;
      user = "k900";
      desktopSession = "plasmawayland";
    };
    decky-loader.enable = true;
    devices.steamdeck = {
      enable = true;
      enableGyroDsuService = true;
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

    extraConfig.resolution = lib.mkForce "1280 800";

    refind.theme.regular = {
      size = "s";
      font.size = 18;
    };
  };

  fileSystems = {
    "/" = {
      device = "/dev/disk/by-label/nixos";
      fsType = "btrfs";
      options = ["compress=zstd"];
    };

    "/boot" = {
      device = "/dev/disk/by-label/NIXOS-ESP";
      fsType = "vfat";
    };

    "/mnt/games" = {
      device = "/dev/disk/by-label/games";
      fsType = "btrfs";
      options = ["compress=zstd"];
    };
  };

  environment.systemPackages = [
    pkgs.steamdeck-firmware
    pkgs.jovian-hardware-survey

    pkgs.yuzu-ea
    pkgs.steam-rom-manager
    pkgs.nvtop-amd
    (pkgs.callPackage ../hacks/krdp.nix {})
  ];

  # FIXME: Nixpkgs Heroic is a huge mess
  services.flatpak.enable = true;

  powerManagement.cpuFreqGovernor = "schedutil";
}
