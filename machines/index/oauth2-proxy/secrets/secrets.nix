let
  keys = with import ../../../../keys.nix; [
    index
    k900
  ];
in
{
  "secrets.age".publicKeys = keys;
}
