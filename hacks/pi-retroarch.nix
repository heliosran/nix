{pkgs, ...}: {
  services = {
    xserver = {
      enable = true;
      resolutions = [
        {
          x = 1920;
          y = 1080;
        }
      ];
      desktopManager.retroarch = {
        enable = true;
        package = pkgs.retroarch.override {cores = [pkgs.libretro.parallel-n64];};
      };
      displayManager = {
        sddm.enable = true;
        autoLogin = {
          enable = true;
          user = "k900";
        };
      };
    };
    pipewire = {
      enable = true;
      pulse.enable = true;
      alsa.enable = true;
      media-session.enable = false;
      wireplumber.enable = true;
    };
  };
}
