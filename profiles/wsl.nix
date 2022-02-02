{ pkgs, ... }:
{
  imports = [
    ./mixins/common-utils.nix
    ./mixins/dev-tools.nix
    ./mixins/nix-config.nix
    ./os/wsl.nix
  ];

  environment.systemPackages = with pkgs; [
    python310
  ];
}
