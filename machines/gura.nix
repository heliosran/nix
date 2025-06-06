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
      enable = true;
      package = pkgs.decky-loader-prerelease;
    };
    devices.steamdeck = {
      enable = true;
      autoUpdate = true;
      enableFwupdBiosUpdates = false;
      enableGyroDsuService = true;
    };
  };

  # FIXME: hack for https://gitlab.steamos.cloud/holo/steamos-manager/-/issues/1
  systemd.user.services.steamos-manager.serviceConfig.ExecStartPre = "${pkgs.coreutils}/bin/sleep 10";

  services = {
    displayManager.sddm.enable = lib.mkForce false;
    flatpak.enable = true;
  };

  programs = {
    anime-game-launcher.enable = true;
    honkers-railway-launcher.enable = true;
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

    pkgs.ryubing
    pkgs.steam-rom-manager

    pkgs.heroic
    pkgs.protontricks
    pkgs.protonup-qt

    pkgs.jellyfin-media-player

    inputs.bmm.packages.${pkgs.stdenv.hostPlatform.system}.default
  ];

  powerManagement.cpuFreqGovernor = "schedutil";
}
