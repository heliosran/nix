{
  services.prometheus = {
    enable = true;
    listenAddress = "127.0.0.1";
    port = 9001;
    globalConfig.scrape_interval = "15s";
  };
}
