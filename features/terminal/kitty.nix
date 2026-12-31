{
  flake.modules.homeManager.kitty =
    {
      osConfig,
      pkgs,
      lib,
      ...
    }:
    let
      theme = pkgs.writeText "theme.conf" (
        with osConfig.settings.colors;
        ''
          # vim:ft=kitty
          ## name:     Vague
          ## author:   skewb1k
          ## license:  MIT
          ## upstream: https://github.com/vague-theme/vague-kitty/blob/main/vague.conf

          foreground               #${fg}
          background               #${bg}
          selection_foreground     #${fg}
          selection_background     #${line}
          cursor                   none
          url_color                #${purple}

          color0   #${line}
          color8   #${comment}
          color1   #${error}
          color9   #${brightRed}
          color2   #${plus}
          color10  #${brightGreen}
          color3   #${warning}
          color11  #${brightYellow}
          color4   #${keyword}
          color12  #${brightBlue}
          color5   #${purple}
          color13  #${brightPurple}
          color6   #${cyan}
          color14  #${brightCyan}
          color7   #${fg}
          color15  #${brightWhite}

          active_tab_foreground    #${fg}
          active_tab_background    #${line}
          inactive_tab_foreground  #${comment}
          inactive_tab_background  #${bg}
        ''
      );

      # On Linux, niri uses Super. Thus, kitty uses Ctrl+Alt, and Ctrl+Shift as
      # kitty_mod. The first match wins, so the longer keys come first. The
      # dashboard moves to D, because Ctrl+Alt+L focuses the right split.
      linuxKeys =
        if pkgs.stdenv.hostPlatform.isLinux then
          builtins.replaceStrings
            [ "ctrl+super+l " "ctrl+super" "super+shift" "super" ]
            [ "ctrl+alt+d " "ctrl+alt" "ctrl+shift" "ctrl+alt" ]
        else
          lib.id;
    in
    {
      xdg.configFile."kitty/kitty.app.icns" = lib.mkIf pkgs.stdenv.hostPlatform.isDarwin {
        source = ./kitty.app.icns;
      };
      programs.kitty.enable = true;
      programs.kitty.extraConfig =
        builtins.replaceStrings [ "include theme.conf" ] [ "include ${theme}" ]
          (linuxKeys (builtins.readFile ./kitty.conf));
    };
}
