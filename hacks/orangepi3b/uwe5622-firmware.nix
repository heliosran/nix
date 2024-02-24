{
  stdenv,
  fetchFromGitHub,
}:
stdenv.mkDerivation {
  pname = "uwe5622-firmware";
  version = "unstable-2024-01-01";

  src = fetchFromGitHub {
    owner = "armbian";
    repo = "firmware";
    rev = "6b6f053f6089e08dd2a675cda1ec813de2e842e2";
    hash = "sha256-LAHKmv5UmJJeDRDHf1RZaAhlqsprEGuwSNYGT2TeZ4g=";
    sparseCheckout = ["uwe5622"];
  };

  buildCommand = ''
    mkdir -p $out/lib/firmware
    cp -r $src/uwe5622 $out/lib/firmware
  '';

  compressFirmware = false;
}
