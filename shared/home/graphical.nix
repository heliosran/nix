{
  inputs,
  pkgs,
  ...
}: {
  imports = [../../hacks/hm-kconfig.nix];

  home.packages = with pkgs; [
    inputs.firefox.packages.${pkgs.system}.firefox-nightly-bin

    skanpage

    vscode
    yakuake

    telegram-desktop

    libreoffice-qt

    rbw
    pinentry

    arc-kde-theme
    arc-theme
    papirus-icon-theme
    libsForQt5.qtstyleplugin-kvantum

    (pkgs.callPackage ../../hacks/openconnect.nix {})
  ];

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

  services.kdeconnect.enable = true;
}
