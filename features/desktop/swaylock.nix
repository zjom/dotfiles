{
  flake.modules.homeManager.swaylock =
    { osConfig, ... }:
    let
      inherit (osConfig.settings) colors;
    in
    {
      programs.swaylock = {
        enable = true;
        settings = with colors; {
          color = bg;
          show-failed-attempts = true;
          font = "JetBrains Mono";
          indicator-radius = 80;
          indicator-thickness = 6;

          inside-color = bg;
          inside-clear-color = bg;
          inside-caps-lock-color = bg;
          inside-ver-color = bg;
          inside-wrong-color = bg;

          ring-color = line;
          ring-clear-color = warning;
          ring-caps-lock-color = warning;
          ring-ver-color = keyword;
          ring-wrong-color = error;

          key-hl-color = keyword;
          caps-lock-key-hl-color = string;
          bs-hl-color = func;
          caps-lock-bs-hl-color = func;

          line-uses-inside = true;
          separator-color = "00000000";

          text-color = fg;
          text-clear-color = warning;
          text-caps-lock-color = warning;
          text-ver-color = keyword;
          text-wrong-color = error;
        };
      };
    };
}
