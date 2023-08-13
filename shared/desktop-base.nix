{
  inputs,
  lib,
  pkgs,
  ...
}: {
  imports = [
    ./base/common-config.nix

    ./applications/tailscale.nix
    ./applications/monitoring

    ../hacks/kwallet-fdo.nix
    ../hacks/sddm-weston.nix

    inputs.bootis.nixosModules.default
    inputs.bootis.nixosModules.theme-regular
  ];

  boot = {
    plymouth.enable = true;
    consoleLogLevel = 3;
    kernelParams = ["quiet"];

    loader.bootis = {
      enable = true;

      # FIXME: WHY IS IT DOING THIS FFS
      drivers = ["hfs"];

      extraEntryConfig.graphics = "on";

      extraConfig = {
        resolution = "max";
        use_graphics_for = ["linux" "windows"];

        showtools = ["memtest" "firmware"];
        scanfor = ["manual" "external"];
      };

      refind.theme.regular = {
        enable = true;
        color = "dark";
      };
    };
  };

  hardware = {
    bluetooth = {
      enable = true;
      settings.General.Experimental = true;
    };

    steam-hardware.enable = true;
    uinput.enable = true;

    sane = {
      enable = true;
      extraBackends = [pkgs.sane-airscan];
    };

    opengl = let
      overrideMesa = mesa:
        mesa.overrideAttrs (old: rec {
          version = "23.2.0-rc2";
          src = pkgs.fetchFromGitLab {
            domain = "gitlab.freedesktop.org";
            owner = "mesa";
            repo = "mesa";
            rev = "mesa-${version}";
            hash = "sha256-GsJTdclooQfiDUftgQgca92l1/mivow13pQdP+CJm0I=";
          };

          mesonFlags = map (builtins.replaceStrings ["virtio-experimental"] ["virtio"]) old.mesonFlags;
        });
      forceMesa = mesa: lib.mkForce (overrideMesa mesa).drivers;
    in {
      package = forceMesa pkgs.mesa;
      package32 = forceMesa pkgs.pkgsi686Linux.mesa;
    };
  };

  zramSwap = {
    enable = true;
    swapDevices = 1;
    algorithm = "zstd";
  };

  networking = {
    networkmanager = {
      enable = true;
      plugins = lib.mkForce [];
      wifi.backend = "iwd";
      connectionConfig."connection.mdns" = 2; # enabled
    };
    firewall.enable = false;
  };

  # FIXME: kill nm-wait-online, it doesn't work
  systemd.services.NetworkManager-wait-online.enable = false;

  i18n.extraLocaleSettings = {
    LC_TIME = "en_DK.UTF-8";
    LC_NUMERIC = "ru_RU.UTF-8";
    LC_MONETARY = "ru_RU.UTF-8";
    LC_PAPER = "ru_RU.UTF-8";
    LC_TELEPHONE = "ru_RU.UTF-8";
  };

  services = {
    xserver = {
      enable = true;
      desktopManager.plasma5.enable = true;

      displayManager = {
        sddm.enable = true;
        defaultSession = "plasmawayland";
        autoLogin = {
          enable = true;
          user = "k900";
        };
      };

      libinput = {
        enable = true;
        touchpad = {
          naturalScrolling = true;
          disableWhileTyping = true;
        };
      };

      wacom.enable = true;

      layout = "us,ru";
      xkbOptions = "grp:caps_toggle,grp_led:scroll";
    };

    pipewire = {
      enable = true;
      pulse.enable = true;
      alsa = {
        enable = true;
        support32Bit = true;
      };
    };

    printing = {
      enable = true;
      browsedConf = ''
        CreateIPPPrinterQueues Driverless
      '';
    };
    avahi.enable = true;

    resolved.enable = true;

    fwupd.enable = true;

    ratbagd.enable = true;
  };

  security.polkit.enable = true;

  console.useXkbConfig = true;

  fonts = {
    packages = with pkgs; [
      dejavu_fonts
      fira-code
      noto-fonts
      noto-fonts-cjk-sans
      noto-fonts-cjk-serif
      noto-fonts-emoji-blob-bin
      paratype-pt-sans
      paratype-pt-mono
      paratype-pt-serif
      roboto
    ];
    enableDefaultPackages = false;

    fontconfig.localConf = ''
      <?xml version="1.0" encoding="UTF-8"?>
      <!DOCTYPE fontconfig SYSTEM "fonts.dtd">
      <fontconfig>
        <match>
          <test name="family"><string>monospace</string></test>
          <edit name="family" mode="append_last" binding="strong">
            <string>Blobmoji</string>
          </edit>
        </match>
      </fontconfig>
    '';
  };

  environment = {
    # FIXME: makes yubikeys work with openconnect, upstream into nixpkgs?
    etc."gnutls/pkcs11.conf".text = "load=${pkgs.opensc}/lib/pkcs11/opensc-pkcs11.so";

    systemPackages = with pkgs; [
      arc-kde-theme
      arc-theme

      # HACK: unpin in next release
      (plasma5Packages.kzones.overrideAttrs (_: {
        src = pkgs.fetchFromGitHub {
          owner = "gerritdevriese";
          repo = "kzones";
          rev = "3354fb29e61a7e298264f1529d06fe133ddb7eea";
          hash = "sha256-VODgR8tI3I9Swj1PbFAzgt0d6txS01NdC9Ksx5LLokM=";
        };
      }))

      papirus-icon-theme
      virt-manager

      maliit-framework
      maliit-keyboard
    ];

    plasma5.excludePackages = with pkgs.plasma5Packages; [
      oxygen
      plasma-browser-integration
      elisa
      khelpcenter
    ];
  };

  programs.dconf.enable = true;

  home-manager.users.k900.imports = [./home/graphical-base.nix];

  time.timeZone = "Europe/Moscow";
}
