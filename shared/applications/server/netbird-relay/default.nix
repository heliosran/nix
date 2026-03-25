{
  config,
  lib,
  pkgs,
  ...
}:
let
  turnCfg = config.x."0uptime".turn;
  certsDirectory = config.security.acme.certs."${turnCfg.hostname}".directory;
in
{
  imports = [
    ../turn.nix
  ];

  age.secrets."netbird-relay/environment".file = ./secrets/environment.age;

  systemd.services.netbird-relay = {
    after = [
      "network.target"
      "acme-${turnCfg.hostname}.service"
    ];
    wantedBy = [ "multi-user.target" ];

    environment = {
      NB_LISTEN_ADDRESS = "[::]:4443";
      NB_EXPOSED_ADDRESS = "rels://${turnCfg.hostname}:4443";
      NB_ENABLE_STUN = "0";
      NB_TLS_CERT_FILE = "${certsDirectory}/fullchain.pem";
      NB_TLS_KEY_FILE = "${certsDirectory}/key.pem";
      NB_METRICS_PORT = "9192";
    };

    serviceConfig = {
      ExecStart = lib.getExe pkgs.netbird-relay;
      EnvironmentFile = "/run/agenix/netbird-relay/environment";

      # hardening
      LockPersonality = true;
      MemoryDenyWriteExecute = true;
      NoNewPrivileges = true;
      PrivateMounts = true;
      PrivateTmp = true;
      ProtectClock = true;
      ProtectControlGroups = true;
      ProtectHome = true;
      ProtectHostname = true;
      ProtectKernelLogs = true;
      ProtectKernelModules = true;
      ProtectKernelTunables = true;
      ProtectSystem = true;
      RemoveIPC = true;
      RestrictNamespaces = true;
      RestrictRealtime = true;
      RestrictSUIDSGID = true;
    };
  };

  networking.firewall = {
    allowedTCPPorts = [ 4443 ];
    allowedUDPPorts = [ 4443 ];
  };

  environment.etc."alloy/netbird-relay.alloy".text = ''
    scrape_local "netbird_relay" {
      name = "netbird-relay"
      port = 9192
    }
  '';
}
