{pkgs, ...}: {
  services.nginx = {
    enable = true;
    package = pkgs.nginxMainline;

    recommendedOptimisation = true;
    recommendedTlsSettings = true;
    recommendedGzipSettings = true;
    recommendedProxySettings = true;

    statusPage = true;

    # give Nginx access to our certs
    group = "acme";

    # FIXME: broken?
    validateConfig = false;
  };

  networking.firewall.allowedTCPPorts = [80 443];
}
