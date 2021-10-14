{
  imports = [
    ../platform/wsl.nix
    ../profiles/dev-box.nix
  ];

  networking.hostName = "yuki";
}
