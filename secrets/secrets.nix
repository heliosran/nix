let
  keys = import ../keys.nix;
in
with keys;
{
  "password.age".publicKeys = [ k900 sayaka yuki konata yui ];
  "vaultwarden.age".publicKeys = [ k900 konata ];
  "wireguard.age".publicKeys = [ k900 konata ];
}
