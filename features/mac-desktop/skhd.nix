{
  flake.modules.homeManager.skhd = {
    services.skhd = {
      enable = true;
      config = builtins.readFile ./skhdrc;
    };
  };
}
