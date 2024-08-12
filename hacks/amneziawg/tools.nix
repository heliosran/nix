{ wireguard-tools, src }:
wireguard-tools.overrideAttrs (old: {
  pname = "amneziawg-tools";
  version = src.rev;

  inherit src;

  postFixup = builtins.replaceStrings [ "wg-quick" ] [ "awg-quick" ] old.postFixup;
})
