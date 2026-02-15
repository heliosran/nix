let
  keys = with import ../../../../keys.nix; [
    k900
    morgana
  ];
in
{
  "secrets.age".publicKeys = keys;
}
