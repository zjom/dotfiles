# Git: lazygit in a tmux popup and as `lg` in fish, and gh.
{ config, ... }:
{
  flake.modules.homeManager.git-ui =
    { pkgs, ... }:
    {
      imports = with config.flake.modules.homeManager; [ git ];

      home.packages = [ pkgs.lazygit ];

      programs.fish.shellAliases.lg = "lazygit";

      programs.tmux.extraConfig = ''
        bind -N "Popup LazyGit" g popup -E -d "#{pane_current_path}" -w 90% -h 90% "lazygit"
        bind -N "Popup LazyGit" c-g popup -E -d "#{pane_current_path}" -w 90% -h 90% "lazygit"
      '';

      # On each machine, log in one time with `gh auth login`.
      programs.gh = {
        enable = true;
        gitCredentialHelper.enable = true;
        settings = {
          version = "1";
          git_protocol = "ssh";
        };
      };
    };
}
