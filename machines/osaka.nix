{ pkgs, ... }:
{
  imports = [
    ../platform/darwin.nix
    ../profiles/dev-box-darwin.nix
  ];

  environment.systemPackages = with pkgs; [
    (pinentry.override { enabledFlavors = [ "tty" ]; })
    rbw

    mpv
    youtube-dl
    rtmpdump
  ];

  networking.hostName = "osaka";
}
