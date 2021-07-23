{
  network.description = "0upti.me infra";

  konata = { ... }: {
    deployment.targetHost = "0upti.me";
    imports = [ ./machines/konata.nix ];
  };
}
