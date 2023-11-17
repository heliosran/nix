{
  config,
  inputs,
  pkgs,
  ...
}: {
  imports = [
    ../../hacks/hm-kconfig.nix
    inputs.spicetify-nix.homeManagerModules.default
  ];

  home = {
    packages = with pkgs; [
      (
        let
          nightly = inputs.firefox.packages.${pkgs.system}.firefox-nightly-bin;
        in
          pkgs.wrapFirefox (nightly.unwrapped.overrideAttrs (_: {
            patchelfFlags = [];
            inherit (firefox-bin.unwrapped) nativeBuildInputs;
          })) {}
      )

      skanpage

      # FIXME: workaround https://github.com/microsoft/vscode/issues/184124
      (vscode.override {commandLineArgs = "--ozone-platform=x11";})
      yakuake

      rbw
      pinentry

      ktailctl

      syncthingtray

      piper
    ];
  };

  programs.mpv = {
    enable = true;
    defaultProfiles = ["gpu-hq"];
    scripts = [pkgs.mpvScripts.uosc];
    config = {
      hwdec = "auto";
      ytdl-format = "bestvideo+bestaudio";
    };
  };

  xdg = {
    mimeApps = {
      enable = true;
      defaultApplications = {
        "text/markdown" = "code.desktop";
        "text/plain" = "code.desktop";
        "text/x-csv" = "code.desktop";
        "text/x-log" = "code.desktop";
        "text/html" = "firefox-nightly.desktop";
        "application/pdf" = "org.kde.okular.desktop";
        "application/xml" = "code.desktop";
        "application/x-yaml" = "code.desktop";
        "x-scheme-handler/http" = "firefox-nightly.desktop";
        "x-scheme-handler/https" = "firefox-nightly.desktop";
        "x-scheme-handler/mailto" = "firefox-nightly.desktop";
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

    configFile."mimeapps.list".force = true;
  };

  plasma = {
    kconfig = {
      kdeglobals = {
        General.ColorScheme = "ArcDark";
        Icons.Theme = "Papirus-Dark";
        KDE.widgetStyle = "Breeze";
      };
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
      kcminputrc.Mouse.cursorTheme = "Breeze_Snow";
      # don't mess with GTK settings
      kded5rc."Module-gtkconfig".autoload = false;
    };
    wallpaper = "${pkgs.arc-kde-theme}/share/wallpapers/Arc";
  };

  gtk = {
    enable = true;
    theme = {
      package = pkgs.plasma5Packages.breeze-gtk;
      name = "Breeze";
    };
    cursorTheme = {
      package = pkgs.plasma5Packages.breeze-icons;
      name = "Breeze_Snow";
    };
    iconTheme = {
      package = pkgs.papirus-icon-theme;
      name = "Papirus-Dark";
    };
    gtk2 = {
      configLocation = "${config.xdg.configHome}/gtk-2.0/gtkrc";
      extraConfig = ''
        gtk-alternative-button-order = 1
      '';
    };
    gtk3.extraConfig = {
      gtk-application-prefer-dark-theme = true;
      gtk-decoration-layout = "icon:minimize,maximize,close";
    };
    gtk4.extraConfig = {
      gtk-application-prefer-dark-theme = true;
      gtk-decoration-layout = "icon:minimize,maximize,close";
    };
  };

  services.syncthing.enable = true;
}
