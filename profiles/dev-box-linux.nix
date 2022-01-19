{ pkgs, ... }:
{
  imports = [
    ./base/base.nix
    ./base/dev-box.nix
    ./base/linux.nix
  ];

  environment.systemPackages = [
    pkgs.python310
  ];
}
