{ pkgs, ... }:
{
  environment.systemPackages = [
    pkgs.kdePackages.plasma-keyboard
    # for the kcm
    pkgs.qt6.qtvirtualkeyboard
  ];
}
