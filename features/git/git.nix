{
  flake.modules.homeManager.git = {
    programs.git = {
      enable = true;
      ignores = [ "**/.claude/settings.local.json" ];
      settings = {
        user = {
          name = "Zihan Jin";
          email = "admin@zihanjin.com";
        };
        init.defaultBranch = "main";
      };
    };
  };
}
