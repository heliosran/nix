{ pkgs, ... }:
{
  imports = [
    ./mixins/common-utils.nix
    ./mixins/dev-tools.nix
    ./mixins/nix-config.nix
    ./os/wsl.nix
  ];

  time.timeZone = "Europe/Moscow";

  environment.systemPackages = with pkgs; [
    python310
  ];
}
