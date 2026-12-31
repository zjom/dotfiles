# The launcher: walker with the elephant backend. The menus in
# ./elephant/menus start the programs of the desktop environment.
{ config, ... }:
{
  # walker talks to elephant over a socket, so elephant always runs. walker
  # also runs as a service, so the window opens without a start-up delay.
  flake.modules.homeManager.launcher =
    { pkgs, lib, ... }:
    let
      unit = description: {
        Description = description;
        After = [ "graphical-session.target" ];
        PartOf = [ "graphical-session.target" ];
        ConditionEnvironment = "WAYLAND_DISPLAY";
      };
    in
    {
      imports = with config.flake.modules.homeManager; [
        walker
        elephant
      ];
      systemd.user.services.elephant = {
        Unit = unit "elephant, the walker backend";
        Install.WantedBy = [ "graphical-session.target" ];
        Service = {
          ExecStart = lib.getExe pkgs.elephant;
          Restart = "on-failure";
          RestartSec = 1;
        };
      };

      systemd.user.services.walker = {
        Unit = unit "walker launcher" // {
          After = [
            "graphical-session.target"
            "elephant.service"
          ];
          # Not Requires: a switch restarts elephant, Requires stops walker with
          # it and nothing starts walker again, so every menu then cold-starts
          # GTK (~1s). walker reconnects to a restarted elephant by itself.
          Wants = [ "elephant.service" ];
        };
        Install.WantedBy = [ "graphical-session.target" ];
        Service = {
          ExecStart = "${lib.getExe pkgs.walker} --gapplication-service";
          Restart = "on-failure";
        };
      };
    };
}
