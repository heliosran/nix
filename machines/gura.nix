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

  # HACK: force steam-small for jovian stuff
  # need to upstream
  nixpkgs.overlays = [
    (_: super: rec {
      steam = super.steam.override {withGameSpecificLibraries = false;};
      steam-small = steam;
    })
  ];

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

  environment.systemPackages = [pkgs.steamdeck-firmware];

  powerManagement.cpuFreqGovernor = "schedutil";

  services.xserver.displayManager = {
    sddm.enable = lib.mkForce false;
    lightdm.enable = lib.mkForce false;
    startx.enable = true;
  };

  systemd.services.gamescope-switcher = {
    wantedBy = ["graphical.target"];
    serviceConfig = {
      User = 1000;
      PAMName = "login";
      WorkingDirectory = "~";

      TTYPath = "/dev/tty7";
      TTYReset = "yes";
      TTYVHangup = "yes";
      TTYVTDisallocate = "yes";

      StandardInput = "tty-fail";
      StandardOutput = "journal";
      StandardError = "journal";

      UtmpIdentifier = "tty7";
      UtmpMode = "user";

      Restart = "always";
    };

    script = ''
      set-session () {
        mkdir -p ~/.local/state
        >~/.local/state/steamos-session-select echo "$1"
      }
      consume-session () {
        if [[ -e ~/.local/state/steamos-session-select ]]; then
          cat ~/.local/state/steamos-session-select
          rm ~/.local/state/steamos-session-select
        else
          echo "gamescope"
        fi
      }
      while :; do
        session=$(consume-session)
        case "$session" in
          plasma)
            ${pkgs.xorg.xinit}/bin/startx ${pkgs.plasma5Packages.plasma-workspace}/bin/startplasma-x11
            ;;
          gamescope)
            steam-session
            ;;
        esac
      done
    '';
  };

  system.build.sdImage = import "${inputs.nixpkgs}/nixos/lib/make-disk-image.nix" {
    name = "gura-sd-image";
    partitionTableType = "efi";
    fsType = "ext4";
    copyChannel = false;
    inherit config lib pkgs;
  };
}
