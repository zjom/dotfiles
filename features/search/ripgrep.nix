{
  flake.modules.homeManager.ripgrep = { osConfig, ... }: {
    programs.ripgrep = {
      enable = true;
      arguments = [
        "--hidden"
        "--smart-case"
        "--glob=!.DS_Store"
      ]
      ++ map (dir: "--glob=!${dir}/*") osConfig.settings.searchIgnores;
    };
  };
}
