{ inputs, pkgs, ... }:
{
  imports = [
    ./graphical-base.nix
    inputs.spicetify-nix.homeManagerModules.default
  ];

  home = {
    packages = with pkgs; [
      anytype

      telegram-desktop
      # FIXME: figure this out
      # libreoffice-qt6-fresh

      qbittorrent
      yt-dlp
    ];
  };

  programs.spicetify =
    let
      spicePkgs = inputs.spicetify-nix.legacyPackages.${pkgs.stdenv.hostPlatform.system};
    in
    {
      enable = true;
      theme = spicePkgs.themes.sleek;
      colorScheme = "Nord";

      enabledCustomApps = with spicePkgs.apps; [
        ncsVisualizer
        newReleases
      ];

      enabledExtensions = with spicePkgs.extensions; [
        beautifulLyrics
        goToSong
        history
      ];
    };

  dconf.settings."org/maliit/keyboard/maliit" = {
    enabled-languages = [
      "en"
      "ru"
    ];
    device = "tablet";
  };
}
