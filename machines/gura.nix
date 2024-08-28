{
  inputs,
  lib,
  pkgs,
  ...
}:
{
  imports = [
    ../shared/desktop-base.nix
    ../shared/base/diff-on-activation.nix
    "${inputs.jovian}/modules"
    inputs.aagl.nixosModules.default
  ];

  jovian = {
    steam = {
      enable = true;
      autoStart = true;
      user = "k900";
      desktopSession = "plasma";
    };
    decky-loader = {
      enable = true;
      package = pkgs.decky-loader-prerelease;
    };
    devices.steamdeck = {
      enable = true;
      autoUpdate = true;
      enableGyroDsuService = true;
    };
  };

  programs = {
    anime-game-launcher.enable = true;
    honkers-railway-launcher.enable = true;
    sleepy-launcher.enable = true;

    # used by Decky PowerTools
    nix-ld = {
      enable = true;
      libraries = [ pkgs.pciutils ];
    };
  };

  # force steam-small for jovian stuff
  nixpkgs.overlays = [ (_: super: { steam = super.steam-small; }) ];

  services.displayManager.sddm.enable = lib.mkForce false;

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
      options = [ "compress=zstd" ];
    };

    "/boot" = {
      device = "/dev/disk/by-label/NIXOS-ESP";
      fsType = "vfat";
    };

    "/mnt/games" = {
      device = "/dev/disk/by-label/games";
      fsType = "btrfs";
      options = [ "compress=zstd" ];
    };
  };

  environment.systemPackages = [
    pkgs.steamdeck-firmware

    pkgs.ryujinx
    pkgs.steam-rom-manager

    pkgs.heroic
    pkgs.lutris
    pkgs.protontricks

    pkgs.jellyfin-media-player

    pkgs.maliit-framework
    pkgs.maliit-keyboard
  ];

  powerManagement.cpuFreqGovernor = "schedutil";
}
