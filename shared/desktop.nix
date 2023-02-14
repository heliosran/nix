{
  inputs,
  pkgs,
  lib,
  ...
}: {
  imports = [
    ./base/common-config.nix
    ./base/dev-tools.nix
    ./tailscale.nix
    ../hacks/kwallet-fdo.nix
  ];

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
      overrideVersion = mesa:
        mesa.overrideAttrs (_: rec {
          version = "23.0.0-rc5";
          src = pkgs.fetchurl {
            url = "https://archive.mesa3d.org/mesa-${version}.tar.xz";
            hash = "sha256-rER8jsVMgUK/xLNNWpfWDW2pUJh9z2p8FrCSiLFlQ+0=";
          };
        });
      mesa23 = overrideVersion pkgs.mesa;
      mesa23_32 = overrideVersion pkgs.pkgsi686Linux.mesa;
    in {
      package = mesa23.drivers;
      package32 = mesa23_32.drivers;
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
    };
    firewall.enable = false;
  };

  sound.enable = true;

  i18n = {
    extraLocaleSettings = {
      LC_TIME = "en_DK.UTF-8";
      LC_NUMERIC = "ru_RU.UTF-8";
      LC_MONETARY = "ru_RU.UTF-8";
      LC_TELEPHONE = "ru_RU.UTF-8";
    };
  };

  services = {
    xserver = {
      enable = true;

      desktopManager.plasma5 = {
        enable = true;
        excludePackages = with pkgs.plasma5Packages; [
          oxygen
          plasma-browser-integration
          elisa
          khelpcenter
        ];
      };

      displayManager = {
        sddm.enable = true;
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

    printing.enable = true;
    avahi.enable = true;
    pcscd.enable = true;

    resolved.enable = true;

    fwupd.enable = true;
  };

  virtualisation.libvirtd = {
    enable = true;
    qemu.ovmf.packages = [pkgs.OVMFFull.fd];
  };

  security.polkit.enable = true;

  console.useXkbConfig = true;

  fonts = {
    fonts = with pkgs; [
      fira-code
      noto-fonts
      noto-fonts-cjk-sans
      noto-fonts-cjk-serif
      noto-fonts-emoji-blob-bin
    ];
    enableDefaultFonts = false;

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

  nixpkgs.overlays = [inputs.nixpkgs-mozilla.overlays.firefox];

  environment = {
    systemPackages = with pkgs; [
      latest.firefox-nightly-bin

      ark
      vscode
      yakuake

      tdesktop

      libreoffice-qt

      rbw
      pinentry

      arc-kde-theme
      arc-theme
      papirus-icon-theme
      libsForQt5.qtstyleplugin-kvantum

      virt-manager
    ];

    # FIXME: makes yubikeys work with openconnect, upstream into nixpkgs?
    etc."gnutls/pkcs11.conf" = {
      text = "load=${pkgs.opensc}/lib/pkcs11/opensc-pkcs11.so";
    };
  };

  programs = {
    kdeconnect.enable = true;
    adb.enable = true;
    steam.enable = true;

    wireshark = {
      enable = true;
      package = pkgs.wireshark-qt;
    };
  };

  home-manager.users.k900 = {
    imports = [../hacks/plasma.nix];

    programs.mpv = {
      enable = true;
      config = {
        hwdec = "auto";
        ytdl-format = "bestvideo+bestaudio";
      };
    };

    home.packages = [
      (pkgs.callPackage ../hacks/openconnect.nix {})
    ];

    xdg = {
      mimeApps = {
        enable = true;
        defaultApplications = {
          "text/markdown" = "code.desktop";
          "text/plain" = "code.desktop";
          "text/x-csv" = "code.desktop";
          "text/x-log" = "code.desktop";
          "application/pdf" = "org.kde.okular.desktop";
          "application/xml" = "code.desktop";
          "application/x-yaml" = "code.desktop";
        };
      };
      userDirs = {
        enable = true;
        desktop = "$HOME/";
        documents = "$HOME/";
        download = "$HOME/downloads";
        music = "$HOME/";
        pictures = "$HOME/";
        publicShare = "$HOME/";
        templates = "$HOME/";
        videos = "$HOME/";
      };
    };

    plasma = {
      kconfig = {
        kdeglobals = {
          General.ColorScheme = "ArcDark";
          Icons.Theme = "Papirus-Dark";
          KDE.widgetStyle = "kvantum";
        };
        "Kvantum/kvantum.kvconfig".General.theme = "KvArcDark";
        plasmarc.Theme.name = "Arc-Dark";
        kscreenlockerrc.Greeter = {
          Theme = "com.github.varlesh.arc-dark";
          Wallpaper."org.kde.image".General.Image = "${pkgs.arc-kde-theme}/share/wallpapers/Arc-Mountains";
        };
        ksplashrc.KSplash = {
          Engine = "KSplashQML";
          Theme = "com.github.varlesh.arc-dark";
        };
        kwinrc."org.kde.kdecoration2" = {
          library = "org.kde.kwin.aurorae";
          theme = "__aurorae__svg__Arc-Dark";
        };
      };
      wallpaper = "${pkgs.arc-kde-theme}/share/wallpapers/Arc";
    };
  };

  time.timeZone = "Europe/Moscow";

  users.users.k900.extraGroups = ["adbusers" "libvirtd" "wireshark"];
}
