{pkgs, ...}: {
  users.users.ksmbd = {
    description = "ksmbd utility user";
    isSystemUser = true;
    group = "media";
    home = "/media";
  };

  environment.systemPackages = [pkgs.ksmbd-tools];
  systemd.packages = [pkgs.ksmbd-tools];

  environment.etc = {
    "ksmbd/ksmbd.conf".text = ''
      [media]
      comment = media share
      path = /media
      writeable = yes
      inherit owner = yes
      guest ok = yes
      force user = ksmbd
      force group = media
    '';

    # user guest, no password
    "ksmbd/ksmbdpwd.db".text = ''
      guest:MdbP4NFq6TG3PFnX4MCJwA==
    '';
  };

  networking.firewall.allowedTCPPorts = [445];
}
