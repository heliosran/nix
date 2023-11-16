{
  src,
  buildLinux,
  ...
}:
buildLinux {
  version = "6.7.0-rc1";
  modDirVersion = "6.7.0-rc1";

  inherit src;
  kernelPatches = [
    {
      name = "orangepi5-dt-fixups";
      patch = ./dt-fixups.patch;
    }
  ];

  extraMeta.branch = "6.7";
}
