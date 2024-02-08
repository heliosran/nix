{
  rustPlatform,
  fetchFromGitHub,
}:
rustPlatform.buildRustPackage rec {
  pname = "ndproxy";
  version = "0.4.1";

  src = fetchFromGitHub {
    owner = "6-6-6";
    repo = "ndproxy";
    rev = "v${version}";
    hash = "sha256-AZIeDArqkFRS2u0ej2G+EmdaHefoWQVd69B8zJK6mn8=";
  };

  cargoLock.lockFile = ./Cargo.lock;

  postPatch = ''
    cp ${./Cargo.lock} Cargo.lock
  '';

  postInstall = ''
    substituteInPlace systemd/ndproxy.service --replace "/usr/bin/ndproxy" "$out/bin/ndproxy"
    install -Dm444 systemd/ndproxy.service $out/lib/systemd/system/ndproxy.service
  '';
}
