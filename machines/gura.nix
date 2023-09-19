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
  programs.nix-ld = {
    enable = true;
    libraries = [pkgs.pciutils];
  };

  # force steam-small for jovian stuff
  nixpkgs.overlays = [
    (_: super: {steam = super.steam-small;})
  ];

  services.xserver.displayManager.sddm.enable = lib.mkForce false;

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

    pkgs.yuzu-ea
    pkgs.steam-rom-manager
    pkgs.nvtop-amd
    pkgs.heroic

    # FIXME: building from master for EA App support
    (pkgs.lutris.override {
      lutris-unwrapped = pkgs.lutris-unwrapped.overrideAttrs (_: {
        version = "0.5.13+";
        src = pkgs.fetchFromGitHub {
          owner = "lutris";
          repo = "lutris";
          rev = "69112c3799765109bbefb8231785a2ee62ef4ef2";
          hash = "sha256-S1Tn4SDVhkGFMNRyt54pxigH4poLfzlTs9ca66EMXTc=";
        };
      });
    })
    pkgs.wine-staging
  ];

  powerManagement.cpuFreqGovernor = "schedutil";
}
