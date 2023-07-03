{pkgs, ...}: let
  flashmq = pkgs.flashmq.overrideAttrs (old: {
    patches = old.patches or [] ++ [./hack.patch];
  });
in {
  systemd.services.flashmq = {
    wantedBy = ["multi-user.target"];
    script = ''
      ${flashmq}/bin/flashmq --config ${./flashmq.conf};
    '';
  };

  networking.firewall.allowedTCPPorts = [1883 8883];
}
