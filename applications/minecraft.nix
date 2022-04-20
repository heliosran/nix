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
      package = servers.paper_1_18_2;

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

  networking.firewall.allowedUDPPorts = [19132];
}
