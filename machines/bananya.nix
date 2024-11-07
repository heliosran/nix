{
  imports = [
    ../shared/platform/bpi-r4.nix
    ../shared/server.nix

    ../shared/applications/monitoring

    ../shared/applications/tailscale.nix

    ./bananya/ddns.nix
    ./bananya/dhcp.nix
    ./bananya/dns.nix
    ./bananya/downlink.nix
    ./bananya/ecuador.nix
    ./bananya/hostapd.nix
    ./bananya/interfaces.nix
    ./bananya/routing.nix
    ./bananya/splitbrain.nix
    ./bananya/uplink.nix
  ];

  networking.useDHCP = false;
  systemd.network.enable = true;
}
