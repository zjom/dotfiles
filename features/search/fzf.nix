{
  flake.modules.homeManager.fzf = { osConfig, lib, ... }: {
    programs.fzf = {
      enable = true;
      enableFishIntegration = true;
      defaultOptions = [
        "--cycle"
        "--pointer=▎"
        "--marker=▎"
        "--walker-skip=${lib.concatStringsSep "," osConfig.settings.searchIgnores}"
      ];
      colors =
        with osConfig.settings.colors;
        lib.mapAttrs (_: c: "#${c}") {
          inherit fg bg;
          hl = string;
          "fg+" = fg;
          "bg+" = line;
          "hl+" = string;
          gutter = bg;
          query = fg;
          info = comment;
          border = floatBorder;
          separator = line;
          scrollbar = line;
          prompt = keyword;
          pointer = func;
          marker = plus;
          spinner = warning;
          header = comment;
        };
    };
  };
}
