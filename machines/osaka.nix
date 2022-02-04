{ pkgs, ... }:
{
  imports = [ ../profiles/darwin.nix ];

  environment.systemPackages = with pkgs; [
    rbw
    pinentry

    mpv
    youtube-dl
    rtmpdump
  ];

  networking.hostName = "osaka";
}
