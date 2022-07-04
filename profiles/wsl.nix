{
  imports = [
    ./mixins/common-config.nix
    ./mixins/dev-tools.nix
    ./platform/wsl.nix
  ];

  wsl.docker-native.enable = true;

  time.timeZone = "Europe/Moscow";
}
