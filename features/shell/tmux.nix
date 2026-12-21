{ leaf, ... }:
{
  nodes.tmux =
    leaf
      {
        name = "tmux";
        home = w: { xdg.configFile."tmux/tmux.conf".source = w.constructFiles.generatedConfig.outPath; };
      }
      (
        {
          config,
          lib,
          pkgs,
          ...
        }:
        {
          wrappers.tmux = {
            sourceSensible = true;
            secureSocket = false;
            prefix = "C-Space";
            terminal = "screen-256color";
            mouse = true;
            escapeTime = 10;
            historyLimit = 2000;
            statusKeys = "vi";
            modeKeys = "vi";

            # Plugin settings. The plugins below read these settings when they load.
            configBefore = ''
              set -g @minimal-tmux-status "top"
              set -g @minimal-tmux-right false
              set -g @minimal-tmux-indicator-str '#S'
            '';

            plugins = with pkgs.tmuxPlugins; [
              yank
              minimal-tmux-status
            ];

            configAfter = ''
              set -g detach-on-destroy off     # Stay in tmux when session closes
              set -g renumber-windows on       # No gaps after closing windows

              set -a terminal-features "screen-256color:RGB"

              # Since tmux 3.8, popups have a dark grey background by default. Use
              # the terminal background, as in panes.
              set -g popup-style default
              set -g popup-border-style fg=#${config.settings.colors.floatBorder}

              bind -N "Split pane vertically" v split-window -hc "#{pane_current_path}"
              bind '|' split-window -hc "#{pane_current_path}"
              bind -N "Split pane horizontally" '"' split-window -vc "#{pane_current_path}"
              bind -N "New window" c new-window -c "#{pane_current_path}"

              unbind M-o
              bind -N "Rotate pane" "#" rotate-window

              # kitty maps keys to the D, S and L bindings below: Ctrl-Super-l,
              # Ctrl-Super-` and Ctrl-Super-Tab on macOS, and Ctrl-Alt-d, Ctrl-Alt-` and
              # Ctrl-Alt-Tab on Linux (see features/terminal/kitty.conf and kitty.nix).
              bind -N "Switch to previous session" L switch-client -l
              bind -N "Toggle workmux sidebar" S run-shell "workmux sidebar"
              bind -N "Open workmux dashboard" D display-popup -E -w 90% -h 90% -d "#{pane_current_path}" "workmux dashboard"
              bind -N "Open doen" t display-popup -E -w 90% -h 90% -d "#{pane_current_path}" "doen i"

              # Pane navigation in copy mode. These bindings are equal to the C-hjkl
              # bindings outside copy mode.
              bind -T copy-mode-vi C-h select-pane -L
              bind -T copy-mode-vi C-j select-pane -D
              bind -T copy-mode-vi C-k select-pane -U
              bind -T copy-mode-vi C-l select-pane -R
              bind -T copy-mode-vi C-\\ select-pane -l
            '';
          };
        }
      );
}
