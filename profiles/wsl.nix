{
  imports = [
    ./mixins/common-config.nix
    ./mixins/dev-tools.nix
    ./platform/wsl.nix
  ];

  time.timeZone = "Europe/Moscow";
}
