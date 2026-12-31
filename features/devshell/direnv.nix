{
  flake.modules.homeManager.direnv = {
    programs.direnv = {
      enable = true;
      enableFishIntegration = true;
      enableGitIntegration = true;
      nix-direnv.enable = true;
      silent = true;
    };
  };
}
