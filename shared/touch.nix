{ pkgs, ... }:
{
  environment.systemPackages = [
    pkgs.plasma-keyboard
    # for the kcm
    pkgs.qt6.qtvirtualkeyboard
  ];
}
