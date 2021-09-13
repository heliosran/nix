{ config, pkgs, ... }:
let
  secrets = import (../secrets.nix);
in
{
  imports = [
    ../common.nix
    ../base/rpi4.nix

    ../base/ssh.nix
  ];

  networking = {
    hostName = "yui";

    wireless = {
      enable = true;
      networks."${secrets.wireless.ssid}".psk = secrets.wireless.psk;
    };
  };
}
