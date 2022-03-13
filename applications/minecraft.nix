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
    };
  };

  networking.firewall = {
    allowedTCPPorts = [8123];
    allowedUDPPorts = [19132];
  };
}
