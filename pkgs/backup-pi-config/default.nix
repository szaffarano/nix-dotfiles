{
  lib,
  writeShellApplication,
  coreutils,
  gnutar,
  gzip,
}:
(writeShellApplication {
  name = "backup-pi-config";
  runtimeInputs = [coreutils gnutar gzip];
  text = builtins.readFile ./backup-pi-config.sh;
})
// {
  meta = with lib; {
    licenses = licenses.mit;
    platforms = platforms.all;
    mainProgram = "backup-pi-config";
  };
}
