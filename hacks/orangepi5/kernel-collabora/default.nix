{
  src,
  buildLinux,
  ...
}:
buildLinux {
  version = "6.7.0-rc8";
  modDirVersion = "6.7.0-rc8";

  inherit src;
  kernelPatches = [];

  extraMeta.branch = "6.7";
}
