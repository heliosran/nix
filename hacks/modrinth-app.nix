{
  lib,
  stdenv,
  fetchurl,
  dpkg,
  autoPatchelfHook,
  wrapGAppsHook,
  gtk3,
  webkitgtk,
  glib-networking,
  openssl_1_1,
  jdk17,
  openal,
  libpulseaudio,
}:
stdenv.mkDerivation rec {
  pname = "modrinth-app";
  version = "0.5.3";

  src = fetchurl {
    url = "https://launcher-files.modrinth.com/versions/${version}/linux/modrinth-app_${version}_amd64.deb";
    hash = "sha256-BsP4A2Lq8XaV27UV651AQ21G5jXG6wF2B2+bq0C8l4I=";
  };

  unpackPhase = ''
    dpkg-deb -x $src .
  '';

  nativeBuildInputs = [dpkg autoPatchelfHook wrapGAppsHook];
  buildInputs = [gtk3 webkitgtk glib-networking openssl_1_1];

  installPhase = ''
    mv usr $out
  '';

  preFixup = ''
    gappsWrapperArgs+=(
      --prefix PATH : ${lib.makeSearchPath "bin/java" [jdk17]}
      --set LD_LIBRARY_PATH ${lib.makeLibraryPath [openal libpulseaudio]}
    )
  '';
}
