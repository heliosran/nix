{
  pkgs,
  lib,
  ...
}: {
  imports = [
    ./base/common-config.nix
    ./base/dev-tools.nix

    ./applications/tailscale.nix
    ./applications/monitoring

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
      patchMesa = mesa: let
        mesa' = mesa.overrideAttrs (old: {
          patches =
            old.patches
            ++ [
              (pkgs.fetchpatch {
                url = "https://gitlab.freedesktop.org/mesa/mesa/-/merge_requests/20197.diff";
                hash = "sha256-tJfhFj9uD+Qqt28KCluzwx+Xw5/SVsW4aYNo9x61Zd4=";
              })
            ];
        });
      in
        mesa'.drivers;
    in {
      package = patchMesa pkgs.mesa;
      package32 = patchMesa pkgs.pkgsi686Linux.mesa;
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
    qemu = {
      ovmf.packages = [pkgs.OVMFFull.fd];
      swtpm.enable = true;
    };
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

  environment = {
    # FIXME: makes yubikeys work with openconnect, upstream into nixpkgs?
    etc."gnutls/pkcs11.conf" = {
      text = "load=${pkgs.opensc}/lib/pkcs11/opensc-pkcs11.so";
    };

    systemPackages = with pkgs; [
      arc-kde-theme
      arc-theme
      papirus-icon-theme
      libsForQt5.qtstyleplugin-kvantum
      virt-manager
    ];

    plasma5.excludePackages = with pkgs.plasma5Packages; [
      oxygen
      plasma-browser-integration
      elisa
      khelpcenter
    ];
  };

  programs = {
    adb.enable = true;
    dconf.enable = true;

    steam = {
      enable = true;
      package = pkgs.steam-small;
    };

    wireshark = {
      enable = true;
      package = pkgs.wireshark-qt;
    };
  };

  home-manager.users.k900.imports = [./home/graphical.nix];

  time.timeZone = "Europe/Moscow";

  users.users.k900.extraGroups = ["adbusers" "libvirtd" "wireshark"];
}
