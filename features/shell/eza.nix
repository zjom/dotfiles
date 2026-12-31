{
  flake.modules.homeManager.eza = {
    programs.eza = {
      enable = true;
      enableFishIntegration = true;
      icons = "always";
    };
  };
}
