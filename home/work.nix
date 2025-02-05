{ pkgs, ... }:
let
  tvpn = pkgs.writeShellScriptBin "tvpn" ''
    action=''${1:-connect}
    if [[ "$action" == "connect" ]]; then
      (
        echo "connect gw-vpn.tcsbank.ru"
        echo "i.katsnelson"
        rbw get "Tinkoff VPN"
        rbw totp "Tinkoff VPN"
      ) | /opt/cisco/secureclient/bin/vpn -s
    else
      /opt/cisco/secureclient/bin/vpn "$@"
    fi
  '';
in
{
  home.packages = [
    tvpn
  ];
}
