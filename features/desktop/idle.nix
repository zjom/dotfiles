# swayidle locks the screen with swaylock.
{
  flake.modules.homeManager.desktop =
    {
      config,
      lib,
      osConfig,
      ...
    }:
    let
      lock = "${lib.getExe config.programs.swaylock.package} -f";
    in
    {
      services.swayidle = {
        enable = true;
        timeouts = [
          {
            timeout = 300;
            command = lock;
          }
          {
            timeout = 360;
            command = "${lib.getExe osConfig.programs.niri.package} msg action power-off-monitors";
          }
        ];
        events = {
          before-sleep = lock;
          lock = lock;
        };
      };
    };
}
