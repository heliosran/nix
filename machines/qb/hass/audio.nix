{ pkgs, ... }:
{
  services.pipewire = {
    enable = true;
    pulse.enable = true;
    systemWide = true;
    # otherwise first pw-play call fails
    socketActivation = false;
  };

  # FIXME: write a real UCM profile for this
  systemd.services.amixer-hack = {
    before = [ "pipewire.service" ];
    wantedBy = [ "multi-user.target" ];

    path = [ pkgs.alsa-utils ];

    script = ''
      amixer sset "Output 1" 36
    '';

    serviceConfig.Type = "oneshot";
  };
}
