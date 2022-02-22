{ inputs, pkgs, ... }:
{
  imports = [
    ./mixins/common-utils.nix
    ./mixins/dev-tools.nix
    ./mixins/nix-config.nix
    ./os/linux.nix
  ];

  boot.tmpOnTmpfs = true;

  hardware = {
    bluetooth = {
      enable = true;
      package = pkgs.bluezFull;
    };

    steam-hardware.enable = true;
    uinput.enable = true;

    sane = {
      enable = true;
      extraBackends = [ pkgs.sane-airscan ];
    };
  };

  zramSwap = {
    enable = true;
    algorithm = "zstd";
  };

  networking = {
    networkmanager.enable = true;
    firewall.enable = false;
  };

  sound.enable = true;

  i18n = {
    defaultLocale = "en_US.UTF-8";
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

      desktopManager.plasma5.enable = true;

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

    gnome.gnome-keyring.enable = true;
  };

  console.useXkbConfig = true;

  xdg.portal = {
    enable = true;
    gtkUsePortal = true;
  };

  fonts = {
    fonts = with pkgs; [
      fira-code
      noto-fonts-cjk-sans
      noto-fonts-cjk-serif
      noto-fonts-emoji-blob-bin
    ];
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

  nixpkgs.overlays = [ inputs.nixpkgs-mozilla.overlays.firefox ];

  environment = {
    systemPackages = with pkgs; [
      # FIXME: move desktop file to match window class
      (
        latest.firefox-nightly-bin.overrideAttrs (old: {
          buildCommand = ''
            ${old.buildCommand}
            mv $out/share/applications/firefox.desktop $out/share/applications/firefox-nightly.desktop
          '';
        })
      )

      vscode
      yakuake

      tdesktop

      rbw
      pinentry
      (
        # FIXME: upstream into nixpkgs?
        openconnect.overrideAttrs (old: {
          buildInputs = old.buildInputs ++ [ p11-kit ];
        })
      )

      steam
      mpv

      arc-kde-theme
      papirus-icon-theme

      python310
    ];

    # FIXME: makes yubikeys work with openconnect, upstream into nixpkgs?
    etc."gnutls/pkcs11.conf" = {
      text = "load=${pkgs.opensc}/lib/pkcs11/opensc-pkcs11.so";
    };
  };

  programs = {
    kdeconnect.enable = true;
    adb.enable = true;
  };

  time.timeZone = "Europe/Moscow";

  users.users.k900.extraGroups = [ "adbusers" ];

  documentation.nixos.enable = true;
}
