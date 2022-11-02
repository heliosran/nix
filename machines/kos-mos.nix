{
  pkgs,
  lib,
  modulePath,
  ...
}: {
  imports = [
    ../shared/platform/oci.nix
    ../shared/server.nix

    # ../shared/server/acme.nix
    # ../shared/server/nginx.nix

    ../shared/server/node_exporter.nix
    # ../shared/server/nginx_exporter.nix
    ../shared/server/cadvisor.nix
    ../shared/server/promtail.nix

    ../shared/server/tailscale-exit-node.nix

    # ./kos-mos/minecraft.nix
  ];

  boot.tmpOnTmpfs = lib.mkForce false;
}
