let
  secrets = import (../secrets.nix);
in
{
  services.netdata = {
    enable = true;

    config = {
      global = {
        "memory mode" = "dbengine";
        "dbengine multihost disk space" = "512";
      };
      web = {
        "bind to" = "localhost:19999";
      };
      statsd = {
        "update every" = 5;
      };
      health = {
        "silencers file" = "/etc/netdata/silencers.json";
      };
      "plugin:cgroups" = {
        "use unified cgroups" = "yes";
        "path to unified cgroups" = "/sys/fs/cgroup";
      };
    };

    python.extraPackages = ps: [ ps.psycopg2 ];
  };

  environment.etc = {
    "netdata/health_alarm_notify.conf".text = ''
      TELEGRAM_BOT_TOKEN="${secrets.netdata.telegram.token}"
      DEFAULT_RECIPIENT_TELEGRAM="${secrets.netdata.telegram.chat}"

      SEND_DISCORD="YES"
      DISCORD_WEBHOOK_URL="${secrets.netdata.discord.webhookUrl}"
      DEFAULT_RECIPIENT_DISCORD="${secrets.netdata.discord.chat}"
    '';

    "netdata/silencers.json".text = ''
      {
        "all": false,
        "type": "SILENCE",
        "silencers": [
          {"alarm": "web_service_slow"},
          {"alarm": "*packets_dropped*", "families": "wg0"}
        ]
      }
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

  # forward everything through nginx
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
