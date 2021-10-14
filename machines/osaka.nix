{
  imports = [
    ../platform/darwin.nix
    ../profiles/dev-box.nix
  ];

  environment.systemPackages = with pkgs; [
    pinentry
    rbw

    mpv
    youtube-dl
    rtmpdump
  ];
}
