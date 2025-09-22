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

  boot = {
    initrd.kernelModules = [ "pstore_blk" ];
    kernelParams = [
      "pstore_blk.blkdev=/dev/mmcblk0"
      "pstore_blk.kmsg_size=64"
      "pstore_blk.pmsg_size=64"
      "pstore_blk.console_size=64"
      "pstore_blk.max_reason=2"
      "pstore_blk.best_effort=1"
    ];
  };

  networking.useDHCP = false;
  systemd.network.enable = true;

  powerManagement.cpuFreqGovernor = "ondemand";

  services.irqbalance.enable = true;

  environment.systemPackages = [
    pkgs.conntrack-tools
    pkgs.ethtool
    pkgs.i2c-tools
    pkgs.wol

    (pkgs.callPackage ../../hacks/i2csfp.nix { src = inputs.i2csfp; })
  ];
}
