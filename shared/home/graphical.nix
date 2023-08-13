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
      # telegram-desktop
      libreoffice-qt

      qbittorrent
      yt-dlp
    ];
  };

  programs.spicetify = let
    spicePkgs = inputs.spicetify-nix.packages.${pkgs.system}.default;
  in {
    enable = true;
    theme = spicePkgs.themes.catppuccin-mocha;

    enabledExtensions = with spicePkgs.extensions; [
      adblock
      fullAppDisplay
      history
    ];
  };
}
