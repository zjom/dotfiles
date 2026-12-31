{
  flake.modules.homeManager.fd = { osConfig, ... }: {
    programs.fd = {
      enable = true;
      ignores = osConfig.settings.searchIgnores;
    };
  };
}
