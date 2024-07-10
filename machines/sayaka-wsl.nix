{ lib, pkgs, ... }:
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

  system.activationScripts.copyWslKernel.text =
    let
      kernel = pkgs.callPackage ../hacks/wsl-kernel.nix { };
    in
    ''
      echo "installing WSL kernel image..."
      cp -f ${kernel}/bzImage /mnt/d/NixOS/bzImage
    '';

  systemd.oomd.enable = lib.mkForce true;
}
