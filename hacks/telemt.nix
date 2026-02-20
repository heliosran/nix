{
  lib,
  rustPlatform,
  fetchFromGitHub,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "telemt";
  version = "3.0.4";

  src = fetchFromGitHub {
    owner = "telemt";
    repo = "telemt";
    tag = finalAttrs.version;
    hash = "sha256-j0yqFS28lAFIChnFh70OQuJ+7lMcd2Mzov7ssJmUUnE=";
  };

  cargoHash = "sha256-Jvv0DAsUG8UH3C57u0YiGj28ulqSlSTOwliUcXBKLpM=";

  meta = {
    description = "MTProxy for Telegram on Rust + Tokio";
    homepage = "https://github.com/telemt/telemt";
    license = lib.licenses.unfree; # FIXME: nix-init did not find a license
    maintainers = with lib.maintainers; [ ];
    mainProgram = "telemt";
  };
})
