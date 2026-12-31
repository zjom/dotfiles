{
  flake.modules.homeManager.niri = { osConfig, ... }: {
    xdg.configFile."niri/config.kdl".text =
      builtins.replaceStrings [ "@bg@" ] [ "#${osConfig.settings.colors.bg}" ]
        (builtins.readFile ./niri.kdl);
  };
}
