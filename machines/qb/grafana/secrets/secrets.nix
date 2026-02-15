let
  keys = with import ../../../../keys.nix; [
    k900
    qb
  ];
in
{
  "oidc-client-secret.age".publicKeys = keys;
  "secret-key.age".publicKeys = keys;
}
