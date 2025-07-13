{ lib, ... }:
{
  imports = [ ../shared/homenet-builders.nix ];

  nix = {
    settings = {
      keep-derivations = true;
      keep-outputs = true;
    };

    buildMachines = [
      {
        protocol = "ssh-ng";
        sshUser = "k900";
        hostName = "darwin-build-box.nix-community.org";
        systems = [
          "aarch64-darwin"
          "x86_64-darwin"
        ];
        maxJobs = 4;
        supportedFeatures = [ "big-parallel" ];
      }
    ];
  };

  systemd = {
    oomd.enable = lib.mkForce true;
    timers.magic-gc.enable = false;

    # FIXME: hack for https://github.com/microsoft/WSL/issues/13249
    network.links."50-ethernet" = {
      matchConfig.MACAddress = "d8:43:ae:5d:47:c1";
      linkConfig.TCP6SegmentationOffload = false;
    };
  };
}
