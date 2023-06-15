{
  rustPlatform,
  fetchFromGitHub,
}:
rustPlatform.buildRustPackage rec {
  pname = "ndproxy";
  version = "0.2.3";

  src = fetchFromGitHub {
    owner = "6-6-6";
    repo = "ndproxy";
    rev = "v${version}";
    hash = "sha256-JxT1UcxsbHxYKB30z4xD5fpfOgAW339AahWMGAPbx/o=";
  };

  cargoPatches = [./add-cargo-lock.patch];
  cargoHash = "sha256-mDYzHKqVnah95U0+GzGrIM//auDNpQAyP+U8w9QVdKk=";

  postInstall = ''
    substituteInPlace systemd/ndproxy.service --replace "/usr/bin/ndproxy" "$out/bin/ndproxy"
    install -Dm444 systemd/ndproxy.service $out/lib/systemd/system/ndproxy.service
  '';
}
