{pkgs}: let
  vpncScript = pkgs.writeShellScriptBin "vpnc-script" ''
    export CISCO_SPLIT_DNS="inplatlabs.ru inplatlabs-test.ru inplatdev.ru ipt-lab.ru ipt-merch.ru inplat-tech.ru"
    exec ${pkgs.vpnc-scripts}/bin/vpnc-script
  '';

  # use a branch with --local-id option
  openconnect = pkgs.openconnect.overrideAttrs (_: {
    patches = [
      (pkgs.fetchpatch {
        url = "https://gitlab.com/openconnect/openconnect/-/commit/b729fbe06f7cf38126ab15bd8646b89be34ecb58.diff";
        hash = "sha256-YUUhZVH6jyPTI5FsSpHC93BDSDMyA9QOY6/C7POXnlU=";
      })
    ];
  });
in
  pkgs.writeShellScriptBin "ipt-vpn" ''
    get_uuid() {
      lsblk -o mountpoint,uuid --json |
      jq -r '.blockdevices[] | select(.mountpoint == "/") | .uuid' |
      tr -d '\n' |
      sha256sum |
      cut -d ' ' -f 1 |
      tr '[:lower:]' '[:upper:]'
    }

    get_ybk_serial() {
      ${pkgs.gnutls}/bin/p11tool --list-token-urls | grep -v p11-kit-trust | grep -Eo "serial=([0-9a-f]+)" | cut "-d=" -f2 | tr -d '\n'
    }

    pin=$(rbw get "Yubikey $(get_ybk_serial)")
    sudo ${openconnect}/bin/openconnect \
      --certificate="pkcs11:id=%01;pin-value=$pin" \
      --authgroup=Dev_"''${1:-test}" \
      --servercert=pin-sha256:88fmkeVtZklRxmd4WxSFxNy0c5n31M1YBG1U4h9Z3Gk= \
      --unique-id=$(get_uuid) \
      --interface=ipt0 \
      --script=${vpncScript}/bin/vpnc-script \
      vpn.inplatlabs.ru
  ''
