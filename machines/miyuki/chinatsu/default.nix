{ inputs, ... }:
{
  imports = [ inputs.chinatsu.nixosModules.default ];

  age.secrets."chinatsu/config".file = ./secrets/config.age;

  services = {
    chinatsu = {
      enable = true;
      enableEnroller = true;
      configFile = "/run/agenix/chinatsu/config";
    };

    postgresql = {
      enableTCPIP = true;
      authentication = ''
        local chinatsu chinatsu peer map=allow-root-chinatsu
        host chinatsu chinatsu 100.64.0.0/16 scram-sha-256
      '';
      identMap = "allow-root-chinatsu root chinatsu";

      ensureDatabases = [ "chinatsu" ];
      ensureUsers = [
        {
          name = "chinatsu";
          ensureDBOwnership = true;
        }
      ];
    };
  };

  networking.firewall.interfaces.tailscale0.allowedTCPPorts = [ 5432 ];
}
