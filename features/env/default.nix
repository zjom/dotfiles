{ config, ... }:
{
  flake.modules.homeManager.env = {
    imports = with config.flake.modules.homeManager; [
      shell
      rex
      search
      editor
      codex
      git-ui
      devshell
      secrets
      nh
      spotify-player
    ];
  };
}
