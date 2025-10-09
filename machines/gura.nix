{
  inputs,
  lib,
  pkgs,
  ...
}:
{
  imports = [
    ../shared/desktop-base.nix
    ../shared/touch.nix
    "${inputs.jovian}/modules"
    inputs.aagl.nixosModules.default
  ];

  jovian = {
    steam = {
      enable = true;
      autoStart = true;
      user = "k900";
      desktopSession = "plasma";
      updater.splash = "jovian";
    };
    decky-loader = {
      # FIXME: breaks on latest client beta
      # enable = true;
      package = pkgs.decky-loader-prerelease;
    };
    devices.steamdeck = {
      enable = true;
      autoUpdate = true;
      enableFwupdBiosUpdates = false;
      enableGyroDsuService = true;
    };
  };

  services = {
    displayManager.sddm.enable = lib.mkForce false;
    flatpak.enable = true;

    # HACK for https://gitlab.freedesktop.org/pipewire/pipewire/-/issues/4599
    pipewire.wireplumber.extraConfig.no-midi."wireplumber.profiles".main."monitor.alsa-midi" =
      "disabled";
  };

  programs = {
    anime-game-launcher.enable = true;
    honkers-railway-launcher.enable = true;
  };

  boot.loader.bootis = {
    enable = true;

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
      options = [
        "fmask=0077"
        "umask=0077"
      ];
    };

    "/mnt/games" = {
      device = "/dev/disk/by-label/games";
      fsType = "btrfs";
      options = [ "compress=zstd" ];
    };
  };

  environment.systemPackages = [
    pkgs.steamdeck-firmware

    pkgs.ryubing
    pkgs.steam-rom-manager

    pkgs.heroic
    pkgs.protontricks
    pkgs.protonplus

    pkgs.jellyfin-media-player

    pkgs.gale
  ];

  powerManagement.cpuFreqGovernor = "schedutil";
}
