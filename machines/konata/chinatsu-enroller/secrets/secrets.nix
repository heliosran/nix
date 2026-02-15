let
  keys = with import ../../../../keys.nix; [
    k900
    konata
  ];
in
{
  "config.age".publicKeys = keys;
}
