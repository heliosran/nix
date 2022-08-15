{
  inputs,
  pkgs,
  ...
}: {
  imports = [
    ./base/common-config.nix
    ./base/dev-tools.nix
  ];

  boot = {
    tmpOnTmpfs = true;
    # make sure we can fit builds
    tmpOnTmpfsSize = "80%";
  };

  hardware = {
    bluetooth = {
      enable = true;
      package = pkgs.bluezFull;
    };

    steam-hardware.enable = true;
    uinput.enable = true;

    sane = {
      enable = true;
      extraBackends = [pkgs.sane-airscan];
    };
  };

  zramSwap = {
    enable = true;
    algorithm = "zstd";
  };

  networking = {
    networkmanager = {
      enable = true;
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
      media-session.enable = false;
      wireplumber.enable = true;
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
      (openconnect.overrideAttrs (old: {
        # use a branch with --local-id option
        src = pkgs.fetchFromGitLab {
          owner = "openconnect";
          repo = "openconnect";
          rev = "5de221ff6cfecbf33dca725e84ff803fd2f6f36f";
          sha256 = "sha256-C7oPen7wfyLKGFdTCKAaFwWlfIKhY3Ok50d2MlseYYo=";
        };
      }))

      arc-kde-theme
      arc-theme
      papirus-icon-theme
      libsForQt5.qtstyleplugin-kvantum

      virt-manager

      polymc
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
  };

  home-manager.users.k900 = {
    imports = [../hacks/kconfig.nix];

    programs.mpv = {
      enable = true;
      config = {
        hwdec = "auto";
        ytdl-format = "bestvideo+bestaudio";
      };
    };

    home.packages = [
      (pkgs.writeShellScriptBin "ipt-vpn" ''
        get_uuid() {
          lsblk -o mountpoint,uuid --json |
          jq -r '.blockdevices[] | select(.mountpoint == "/") | .uuid' |
          tr -d '\n' |
          sha256sum |
          cut -d ' ' -f 1 |
          tr '[:lower:]' '[:upper:]'
        }

        get_ybk_serial() {
          ${pkgs.gnutls}/bin/p11tool --list-token-urls | grep -v p11-kit-trust | grep -Eo "serial=([0-9a-f]+)" | cut "-d=" -f2 | tr -d '\n'
        }

        pin=$(rbw get "Yubikey $(get_ybk_serial)")
        sudo openconnect \
          --certificate="pkcs11:id=%01;pin-value=$pin" \
          --authgroup=Dev_"''${1:-test}" \
          --servercert=pin-sha256:88fmkeVtZklRxmd4WxSFxNy0c5n31M1YBG1U4h9Z3Gk= \
          --local-id=device_uniqueid=$(get_uuid) \
          vpn.inplatlabs.ru
      '')
    ];

    xdg.userDirs = {
      enable = true;
      desktop = "$HOME";
      documents = "$HOME";
      download = "$HOME/downloads";
      music = "$HOME";
      pictures = "$HOME";
      publicShare = "$HOME";
      templates = "$HOME";
      videos = "$HOME";
    };

    kconfig = {
      kdeglobals = {
        General.ColorScheme = "ArcDark";
        Icons.Theme = "Papyrus-Dark";
        KDE.widgetStyle = "kvantum";
      };
      "Kvantum/kvantum.kvconfig".General.theme = "KvArcDark";
      plasmarc.Theme.name = "Arc-Dark";
      "plasma-org.kde.plasma.desktop-appletsrc".Containments = {
        "1".Wallpaper."org.kde.image".General.Image = "${pkgs.arc-kde-theme}/share/wallpapers/Arc-Mountains";
        "2".Wallpaper."org.kde.image".General.Image = "${pkgs.arc-kde-theme}/share/wallpapers/Arc";
        "3".Wallpaper."org.kde.image".General.Image = "${pkgs.arc-kde-theme}/share/wallpapers/Arc-Dark";
      };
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
  };

  time.timeZone = "Europe/Moscow";

  users.users.k900.extraGroups = ["adbusers" "libvirtd"];

  documentation.nixos.enable = true;
}
