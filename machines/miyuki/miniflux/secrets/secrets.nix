let
  keys = with import ../../../../keys.nix; [
    k900
    miyuki
  ];
in
{
  "oidc-client-secret.age".publicKeys = keys;
}
