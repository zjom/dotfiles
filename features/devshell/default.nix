{ config, ... }:
{
  flake.modules.homeManager.devshell = {
    imports = with config.flake.modules.homeManager; [ direnv ];

    programs.fish = {
      shellInit = ''
        if status is-interactive
            if command -q devenv
                devenv hook fish | source
            end
        end

        # Without a command, nix develop starts the bash of the dev shell, which
        # has no fish aliases and no fish history. Thus, start fish instead.
        function nix --wraps nix --description "nix, with fish as the shell of nix develop"
            # With one of these flags, nix develop runs a command of its own.
            set -l own_command -c --command --phase --unpack --configure --build --check --install --installcheck -h --help
            set -l wrap (test "$argv[1]" = develop; and echo 1)
            for arg in $argv
                contains -- $arg $own_command; and set wrap
            end

            if test -n "$wrap"
                # nix develop sets $SHELL to the bash of the dev shell. Each
                # program that starts from here (most importantly tmux) gets
                # that value. Thus, pass the real login shell to the dev shell.
                # A fish from PATH can be the fish of an old generation.
                set -l login_shell $SHELL
                string match -q '*/fish' -- $login_shell; or set login_shell (command -s fish)
                command nix $argv --command env SHELL=$login_shell $login_shell
            else
                command nix $argv
            end
        end
      '';
    };

    programs.devenv = {
      enable = true;
      enableFishIntegration = false;
      settings = {
        shell.prompt_prefix = false;
        tui.statusline.enabled = false;
      };
    };
  };

  perSystem = { pkgs, ... }: {
    devShells.default = pkgs.mkShell {
      name = "dotfiles-dev";
      packages = with pkgs; [
        nixd
        nixfmt
        lua5_4
        lua54Packages.luarocks
        lua-language-server
        stylua
        tombi
      ];
    };
  };
}
