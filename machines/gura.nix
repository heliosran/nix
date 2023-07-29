{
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
    # FIXME: this prevents Heroic from fucking with node-modules
    # and causing explosions a la https://github.com/flightlessmango/MangoHud/issues/1026
    (pkgs.heroic.override {
      heroic-unwrapped = pkgs.heroic-unwrapped.overrideAttrs (_: {
        preBuild = ''
          rm -rfv node_modules/register-scheme
        '';
      });
    })
    pkgs.yuzu-ea
  ];

  home-manager.users.k900.xdg.mimeApps.defaultApplications."x-scheme-handler/heroic" = "com.heroicgameslauncher.hgl.desktop";

  powerManagement.cpuFreqGovernor = "schedutil";
}
