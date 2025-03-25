{ pkgs, ... }:
{
  services.pipewire = {
    enable = true;
    pulse.enable = true;
    systemWide = true;
  };

  systemd.services = {
    # FIXME: write a real UCM profile for this
    amixer-hack = {
      before = [ "pipewire.service" ];
      wantedBy = [ "multi-user.target" ];

      path = [ pkgs.alsa-utils ];

      script = ''
        amixer sset "Output 1" 36
      '';

      serviceConfig.Type = "oneshot";
    };

    pipewire.wantedBy = [ "multi-user.target" ];
    wireplumber.wantedBy = [ "multi-user.target" ];
  };
}
