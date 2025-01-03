{
  services = {
    galene = {
      enable = true;

      httpAddress = "127.0.0.1";
      httpPort = 8444;
      insecure = true;

      dataDir = toString ./data;
      groupsDir = toString ./groups;
    };

    nginx = {
      upstreams.galene.servers."127.0.0.1:8444" = { };

      virtualHosts."chat.0upti.me".locations."/" = {
        proxyPass = "http://galene";
        proxyWebsockets = true;
      };
    };
  };

  networking.firewall = {
    allowedTCPPorts = [ 1194 ];
    allowedUDPPorts = [ 1194 ];
  };
}
