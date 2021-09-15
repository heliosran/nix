{
  services.prometheus = {
    exporters.node = {
      enable = true;
      enabledCollectors = [ "processes" "systemd" "wifi" ];
      port = 9002;
    };

    scrapeConfigs = [
      {
        job_name = "yui";
        static_configs = [{
          targets = [ "localhost:9002" ];
        }];
      }
    ];
  };
}
