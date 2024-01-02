{
  src,
  fetchpatch,
  buildLinux,
  ...
}:
buildLinux {
  version = "6.7.0-rc8";
  modDirVersion = "6.7.0-rc8";

  inherit src;
  kernelPatches = [
    {
      name = "orangepi5-dt-fixups";
      patch = ./dt-fixups.patch;
    }
    {
      name = "rk3588-usb-power-stall";
      patch = fetchpatch {
        url = "https://github.com/torvalds/linux/commit/44de8996ed5a10f08f2fe947182da6535edcfae5.patch";
        hash = "sha256-y+4xb9KnlITIt9SKXD28GwO85KsT9TJnH+dQIwvQbqE=";
      };
    }
  ];

  extraMeta.branch = "6.7";
}
