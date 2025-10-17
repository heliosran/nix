{ pkgs, ... }:
{
  services.pipewire = {
    enable = true;
    pulse.enable = true;
    systemWide = true;
    wireplumber.extraConfig."dont-suspend-audio"."monitor.alsa.rules" = [
      {
        matches = [ { "node.name" = "alsa_output.platform-sound.*"; } ];
        actions.update-props."session.suspend-timeout-seconds" = 0;
      }
    ];
  };

  systemd.services = {
    # FIXME: write a real UCM profile for this
    amixer-hack = {
      before = [ "pipewire.service" ];
      after = [ "sound.target" ];
      wantedBy = [ "multi-user.target" ];

      path = [ pkgs.alsa-utils ];

      script = ''
        amixer -c Analog sset "PCM" 100%
        amixer -c Analog sset "Output 1" 100%
      '';

      serviceConfig.Type = "oneshot";
    };

    pipewire.wantedBy = [ "multi-user.target" ];
    wireplumber.wantedBy = [ "multi-user.target" ];
  };
}
