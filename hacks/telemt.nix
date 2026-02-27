{
  lib,
  rustPlatform,
  fetchFromGitHub,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "telemt";
  version = "3.1.2";

  src = fetchFromGitHub {
    owner = "telemt";
    repo = "telemt";
    tag = finalAttrs.version;
    hash = "sha256-yLQo3UBHPLRAIhYdrhzETLaBOBzR61zxvpWvtAxXGWg=";
  };

  cargoHash = "sha256-U53myepHEZhKI9O7xfJt3NWcVDiHhE+J0L2nCTSh/XU=";

  meta = {
    description = "MTProxy for Telegram on Rust + Tokio";
    homepage = "https://github.com/telemt/telemt";
    license = lib.licenses.unfree; # FIXME: nix-init did not find a license
    maintainers = with lib.maintainers; [ ];
    mainProgram = "telemt";
  };
})
