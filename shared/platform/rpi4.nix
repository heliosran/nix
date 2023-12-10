{
  lib,
  pkgs,
  pkgsHost,
  modulesPath,
  ...
}: let
  crossPkgs = pkgsHost.pkgsCross.aarch64-multiplatform;
in {
  imports = [
    "${modulesPath}/installer/sd-card/sd-image-aarch64.nix"
    ../../utils/no-zfs.nix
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
    kernelPackages = crossPkgs.linuxPackages_latest;
    kernelModules = ["g_serial"];
    kernelParams = lib.mkForce ["console=ttyS1,115200"];
    kernelPatches = [
      {
        patch = pkgs.fetchpatch {
          url = "https://github.com/torvalds/linux/commit/4a7e92551618f3737b305f62451353ee05662f57.patch";
          hash = "sha256-pjC31GwUd7qvJnVG9/vH4S36rAfqk9aA7GJkOiRzDlA=";
          revert = true;
        };
      }
    ];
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
