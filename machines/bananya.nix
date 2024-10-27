{
  imports = [
    ../shared/platform/bpi-r4.nix
    ../shared/server.nix

    ../shared/applications/monitoring

    ../shared/applications/tailscale.nix
  ];

  hardware.wirelessRegulatoryDatabase = true;
}
