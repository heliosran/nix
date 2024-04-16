{ pkgs, ... }:
{
  imports = [
    ./desktop-base.nix
    ./base/dev-tools.nix
  ];

  home-manager.users.k900.imports = [ ./home/graphical.nix ];

  programs.wireshark = {
    enable = true;
    package = pkgs.wireshark-qt;
  };
}
