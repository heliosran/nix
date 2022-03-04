{
  services.prometheus.exporters.node = {
    enable = true;
    enabledCollectors = [ "processes" "systemd" "wifi" ];
    port = 9002;
  };
}
