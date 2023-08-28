{
  modulesPath,
  pkgsHost,
  ...
}: {
  imports = [
    "${modulesPath}/installer/sd-card/sd-image-aarch64.nix"
  ];

  # kill ZFS
  nixpkgs.overlays = [
    (_: super: {
      zfs = super.zfs // {meta.platforms = [];};
    })
  ];

  hardware = {
    enableRedistributableFirmware = true;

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
      {
        name = "rpi4-dwc2-overlay";
        dtsText = ''
          // SPDX-License-Identifier: GPL-2.0
          /dts-v1/;
          /plugin/;
          / {
            compatible = "brcm,bcm2711";
            fragment@0 {
              target = <&usb>;
              #address-cells = <0x01>;
              #size-cells = <0x01>;
              __overlay__ {
                compatible = "brcm,bcm2835-usb";
                dr_mode = "otg";
                g-np-tx-fifo-size = <0x20>;
                g-rx-fifo-size = <0x22e>;
                g-tx-fifo-size = <0x200 0x200 0x200 0x200 0x200 0x100 0x100>;
                status = "okay";
                phandle = <0x01>;
              };
            };
          };
        '';
      }
    ];
  };

  boot = {
    kernelPackages = pkgsHost.pkgsCross.aarch64-multiplatform.linuxPackages_latest;
    kernelModules = ["g_serial"];
    loader = {
      grub.enable = false;
      generic-extlinux-compatible.enable = true;
    };
  };

  systemd.services."serial-getty@ttyGS0" = {
    wantedBy = ["getty.target"];
    serviceConfig.Restart = "always";
  };

  powerManagement.cpuFreqGovernor = "ondemand";
}
