let
  secrets = import (../secrets.nix);
  unstable = import <nixos-unstable> {};
in
{
  imports = [<nixos-unstable/nixos/modules/services/monitoring/netdata.nix>];
  disabledModules = [ "services/monitoring/netdata.nix" ];

  services.netdata = {
    enable = true;
    package = unstable.netdata;

    config = {
      global = {
        "memory mode" = "dbengine";
        "dbengine disk space" = 512;
      };
      web = {
        "bind to" = "localhost:19999 *:18888=streaming";
      };
      statsd = {
        "update every" = 5;
      };
    };

    python.extraPackages = ps: [ps.psycopg2];
  };

  environment.etc = {
    "netdata/health_alarm_notify.conf".text = ''
      TELEGRAM_BOT_TOKEN="${secrets.netdata.telegram.token}"
      DEFAULT_RECIPIENT_TELEGRAM="${secrets.netdata.telegram.chat}"

      SEND_DISCORD="YES"
      DISCORD_WEBHOOK_URL="${secrets.netdata.discord.webhookUrl}"
      DEFAULT_RECIPIENT_DISCORD="${secrets.netdata.discord.chat}"
    '';

    "netdata/health.d/net.conf".text = ''
      template: inbound_packets_dropped
            on: net.drops
            os: linux
         hosts: *
      families: !wg0 *
        lookup: sum -10m unaligned absolute of inbound
         units: packets
         every: 1m
          warn: $this >= 5
         delay: down 1h multiplier 1.5 max 2h
          info: interface inbound dropped packets in the last 10 minutes
            to: sysadmin

      template: outbound_packets_dropped
            on: net.drops
            os: linux
         hosts: *
      families: !wg0 *
        lookup: sum -10m unaligned absolute of outbound
         units: packets
         every: 1m
          warn: $this >= 5
         delay: down 1h multiplier 1.5 max 2h
          info: interface outbound dropped packets in the last 10 minutes
            to: sysadmin

      template: inbound_packets_dropped_ratio
            on: net.packets
            os: linux
         hosts: *
      families: !wg0 *
        lookup: sum -10m unaligned absolute of received
          calc: (($inbound_packets_dropped != nan AND $this > 0) ? ($inbound_packets_dropped * 100 / $this) : (0))
         units: %
         every: 1m
          warn: $this >= 0.1
          crit: $this >= 2
         delay: down 1h multiplier 1.5 max 2h
          info: the ratio of inbound dropped packets vs the total number of received packets of the network interface, during the last 10 minutes
            to: sysadmin

      template: outbound_packets_dropped_ratio
            on: net.packets
            os: linux
         hosts: *
      families: !wg0 *
        lookup: sum -10m unaligned absolute of sent
          calc: (($outbound_packets_dropped != nan AND $this > 0) ? ($outbound_packets_dropped * 100 / $this) : (0))
         units: %
         every: 1m
          warn: $this >= 0.1
          crit: $this >= 2
         delay: down 1h multiplier 1.5 max 2h
          info: the ratio of outbound dropped packets vs the total number of sent packets of the network interface, during the last 10 minutes
            to: sysadmin
    '';

    "netdata/python.d/httpcheck.conf".text = ''
      Telegram:
        url: 'https://core.telegram.org/getProxyConfig'
    '';

    "netdata/python.d/nginx.conf".text = ''
      localhost:
        name: 'localhost'
        url: 'http://localhost/nginx_status'
    '';

    "netdata/python.d/postgres.conf".text = ''
      tcp:
        name: 'localhost'
        user: 'netdata'
        database: 'postgres'
        database_poll: 'bitwarden_rs chinatsu postgres'
    '';

    "netdata/stream.conf".text = ''
      [${secrets.netdata.streamKey}]
      enabled = yes
    '';

    "netdata/statsd.d/mumble.conf".text = ''
      [app]
        name = mumble
        metrics = 0uptime.mumble.*

      [connections]
        name = connections
        title = Connections
        family = connections
        type = stacked
        dimension = pattern 0uptime.mumble.connections.* "" last 1 1
    '';

    "netdata/statsd.d/wireguard.conf".text = ''
      [app]
        name = wireguard
        metrics = 0uptime.wg.*

      [connections]
        name = connections
        title = Connections
        family = connections
        dimension = 0uptime.wg.connections total

      [traffic]
        name = traffic
        title = Traffic
        family = traffic
        units = mbit/s
        type = area
        dimension = pattern 0uptime.wg.traffic.*.received "rx - " last 1 1048576
        dimension = pattern 0uptime.wg.traffic.*.sent "tx - " last -1 1048576
    '';
  };

  # create a user for monitoring postgres
  services.postgresql.ensureUsers = [{ name = "netdata"; }];

  # allow streaming port
  networking.firewall.allowedTCPPorts = [18888];

  # forward everything else through nginx
  services.nginx.virtualHosts."netdata.0upti.me" = {
    forceSSL = true;
    useACMEHost = "main";

    basicAuth = secrets.netdata.auth;

    locations = {
      "/" = {
        proxyPass = "http://localhost:19999";
      };
    };
  };
}
