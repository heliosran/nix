let
  keys = with import ../../../../keys.nix; [
    k900
    miyuki
  ];
in
{
  "secrets.age".publicKeys = keys;
}
