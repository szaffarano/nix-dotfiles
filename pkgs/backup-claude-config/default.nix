{
  lib,
  writeShellApplication,
  coreutils,
  gnutar,
  gzip,
  jq,
}:
(writeShellApplication {
  name = "backup-claude-config";
  runtimeInputs = [coreutils gnutar gzip jq];
  text = builtins.readFile ./backup-claude-config.sh;
})
// {
  meta = with lib; {
    licenses = licenses.mit;
    platforms = platforms.all;
    mainProgram = "backup-claude-config";
  };
}
