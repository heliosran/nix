let
  keys = with import ../../../../keys.nix; [
    bananya
    k900
  ];
in
{
  "private-key.age".publicKeys = keys;
}
