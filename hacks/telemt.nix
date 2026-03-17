{
  lib,
  rustPlatform,
  fetchFromGitHub,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "telemt";
  version = "3.3.20";

  src = fetchFromGitHub {
    owner = "telemt";
    repo = "telemt";
    tag = finalAttrs.version;
    hash = "sha256-hCe95TLIxl9TwbyI9x88+lGOqrzVSVAcxUFQfLnN3wU=";
  };

  cargoHash = "sha256-hqADyTxO92mfn9++qB+uazixkQpxgO6qspE8mp2trfk=";

  meta = {
    description = "MTProxy for Telegram on Rust + Tokio";
    homepage = "https://github.com/telemt/telemt";
    license = lib.licenses.unfree;
    mainProgram = "telemt";
  };
})
