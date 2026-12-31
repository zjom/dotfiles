{
  flake.modules.homeManager.imv = {
    programs.imv = {
      enable = true;
      settings.options.background = "checks";
    };
  };
}
