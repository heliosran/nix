let
  secrets = import (../secrets.nix);
in
{
  services.netdata = {
    enable = true;

    config = {
      global = {
        "memory mode" = "dbengine";
        "dbengine disk space" = 512;
      };
      web = {
        "bind to" = "localhost:19999 *:18888=streaming";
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