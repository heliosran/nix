{
  network = {
    description = "0upti.me infra";
    enableRollback = true;
  };

  konata = { ... }: {
    deployment.targetHost = "0upti.me";
    imports = [ ./machines/konata.nix ];
  };
}
