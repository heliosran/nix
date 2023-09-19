{
  src,
  buildLinux,
  runCommand,
  ...
}:
buildLinux {
  version = "6.6.0-rc1";
  modDirVersion = "6.6.0-rc1";

  inherit src;
  kernelPatches = [
    {
      name = "orangepi5-dts-prereqs";
      patch = ./orangepi5-dt-prereqs.patch;
    }
    {
      name = "orangepi5-dts";
      patch = runCommand "orangepi5-dts.patch" {} ''
        diff -u /dev/null ${./orangepi5.dts} | sed s@${./orangepi5.dts}@b/arch/arm64/boot/dts/rockchip/rk3588s-orangepi-5.dts@ > $out || true
      '';
    }
  ];

  extraMeta.branch = "6.6";
}
