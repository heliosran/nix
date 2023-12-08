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

    inputs.bootis.nixosModules.default
    inputs.bootis.nixosModules.theme-regular

    inputs.kde2nix.nixosModules.plasma6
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
      desktopManager.plasma6.enable = true;

      displayManager = {
        sddm = {
          enable = true;
          wayland.enable = true;
        };
        defaultSession = "plasma";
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

    flatpak.enable = true;
  };

  security = {
    polkit.enable = true;
    pam.loginLimits = [
      {
        domain = "@users";
        item = "rtprio";
        type = "-";
        value = 95;
      }
      {
        domain = "@users";
        item = "nice";
        type = "-";
        value = -19;
      }
      {
        domain = "@users";
        item = "memlock";
        type = "-";
        value = 4194304;
      }
    ];
  };

  console.useXkbConfig = true;

  fonts = {
    packages = with pkgs; [
      cantarell-fonts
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
      twemoji-color-font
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
    sessionVariables.NIXOS_OZONE_WL = "1";

    systemPackages = with pkgs; [
      maliit-framework
      (maliit-keyboard.overrideAttrs (_: {
        qtWrapperArgs = ["--unset QML2_IMPORT_PATH"];
      }))
    ];

    plasma6.excludePackages = with inputs.kde2nix.packages.${pkgs.system}; [
      elisa
      khelpcenter
    ];
  };

  programs = {
    dconf.enable = true;
    kdeconnect.enable = true;

    steam = {
      enable = true;
      package = pkgs.steam-small;
    };
  };

  home-manager.users.k900.imports = [./home/graphical-base.nix];

  time.timeZone = "Europe/Moscow";
}
