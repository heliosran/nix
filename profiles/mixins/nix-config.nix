{
  nix = {
    distributedBuilds = true;

    gc = {
      automatic = true;
      options = "--delete-older-than 1d";
    };
  };
}
