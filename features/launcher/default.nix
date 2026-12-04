# The launcher: walker with the elephant backend (./walker.nix). The menus in
# ./elephant/menus start the programs of the imported nodes.
{ config, ... }:
{
  nodes.launcher =
    { pkgs, ... }:
    {
      imports = with config.nodes; [
        walker
        elephant
        kitty
        tmux
        spotify-player
      ];

      packages = [
        pkgs.sesh
        pkgs.zoxide
      ];

      entry = "walker";
    };

  # walker talks to elephant over a socket, so elephant always runs. walker
  # also runs as a service, so the window opens without a start-up delay.
  flake.modules.homeManager.desktop =
    { osConfig, lib, ... }:
    let
      unit = description: {
        Description = description;
        After = [ "graphical-session.target" ];
        PartOf = [ "graphical-session.target" ];
        ConditionEnvironment = "WAYLAND_DISPLAY";
      };
    in
    {
      systemd.user.services.elephant = {
        Unit = unit "elephant, the walker backend";
        Install.WantedBy = [ "graphical-session.target" ];
        Service = {
          ExecStart = lib.getExe osConfig.wrappers.elephant.wrapper;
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
          ExecStart = "${lib.getExe osConfig.wrappers.walker.wrapper} --gapplication-service";
          Restart = "on-failure";
        };
      };
    };
}
