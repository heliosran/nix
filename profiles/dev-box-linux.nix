{ pkgs, agenix, deploy-rs, ... }:
{
  imports = [
    ./base/base.nix
    ./base/dev-box.nix
    ./base/linux.nix
  ];

  environment.systemPackages = with pkgs; [
    gnumake
    nixopsUnstable
    agenix.defaultPackage.x86_64-linux
    deploy-rs.defaultPackage.x86_64-linux
  ];
}
