let
  keys = with import ../../../../../keys.nix; [
    k900
    konata
    miyuki
  ];
in
{
  "environment.age".publicKeys = keys;
}
