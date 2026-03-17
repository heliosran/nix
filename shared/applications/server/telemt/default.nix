{ pkgs, ... }:
let
  telemt = pkgs.callPackage ../../../../hacks/telemt.nix { };
in
{
  age.secrets."telemt/config".file = ./secrets/config.age;

  systemd.services.telemt = {
    wantedBy = [ "multi-user.target" ];
    after = [ "network-online.target" ];
    wants = [ "network-online.target" ];

    serviceConfig = {
      ExecStart = "${telemt}/bin/telemt %d/config.toml --log-level=silent";
      DynamicUser = true;
      LoadCredential = [ "config.toml:/run/agenix/telemt/config" ];
      StateDirectory = "telemt";
      LimitNOFILE = "524288:524288";
    };
  };

  networking.firewall.allowedTCPPorts = [ 3333 ];

  environment.etc."alloy/telemt.alloy".text = ''
    scrape_local "telemt" {
      name = "telemt"
      port = 9033
    }
  '';
}
