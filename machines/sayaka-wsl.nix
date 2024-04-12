{
  imports = [ ../shared/homenet-builders.nix ];

  nix.settings = {
    keep-derivations = true;
    keep-outputs = true;
  };
}
