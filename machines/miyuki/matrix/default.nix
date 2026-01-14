{
  imports = [
    ./federation-monitoring
    ./heisenbridge.nix
  ];

  services = {
    matrix-continuwuity = {
      enable = true;
      settings = {
        global = {
          server_name = "0upti.me";
          address = [ "127.0.0.1" ];
          port = [ 6167 ];

          well_known = {
            server = "matrix.0upti.me:443";
            client = "https://matrix.0upti.me";
          };
        };
      };
    };

    nginx = {
      upstreams.matrix.servers."127.0.0.1:6167" = { };

      virtualHosts = {
        "matrix.0upti.me".locations."/".proxyPass = "http://matrix";
        "0upti.me".locations."/.well-known/matrix".proxyPass = "http://matrix";
      };
    };
  };
}
