{
  stdenv,
  fetchFromGitLab,
  coreutils,
  hidapi,
  libusb1,
  mbedtls,
  pkg-config,
  qt6,
}:

stdenv.mkDerivation {
  pname = "openrgb";
  version = "1.0-rc1-unstable-2025-07-20";

  src = fetchFromGitLab {
    owner = "CalcProgrammer1";
    repo = "OpenRGB";
    rev = "a06d528d3bcdf96067673dccd1e9d138930bcd8f";
    hash = "sha256-mWemTFvUiMWhgNnGm4dAIeGU5ELKQsVneeBZcJHwccQ=";
  };

  postPatch = ''
    patchShebangs scripts/build-udev-rules.sh

    substituteInPlace scripts/build-udev-rules.sh \
      --replace-fail "/usr/bin/env chmod" "${coreutils}/bin/chmod"

    substituteInPlace OpenRGB.pro \
      --replace-fail lrelease "" \
      --replace-fail "/etc/systemd/system" "$out/lib/systemd/system"
  '';

  nativeBuildInputs = [
    pkg-config
    qt6.qmake
    qt6.wrapQtAppsHook
  ];

  buildInputs = [
    hidapi
    libusb1
    mbedtls
    qt6.qtbase
  ];
}
