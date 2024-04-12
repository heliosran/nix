{
  # Kill ZFS so it doesn't prevent building latest kernel
  nixpkgs.overlays = [
    (_: prev: {
      zfs = prev.zfs.overrideAttrs (_: {
        meta.platforms = [ ];
      });
    })
  ];
}
