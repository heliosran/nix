let
  keys = with import ../../../../../keys.nix; [
    index
    k900
  ];
in
{
  "oidc-client-secret.age".publicKeys = keys;
}
