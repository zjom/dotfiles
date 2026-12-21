# The shell: fish and tmux as one session, sesh to select sessions, eza to list
# files, the prompt, and workmux for git worktrees in tmux windows.
{ config, inputs, ... }:
{
  nodes.shell =
    { pkgs, ... }:
    let
      # The full sesh picker, for the alt-S binding of fish and the c-o binding
      # of tmux. The wrapped fzf, fd and tmux come from PATH.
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
      imports = with config.nodes; [
        doen
        fish
        tmux
        fzf
        fd
        eza
      ];

      packages = [
        pkgs.sesh
        pkgs.starship
        pkgs.zoxide
        sesh-pick
        # workmux opens each git worktree in a tmux window.
        inputs.workmux.packages.${pkgs.stdenv.hostPlatform.system}.default
      ];

      entry = "fish";

      wrappers.doen.settings = {
        ls_header = false;
        ls_footer = false;
        git_autocommit = true;
      };

      wrappers.fish = {
        shellAliases = {
          do = "doen";
          tm = "tmux";
          wm = "workmux";
          ls = "eza";
          ll = "eza -l";
          la = "eza -a";
          lla = "eza -la";
          lt = "eza --tree";
          tree = "eza --tree";
        };

        # Inside tmux, the shell bindings of fzf open in a tmux popup.
        env.FZF_TMUX = "1";

        configFile.content = ''
          if status is-interactive
              zoxide init fish | source

              if test "$TERM" != dumb
                  starship init fish | source
              end
          end

          # This definition is a function, not an alias. The wrapper writes
          # aliases in double quotes. With double quotes, the shell runs the
          # picker when it defines the alias.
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

      wrappers.tmux.configAfter = ''
        # When the tmux server starts, tmux sets default-shell from $SHELL.
        # `nix develop` sets $SHELL to the bash of the dev shell. Thus, if the
        # server starts inside a dev shell, all later panes, windows and sessions
        # get bash. This setting pins fish.
        #
        # Each fish wrapper puts its own store path on PATH, and the desktop
        # session keeps the PATH of the fish of the login. After a rebuild,
        # `command -v fish` thus finds the fish of an old generation. Thus, use
        # the fish of the current system, which does not change.
        run-shell 'f=/run/current-system/sw/bin/fish; [ -x "$f" ] || f=$(command -v fish); tmux set-option -g default-shell "$f"'

        # On macOS, tmux-sensible sets default-command to a wrapper that runs
        # $SHELL, and default-command overrides default-shell. skhd starts kitty
        # with SHELL=/bin/sh, so new panes get sh. An empty default-command makes
        # tmux start default-shell as a login shell.
        set -g default-command ""

        bind "c-o" run-shell "sesh connect \"$(sesh-pick)\""
      '';
    };
}
