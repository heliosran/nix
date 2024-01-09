{
  src,
  buildLinux,
  ...
}:
buildLinux {
  version = "6.7.0";
  modDirVersion = "6.7.0";

  inherit src;
  kernelPatches = [];

  extraMeta.branch = "6.7";
}
