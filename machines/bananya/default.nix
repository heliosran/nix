{ inputs, pkgs, ... }:
{
  imports = [
    ../../shared/platform/bpi-r4.nix
    ../../shared/server.nix

    ../../shared/applications/monitoring

    ../../shared/applications/tailscale.nix

    ./blackbox_exporter.nix
    ./ddns.nix
    ./dhcp.nix
    ./dns.nix
    ./downlink.nix
    ./ecuador.nix
    ./hostapd.nix
    ./interfaces.nix
    ./routing.nix
    ./splitbrain.nix
    ./uplink.nix
  ];

  networking.useDHCP = false;
  systemd.network.enable = true;

  powerManagement.cpuFreqGovernor = "ondemand";

  services.irqbalance.enable = true;

  environment.systemPackages = [
    pkgs.conntrack-tools
    pkgs.ethtool
    pkgs.i2c-tools
    pkgs.python313Packages.wakeonlan

    (pkgs.callPackage ../../hacks/i2csfp.nix { src = inputs.i2csfp; })
  ];
}
