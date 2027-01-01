# The shell: fish and tmux as one session, sesh to select sessions, eza to list
# files, and the prompt.
{ config, ... }:
{
  flake.modules.homeManager.shell =
    { lib, pkgs, ... }:
    let
      # Local transfers need delta matching to reuse interrupted files.
      transfer = "${lib.getExe pkgs.rsync} -ah --partial-dir=.rsync-partial --no-whole-file --info=progress2 --no-inc-recursive";

      # The full sesh picker, for the alt-S binding of fish and the c-o binding
      # of tmux. fzf, fd and tmux come from PATH.
      sesh-pick = pkgs.writeShellApplication {
        name = "sesh-pick";
        # fzf expands the $name of the ctrl-r binding, not this script.
        excludeShellChecks = [ "SC2016" ];
        text = ''
          sesh list --icons | fzf-tmux -p 80%,70% \
            --no-sort --ansi --border-label ' sesh ' --prompt '⚡  ' \
            --header '  ^a all ^t tmux ^g configs ^x zoxide ^d tmux kill ^r rename ^f find' \
            --bind 'tab:down,btab:up' \
            --bind 'ctrl-a:change-prompt(⚡  )+reload(sesh list --icons)' \
            --bind 'ctrl-t:change-prompt(🪟  )+reload(sesh list -t --icons)' \
            --bind 'ctrl-g:change-prompt(⚙️  )+reload(sesh list -c --icons)' \
            --bind 'ctrl-x:change-prompt(📁  )+reload(sesh list -z --icons)' \
            --bind 'ctrl-f:change-prompt(🔎  )+reload(fd -H -d 2 -t d -E .Trash . ~)' \
            --bind 'ctrl-d:execute(tmux kill-session -t {2..})+change-prompt(⚡  )+reload(sesh list --icons)' \
            --bind 'ctrl-r:execute(printf "Rename %s to: " {2..}; read name; test -n "$name" && tmux rename-session -t {2..} "$name")+change-prompt(⚡  )+reload(sesh list --icons)' \
            --preview-window 'right:55%' \
            --preview 'sesh preview {}'
        '';
      };
    in
    {
      imports = with config.flake.modules.homeManager; [
        fish
        tmux
        eza
      ];

      home.packages = [
        pkgs.sesh
        sesh-pick
      ];

      programs.starship = {
        enable = true;
        enableFishIntegration = true;
      };
      programs.zoxide = {
        enable = true;
        enableFishIntegration = true;
      };
      home.sessionVariables.FZF_TMUX = "1";
      programs.fish = {
        shellAliases = {
          cpg = transfer;
          rmg = "rm -rv";
          tm = "tmux";
          tree = "eza --tree";
        };

        shellInit = ''
          function mvg --description "Move files with progress and remove empty source directories"
              ${transfer} --checksum --remove-source-files $argv; or return $status
              # Extra rsync options can mean dry runs, exclusions or non-source paths.
              test (count $argv) -ge 2; or return 0
              string match -rq -- '^-' $argv; and return 0

              set -l dest (path resolve -Z -- "$argv[-1]" | string split0)
              for src in $argv[1..-2]
                  test -d "$src"; or continue
                  string match -rq -- '^[^/]*:' "$src"; and continue
                  test -L (string replace -r '/+$' "" -- "$src" | string collect); and continue
                  set -l dir (path resolve -Z -- "$src" | string split0)
                  test "$dir" != /; or continue
                  string match -rq -- '^'(string escape --style=regex "$dir")'(/|$)' "$dest"; and continue
                  find "$dir" -depth -type d -empty -delete; or return $status
              end
              return 0
          end

          function s --description "Pick any sesh session with fzf and connect to it"
              sesh connect (sesh list --icons | fzf --ansi)
          end

          function sesh_sessions --description "Pick a session with fzf in the current pane"
              set -l session (sesh list -t -c | fzf --height 40% --reverse --border-label ' sesh ' --border --prompt '⚡  ')
              commandline -f repaint
              test -z "$session"; and return
              sesh connect $session
          end

          function sesh_all --description "The full sesh picker, in a tmux popup"
              set -l session (sesh-pick)
              commandline -f repaint
              test -z "$session"; and return
              sesh connect $session
          end

          if status is-interactive
              for mode in default insert
                  bind -M $mode alt-s sesh_sessions repaint
                  bind -M $mode alt-S sesh_all repaint
              end
          end
        '';
      };

      programs.tmux.extraConfig = ''
        # When the tmux server starts, tmux sets default-shell from $SHELL.
        # `nix develop` sets $SHELL to the bash of the dev shell. Thus, if the
        # server starts inside a dev shell, all later panes, windows and sessions
        # get bash. This setting pins fish.
        #
        set -g default-shell /run/current-system/sw/bin/fish
        # On macOS, tmux-sensible sets default-command to a wrapper that runs
        # $SHELL, and default-command overrides default-shell. An empty
        # default-command makes tmux start default-shell as a login shell.
        set -g default-command ""

        bind "c-o" run-shell "sesh connect \"$(sesh-pick)\""
      '';
    };
}
