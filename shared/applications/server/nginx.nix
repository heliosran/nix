{pkgs, ...}: {
  services.nginx = {
    enable = true;
    package = pkgs.nginxMainline;

    recommendedOptimisation = true;
    recommendedTlsSettings = true;
    recommendedGzipSettings = true;
    recommendedBrotliSettings = true;
    recommendedProxySettings = true;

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

  networking.firewall = {
    allowedTCPPorts = [80 443];
    allowedUDPPorts = [443];
  };
}
