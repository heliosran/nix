{pkgs, ...}: {
  imports = [
    ../profiles/platform/rpi4.nix
    ../profiles/server.nix

    ../applications/base/nginx.nix

    ../applications/grafana.nix
    ../applications/prometheus.nix

    ../applications/node_exporter.nix
    ../applications/blackbox_exporter.nix

    ../applications/scrape_konata.nix
    ../applications/scrape_kosmos.nix
    ../applications/scrape_router.nix
    ../applications/scrape_sayaka.nix
    ../applications/scrape_yui.nix

    ../applications/n8n.nix
    ../applications/redis.nix
  ];

  users.groups.acme = {};

  networking = {
    wireless = {
      enable = true;
      networks.SERN_5GHz.psk = "omegagoodjob";
      extraConfig = "country=US";
    };
  };

  networking.resolvconf.enable = true;

  environment.systemPackages = with pkgs; [iw iotop];

  # make console font readable on 27" 1440p
  console = {
    font = "ter-i32b";
    packages = [pkgs.terminus_font];
    earlySetup = true;
  };
}
