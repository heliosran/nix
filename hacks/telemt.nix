{
  lib,
  rustPlatform,
  fetchFromGitHub,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "telemt";
  version = "3.3.13";

  src = fetchFromGitHub {
    owner = "telemt";
    repo = "telemt";
    tag = finalAttrs.version;
    hash = "sha256-QdlYhXBn6rlRkCJE+3+JzphQmJdvptiIzvY/mlebVOM=";
  };

  cargoHash = "sha256-JfG4lFeQDekw0taNQknEQyw5sMyNZrtcL2qvz5K9u20=";

  meta = {
    description = "MTProxy for Telegram on Rust + Tokio";
    homepage = "https://github.com/telemt/telemt";
    license = lib.licenses.unfree;
    mainProgram = "telemt";
  };
})
