{pkgs, ...}: {
  systemd.user = {
    paths.auto-fix-vscode = {
      wantedBy = ["default.target"];
      pathConfig.PathChanged = "/home/k900/.vscode-server/bin";
    };

    services.auto-fix-vscode.script = ''
      for i in /home/k900/.vscode-server/bin/*; do
        echo "Fixing vscode-server in $i..."
        ln -sf ${pkgs.nodejs_16}/bin/node $i/node
      done
    '';
  };
}
