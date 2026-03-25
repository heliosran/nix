{
  services.netbird = {
    # useRoutingFeatures = "server";

    clients.default = {
      name = "netbird";
      interface = "nb0";
      port = 51823;
    };
  };

  systemd.network.wait-online.ignoredInterfaces = [ "nb0" ];
}
