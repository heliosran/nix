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

  # force steam-small for jovian stuff
  nixpkgs.overlays = [
    (_: super: {
      steam = super.steam-small;
    })
  ];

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
