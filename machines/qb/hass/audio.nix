{ pkgs, ... }:
let
  alsa-ucm-conf' = pkgs.runCommand "opi5max-ucm-conf" { } ''
    cp -r --no-preserve=all ${pkgs.alsa-ucm-conf} $out

    # add armbian configs
    mkdir -p $out/share/alsa/ucm2/Rockchip/es8388
    cp -r ${../../../hacks/opi5max-ucm}/* $out/share/alsa/ucm2/Rockchip/es8388
    ln -s $out/share/alsa/ucm2/Rockchip/es8388/es8388.conf $out/share/alsa/ucm2/conf.d/simple-card/rk3588-es8388.conf 
  '';

  extraEnv.ALSA_CONFIG_UCM2 = "${alsa-ucm-conf'}/share/alsa/ucm2";
in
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

  environment.variables = extraEnv;

  systemd.services = {
    pipewire = {
      wantedBy = [ "multi-user.target" ];
      environment = extraEnv;
    };
    wireplumber = {
      wantedBy = [ "multi-user.target" ];
      environment = extraEnv;
    };
  };
}
