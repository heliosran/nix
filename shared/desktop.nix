{pkgs, ...}: {
  imports = [
    ./desktop-base.nix
    ./base/dev-tools.nix
  ];

  programs = {
    steam = {
      enable = true;
      package = pkgs.steam-small;
    };
  };

  home-manager.users.k900.imports = [./home/graphical.nix];
}
