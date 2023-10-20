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
        # see: https://github.com/torvalds/linux/blob/master/arch/arm/boot/dts/broadcom/bcm2711.dtsi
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
                pinctrl-0 = <&uart4_gpio8 &uart4_ctsrts_gpio10>;
                status = "okay";
              };
            };
          };
        '';
      }
      {
        name = "rpi4-dwc2-overlay";
        # see: https://github.com/torvalds/linux/blob/master/arch/arm/boot/dts/broadcom/bcm283x-rpi-usb-otg.dtsi
        dtsText = ''
          // SPDX-License-Identifier: GPL-2.0
          /dts-v1/;
          /plugin/;
          / {
            compatible = "brcm,bcm2711";
            fragment@0 {
              target = <&usb>;
              __overlay__ {
                dr_mode = "otg";
                g-rx-fifo-size = <256>;
                g-np-tx-fifo-size = <32>;
                g-tx-fifo-size = <256 256 512 512 512 768 768>;
                status = "okay";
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
