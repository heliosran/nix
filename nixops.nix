{
  network = {
    description = "0upti.me infra";
    enableRollback = true;
    storage.memory = { };
  };

  konata = {
    deployment.targetHost = "0upti.me";
    imports = [ ./machines/konata.nix ];
  };

  yui = {
    deployment.targetHost = "yui.home";
    imports = [ ./machines/yui.nix ];
  };
}
