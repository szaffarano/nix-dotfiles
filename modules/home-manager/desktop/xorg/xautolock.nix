{
  config,
  lib,
  pkgs,
  ...
}: let
  cfg = config.desktop.xorg.xautolock;
  idleMinutes = 5;
  graceSecs = 5;

  # Sleep/hibernate path: xss-lock runs this straight from logind, no grace period.
  lockCmd = pkgs.writeShellScript "lock" ''
    exec ${pkgs.i3lock-color}/bin/i3lock-color -n -F -i "$(${lib.getExe pkgs.wallpaper})" --color ${config.colorScheme.palette.base00}
  '';

  # Idle path: xautolock runs this; any input during the grace period cancels the lock.
  idleLock = pkgs.writeShellScript "idle-lock" ''
    img=''$(${lib.getExe pkgs.wallpaper})

    ${pkgs.feh}/bin/feh --auto-zoom --fullscreen --hide-pointer --borderless --no-menus "$img" &
    overlay=$!

    start=$(${pkgs.coreutils}/bin/date +%s%3N)
    while :; do
      now=$(${pkgs.coreutils}/bin/date +%s%3N)
      elapsed=$((now - start))
      idle=$(${pkgs.xprintidle}/bin/xprintidle)
      # Idle time below the elapsed time means input happened during the grace period.
      if [ "$idle" -lt "$elapsed" ]; then
        kill "$overlay" 2>/dev/null
        exit 0
      fi
      [ "$elapsed" -ge ${toString (graceSecs * 1000)} ] && break
      sleep 0.1
    done

    kill "$overlay" 2>/dev/null
    wait "$overlay" 2>/dev/null
    ${pkgs.systemd}/bin/loginctl lock-session "$XDG_SESSION_ID"
  '';
in
  with lib; {
    options.desktop.xorg.xautolock.enable = mkEnableOption "screen locker (xss-lock + xautolock)";

    config = mkIf cfg.enable {
      services.screen-locker = {
        enable = true;
        lockCmd = "${lockCmd}";
        xautolock.enable = false;
        xss-lock.extraOptions = ["--transfer-sleep-lock"];
      };

      # xss-lock must not lock on the X screensaver timeout, or the idle grace period is bypassed.
      systemd.user.services.xss-lock.Service.ExecStartPre = mkForce "${pkgs.xset}/bin/xset s off";

      systemd.user.services.xautolock-session = {
        Unit = {
          Description = "xautolock, idle locker with grace period";
          After = ["graphical-session.target"];
          PartOf = ["graphical-session.target"];
        };
        Install.WantedBy = ["graphical-session.target"];
        Service = {
          ExecStart = "${pkgs.xautolock}/bin/xautolock -time ${toString idleMinutes} -locker ${idleLock} -detectsleep";
          Restart = "always";
        };
      };
    };
  }
