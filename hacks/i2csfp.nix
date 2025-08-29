{ stdenv, src }:
stdenv.mkDerivation {
  pname = "i2csfp";
  version = "0.0.0";

  inherit src;

  buildPhase = ''
    $CC i2csfp.c -O2 -o i2csfp
  '';

  installPhase = ''
    install i2csfp -Dm555 $out/bin/i2csfp
  '';
}
