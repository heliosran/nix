{
  src,
  buildLinux,
  ...
}:
buildLinux {
  version = "6.8.0-rc1";
  modDirVersion = "6.8.0-rc1";

  inherit src;
  kernelPatches = [];

  extraMeta.branch = "6.8";
}
