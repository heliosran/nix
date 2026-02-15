let
  keys = with import ../../../../keys.nix; [
    bananya
    k900
  ];
in
{
  "password.age".publicKeys = keys;
}
