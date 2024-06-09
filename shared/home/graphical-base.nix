{
  config,
  inputs,
  pkgs,
  ...
}:
{
  imports = [
    ../../hacks/hm-kconfig.nix
    inputs.spicetify-nix.homeManagerModules.default
  ];

  home = {
    packages = with pkgs; [
      vscode

      kdePackages.skanpage
      kdePackages.yakuake

      ktailctl
      syncthingtray-qt6

      piper
    ];
  };

  programs = {
    firefox = {
      enable = true;
      package = inputs.firefox.packages.${pkgs.system}.firefox-nightly-bin;
      nativeMessagingHosts = [
        pkgs.fx-cast-bridge
        pkgs.kdePackages.plasma-browser-integration
      ];
    };

    mpv = {
      enable = true;
      defaultProfiles = [ "gpu-hq" ];
      # FIXME: put this back to just `scripts = [ pkgs.mpvScripts.uosc ];`
      # when HM is updated
      package = pkgs.mpv.override { scripts = [ pkgs.mpvScripts.uosc ]; };
      config = {
        hwdec = "auto";
        ytdl-format = "bestvideo+bestaudio";
      };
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
        "text/x-patch" = "code.desktop";
        "text/html" = "firefox-nightly.desktop";
        "application/pdf" = "org.kde.okular.desktop";
        "application/xml" = "code.desktop";
        "application/x-yaml" = "code.desktop";
        "x-scheme-handler/http" = "firefox-nightly.desktop";
        "x-scheme-handler/https" = "firefox-nightly.desktop";
        "x-scheme-handler/mailto" = "firefox-nightly.desktop";
        "image/avif" = "org.kde.gwenview.desktop";
        "image/bmp" = "org.kde.gwenview.desktop";
        "image/heif" = "org.kde.gwenview.desktop";
        "image/jpeg" = "org.kde.gwenview.desktop";
        "image/png" = "org.kde.gwenview.desktop";
        "image/webp" = "org.kde.gwenview.desktop";
        "image/x-icns" = "org.kde.gwenview.desktop";
        "inode/directory" = "org.kde.dolphin.desktop";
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
        General.ColorScheme = "BreezeDark";
        Icons.Theme = "breeze-dark";
        KDE.widgetStyle = "Breeze";
        KDE.LookAndFeelPackage = "org.kde.breezedark.desktop";
      };
      plasmarc.Theme.name = "default";
      kscreenlockerrc.Greeter = {
        Theme = "org.kde.breezedark.desktop";
        Wallpaper."org.kde.image".General.Image = "${pkgs.kdePackages.plasma-workspace-wallpapers}/share/wallpapers/Path/";
      };
      ksplashrc.KSplash = {
        Engine = "KSplashQML";
        Theme = "org.kde.breezedark.desktop";
      };
      kwinrc."org.kde.kdecoration2" = {
        library = "org.kde.breeze";
        theme = "Breeze";
      };
      kcminputrc.Mouse.cursorTheme = "Breeze_Light";
      # don't mess with GTK settings
      kded6rc."Module-gtkconfig".autoload = false;
    };
    wallpaper = "${pkgs.kdePackages.plasma-workspace-wallpapers}/share/wallpapers/Path";
  };

  gtk = {
    enable = true;
    theme = {
      package = pkgs.kdePackages.breeze-gtk;
      name = "Breeze-Dark";
    };
    cursorTheme = {
      package = pkgs.kdePackages.breeze;
      name = "Breeze_Light";
    };
    iconTheme = {
      package = pkgs.kdePackages.breeze-icons;
      name = "breeze-dark";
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
