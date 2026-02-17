let
  keys = with import ../../../../keys.nix; [
    k900
    miyuki
  ];
in
{
  "config.age".publicKeys = keys;
}
