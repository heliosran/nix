{pkgs, ...}: let
  exporter = pkgs.buildGoModule rec {
    pname = "minecraft-prometheus-exporter";
    version = "0.13.0";

    src = pkgs.fetchFromGitHub {
      owner = "dirien";
      repo = pname;
      rev = "v${version}";
      sha256 = "sha256-8g8IOGZxi+ZDPgUHaHXLFMwJWc5AwNE/GhAJ5dFDE+0=";
    };

    vendorSha256 = "sha256-Jk1EvFzMhHNMVRwuJ73cxgzgxzvT0NJlLq9GH8cXy/8=";
  };
in {
  systemd.services."minecraft-exporter" = {
    wantedBy = ["multi-user.target"];
    after = ["minecraft-server.service"];
    serviceConfig = {
      Type = "exec";
      User = "minecraft";
      ExecStart = "${exporter}/bin/minecraft-exporter --web.listen-address=0.0.0.0:9003 --mc.rcon-password=blorp --mc.world=/var/lib/minecraft/world --mc.mod-server-stats=papermc --mc.name-source=bukkit";
      Restart = "always";
    };
  };

  networking.firewall.interfaces.wg0.allowedTCPPorts = [9003];
}
