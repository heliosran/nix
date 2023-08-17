{
  inputs,
  pkgs,
  ...
}: {
  imports = [
    ./graphical-base.nix
  ];

  home = {
    packages = with pkgs; [
      telegram-desktop
      libreoffice-qt

      qbittorrent
      yt-dlp
    ];
  };

  programs.spicetify = let
    spicePkgs = inputs.spicetify-nix.packages.${pkgs.system}.default;
  in {
    enable = true;
    theme = spicePkgs.themes.Ziro;

    enabledCustomApps = with spicePkgs.apps; [
      lyrics-plus
      new-releases
    ];

    enabledExtensions = with spicePkgs.extensions; [
      adblock
      fullAppDisplayMod
      goToSong
      history
      {
        src = "${inputs."41pha1-spicetify-extensions"}/romaji-lyrics";
        filename = "romaji_lyrics.js";
      }
    ];
  };
}
