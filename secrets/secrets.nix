let
  keys = import ../keys.nix;
in
  with keys; {
    "chinatsu.age".publicKeys = [k900 konata];
    "dns.age".publicKeys = [k900 konata kos-mos];
    "netdata-auth.age".publicKeys = [k900 konata];
    "netdata-notifications.age".publicKeys = [k900 konata];
    "password.age".publicKeys = [k900 sayaka sayaka_wsl yuki yuki_wsl misaka konata kos-mos yui];
    "vaultwarden.age".publicKeys = [k900 konata];
    "wireguard.age".publicKeys = [k900 konata];
    "wireguard-kosmos.age".publicKeys = [k900 kos-mos];
    "wireguard-yui.age".publicKeys = [k900 yui];
  }
