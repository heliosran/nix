let
  keys = import ../keys.nix;
in
  with keys; {
    "chinatsu.age".publicKeys = [k900 konata];
    "dns.age".publicKeys = [k900 konata kos-mos];
    "pleroma.age".publicKeys = [k900 konata];
    "vaultwarden.age".publicKeys = [k900 konata];
    "wireguard.age".publicKeys = [k900 konata];
  }
