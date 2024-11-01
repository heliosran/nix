{
  config,
  inputs,
  pkgs,
  ...
}:
{
  boot = {
    extraModulePackages = [
      (config.boot.kernelPackages.callPackage ./kernel.nix {
        src = inputs.amneziawg-linux-kernel-module;
      })
    ];

    kernelModules = [ "amneziawg" ];
  };

  nixpkgs.overlays = [
    (final: _: {
      amneziawg-tools = final.callPackage ./tools.nix { src = inputs.amneziawg-tools; };
    })
  ];

  environment.systemPackages = [ pkgs.amneziawg-tools ];
}
