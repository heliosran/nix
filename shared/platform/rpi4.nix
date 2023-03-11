{
  inputs,
  pkgs,
  modulesPath,
  ...
}: {
  imports = [
    inputs.nixos-hardware.nixosModules.raspberry-pi-4
    "${modulesPath}/installer/sd-card/sd-image-aarch64.nix"
  ];

  # kill ZFS
  nixpkgs.overlays = [
    (_: super: {
      zfs = super.zfs // {meta.platforms = [];};
    })
  ];

  hardware = {
    raspberry-pi."4".dwc2.enable = true;
    wirelessRegulatoryDatabase = true;

    opengl.enable = true;
    deviceTree.overlays = [
      {
        name = "rpi4-cma-overlay";
        dtsText = ''
          // SPDX-License-Identifier: GPL-2.0
          /dts-v1/;
          /plugin/;
          / {
            compatible = "brcm,bcm2711";
            fragment@0 {
              target = <&cma>;
              __overlay__ {
                size = <(512 * 1024 * 1024)>;
              };
            };
          };
        '';
      }
      {
        name = "rpi4-uart4-overlay";
        dtsText = ''
          // SPDX-License-Identifier: GPL-2.0
          /dts-v1/;
          /plugin/;
          / {
            compatible = "brcm,bcm2711";
            fragment@0 {
              target = <&uart4>;
              __overlay__ {
                pinctrl-names = "default";
                pinctrl-0 = <&uart4_gpio8>;
                status = "okay";
              };
            };

            fragment@1 {
              target = <&uart4_gpio8>;
              __dormant__ {
                brcm,pins = <8 9 10 11>;
                brcm,pull = <0 2 2 0>;
              };
            };

            __overrides__ {
              ctsrts = <0>,"=1";
            };
          };
        '';
      }
    ];
  };

  boot = {
    # HACK: pin to LTS for now until the wireless issues with 6.2 are resolved
    # see: https://lore.kernel.org/linux-wireless/d6851c2b-7966-6cb4-a51c-7268c60e0a86@marcan.st/
    kernelPackages = pkgs.linuxPackages_6_1;
    kernelModules = ["g_serial"];
  };

  systemd.services."serial-getty@ttyGS0" = {
    wantedBy = ["getty.target"];
    serviceConfig.Restart = "always";
  };

  powerManagement.cpuFreqGovernor = "ondemand";
}
