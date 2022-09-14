{
  config,
  inputs,
  ...
}: let
  servers = inputs.minecraft-servers.packages.${config.nixpkgs.system};
in {
  services = {
    minecraft-server = {
      enable = true;

      eula = true;
      declarative = true;

      openFirewall = true;
      package = servers.paper_1_19;

      jvmOpts =
        "-Xms16G -Xmx16G -XX:+UseG1GC -XX:+ParallelRefProcEnabled -XX:MaxGCPauseMillis=200 "
        + "-XX:+UnlockExperimentalVMOptions -XX:+DisableExplicitGC -XX:+AlwaysPreTouch "
        + "-XX:G1NewSizePercent=30 -XX:G1MaxNewSizePercent=40 -XX:G1HeapRegionSize=8M "
        + "-XX:G1ReservePercent=20 -XX:G1HeapWastePercent=5 -XX:G1MixedGCCountTarget=4 "
        + "-XX:InitiatingHeapOccupancyPercent=15 -XX:G1MixedGCLiveThresholdPercent=90 "
        + "-XX:G1RSetUpdatingPauseTimePercent=5 -XX:SurvivorRatio=32 -XX:+PerfDisableSharedMem "
        + "-XX:MaxTenuringThreshold=1";

      serverProperties = {
        difficulty = "normal";
        motd = "Beep boop.";
        enable-rcon = true;
        "rcon.password" = "blorp";
        "rcon.port" = 25575;
        view-distance = 24;
        simulation-distance = 24;
      };
    };

    # live map
    nginx.virtualHosts."kos-mos.0upti.me" = {
      forceSSL = true;
      useACMEHost = "main";

      locations."/".proxyPass = "http://localhost:8123";
    };
  };

  systemd.services.minecraft-server.serviceConfig.Restart = "always";

  networking.firewall = {
    allowedUDPPorts = [19132];
    interfaces.tailscale0.allowedTCPPorts = [9003]; # exporter
  };
}
