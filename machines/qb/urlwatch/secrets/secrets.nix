let
  keys = with import ../../../../keys.nix; [
    k900
    qb
  ];
in
{
  "config.age".publicKeys = keys;
}
