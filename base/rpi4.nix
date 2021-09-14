{
  imports = [
    <nixos-hardware/raspberry-pi/4>
  ];

  fileSystems = {
    "/" = {
      device = "/dev/disk/by-label/NIXOS_SD";
      fsType = "ext4";
      options = [ "noatime" ];
    };
  };

  hardware.raspberry-pi."4".fkms-3d.enable = true;

  # HACK: extremely ugly workaround for https://github.com/NixOS/nixpkgs/issues/135828
  hardware.deviceTree.overlays = [
    {
      name = "rpi4-mmc-fix-overlay";
      dtsText = ''
        // SPDX-License-Identifier: GPL-2.0
        /dts-v1/;
        /plugin/;
        / {
          compatible = "brcm,bcm2711";
          fragment@1 {
            target = <&emmc2bus>;
            __overlay__ {
              dma-ranges = <0x00 0x00 0x00 0x00 0xfc000000>;
            };
          };
        };
      '';
    }
  ];

  powerManagement.cpuFreqGovernor = "ondemand";

  nixpkgs.localSystem = {
    system = "aarch64-linux";
    config = "aarch64-unknown-linux-gnu";
  };
}
