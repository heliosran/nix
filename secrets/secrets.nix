let
  keys = import ../keys.nix;
in
  with keys; {
    "chinatsu.age".publicKeys = [k900 konata];
    "dns.age".publicKeys = [k900 konata];
    "mtg.age".publicKeys = [k900 kos-mos];
    "netdata-auth.age".publicKeys = [k900 konata];
    "netdata-notifications.age".publicKeys = [k900 konata];
    "password.age".publicKeys = [k900 sayaka sayaka_wsl yuki yuki_wsl konata kos-mos yui];
    "vaultwarden.age".publicKeys = [k900 konata];
    "wireguard.age".publicKeys = [k900 konata];
    "wireguard-kosmos.age".publicKeys = [k900 kos-mos];
  }
