{
  imports = [
    ./base/common-config.nix
    ./base/dev-tools.nix
    ./platform/wsl.nix
  ];

  wsl.docker-native.enable = true;

  time.timeZone = "Europe/Moscow";
}
