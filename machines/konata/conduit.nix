{
  inputs,
  pkgs,
  ...
}: {
  services = {
    matrix-conduit = {
      enable = true;
      package = pkgs.rustPlatform.buildRustPackage {
        pname = "matrix-conduit";
        version = "0.6.0";

        src = inputs.conduit;

        cargoLock = {
          lockFile = "${inputs.conduit}/Cargo.lock";
          outputHashes = {
            "heed-0.10.6" = "sha256-rm02pJ6wGYN4SsAbp85jBVHDQ5ITjZZd+79EC2ubRsY=";
            "reqwest-0.11.9" = "sha256-wH/q7REnkz30ENBIK5Rlxnc1F6vOyuEANMHFmiVPaGw=";
            "ruma-0.8.2" = "sha256-TdhJaL08vNEb+OEMyxspgAVoRMUgvU2wqQHmAUEpQTM=";
          };
        };

        nativeBuildInputs = [pkgs.rustPlatform.bindgenHook];
        doCheck = false; # slow
      };
      settings.global = {
        address = "127.0.0.1";
        server_name = "conduit.0upti.me";
        database_backend = "rocksdb";
        allow_registration = false;
      };
    };

    nginx = {
      upstreams.conduit = {
        servers."127.0.0.1:6167" = {};
        extraConfig = "keepalive 16;";
      };

      virtualHosts = {
        "conduit.0upti.me" = {
          forceSSL = true;
          useACMEHost = "main";
          kTLS = true;

          locations = {
            "= /.well-known/matrix/server".extraConfig = ''
              add_header Content-Type application/json;
              add_header Access-Control-Allow-Origin *;
              return 200 '{"m.server": "conduit.0upti.me:443"}';
            '';
            "= /.well-known/matrix/client".extraConfig = ''
              add_header Content-Type application/json;
              add_header Access-Control-Allow-Origin *;
              return 200 '{"m.homeserver": {"base_url": "https://conduit.0upti.me/"}, "m.identity_server": {"base_url": "https://matrix.org/"}}';
            '';
            "/".proxyPass = "http://conduit";
          };
        };
      };
    };
  };
}
