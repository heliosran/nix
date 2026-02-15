let
  keys = with import ../../../../../keys.nix; [
    index
    k900
    konata
    miyuki
    morgana
    qb
    yui
  ];
in
{
  "dns.age".publicKeys = keys;
}
