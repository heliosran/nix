{ pkgs, ... }:
{
  imports = [ ../profiles/darwin.nix ];

  environment.systemPackages = with pkgs; [
    (pinentry.override { enabledFlavors = [ "tty" ]; })
    rbw

    mpv
    youtube-dl
    rtmpdump
  ];

  networking.hostName = "osaka";
}
