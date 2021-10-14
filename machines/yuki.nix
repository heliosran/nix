{
  imports = [
    ../platform/wsl.nix
    ../profiles/dev-box-linux.nix
  ];

  networking.hostName = "yuki";
}
