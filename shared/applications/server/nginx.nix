{pkgs, ...}: {
  services = {
    nginx = {
      enable = true;
      package = pkgs.nginxMainline;

      recommendedOptimisation = true;
      recommendedTlsSettings = true;
      recommendedGzipSettings = true;
      recommendedBrotliSettings = true;
      # Intentionally disabled because it causes an nginx rebuild
      # recommendedZstdSettings = true;
      recommendedProxySettings = true;

      proxyResolveWhileRunning = true;
      resolver.addresses = ["127.0.0.53"];

      statusPage = true;

      # give Nginx access to our certs
      group = "acme";

      appendConfig = ''
        worker_processes auto;
      '';
      eventsConfig = ''
        worker_connections 2048;
      '';
    };

    resolved.enable = true;
  };

  networking.firewall = {
    allowedTCPPorts = [80 443];
    allowedUDPPorts = [443];
  };
}
