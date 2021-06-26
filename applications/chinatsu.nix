let
  secrets = import (../secrets.nix);
in
{
  imports = [
    (
      import (
        builtins.fetchGit {
          url = "git@gitlab.com:0upti.me/chinatsu.git";
          ref = "master";
        }
      )
    )
  ];

  services.chinatsu = {
    enable = true;

    databaseUrl = "postgres://chinatsu@/chinatsu";
    telegram = secrets.chinatsu.telegram;
    sentryDsn = "https://e4316c56f211449e92630b20afc0372c@sentry.io/5110926";
    mumbleRedirectUrl = "https://mumble.0upti.me/";

    wireguard = {
      server = {
        host = "0upti.me";
        port = 51820;
        publicKey = "4qLu8VJ2Lq/4mTSx9zY8IQwAs02dTvAB0zdySf2mimo=";
      };

      subnets = {
        ipv4 = "10.10.0.0";
        ipv6 = "fdb0:6e09:474b::0";
      };
    };

    hearthstone = secrets.chinatsu.hearthstone;

    joke = {
      chats = [ (-1001269054636) ];
    };
  };

  services.postgresql = {
    authentication = "local chinatsu chinatsu peer map=allow-root-chinatsu";
    identMap = "allow-root-chinatsu root chinatsu";

    ensureDatabases = [ "chinatsu" ];
    ensureUsers = [
      {
        name = "chinatsu";
        ensurePermissions = {
          "DATABASE chinatsu" = "ALL PRIVILEGES";
        };
      }
    ];
  };
}
