{
  services.nginx.virtualHosts."succ.yui.home" = {
    serverAliases = ["yui.0uptime.ts.0upti.me"];
    addSSL = true;
    sslCertificate = "/etc/nginx/ssl.cer";
    sslCertificateKey = "/etc/nginx/ssl.key";

    locations."/" = {
      proxyPass = "http://succ.home/";
      proxyWebsockets = true;
    };
  };
}
