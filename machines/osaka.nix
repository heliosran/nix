{ pkgs, ... }:
{
  imports = [ ../profiles/darwin.nix ];

  environment.systemPackages = with pkgs; [
    # FIXME: remove the override when it builds normally
    (pinentry.override { enabledFlavors = [ "tty" ]; })
    rbw

    mpv
    youtube-dl
    rtmpdump
  ];

  networking.hostName = "osaka";
}
