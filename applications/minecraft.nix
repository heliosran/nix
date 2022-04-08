{
  config,
  inputs,
  ...
}: let
  servers = inputs.minecraft-servers.packages.${config.nixpkgs.system};
in {
  services.minecraft-server = {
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
    };
  };

  networking.firewall.allowedUDPPorts = [19132];

  # live map
  services.nginx.virtualHosts."kos-mos.0upti.me" = {
    forceSSL = true;
    useACMEHost = "main";

    locations."/".proxyPass = "http://localhost:8123";
  };
}
