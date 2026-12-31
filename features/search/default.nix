# Find files and text from fish, and open the results in Neovim.
{ config, ... }:
let
  # The file preview of fzf. `ff` and `nr` use this preview.
  fzfPreview = "--preview 'bat --color=always --style=numbers {} 2>/dev/null || file --brief {}' --bind 'focus:transform-header:file --brief {}'";
in
{
  flake.modules.homeManager.search =
    { pkgs, ... }:
    {
      imports = with config.flake.modules.homeManager; [
        fzf
        fd
        ripgrep
      ];

      home.packages = [
        pkgs.bat
        pkgs.file
      ];

      home.sessionVariables.PAGER = "bat";
      programs.fish = {
        shellAliases = {
          cat = "bat";
          ff = "open_in_nvim";
          nr = "open_in_nvim_rg";
        };

        shellInit = ''
          function open_in_nvim --description "Fuzzy-find a file and open it in nvim"
              set -l result (fd --type f --hidden --follow . \
                              | fzf --query "$argv[1]" ${fzfPreview})

              if test -n "$result"
                  nvim $result
              else
                  echo "No file selected."
              end
          end

          function open_in_nvim_rg --description "Pick a file whose contents match, and open it in nvim"
              set -l result (rg --files-with-matches --smart-case --hidden "$argv[1]" \
                              | fzf ${fzfPreview})

              if test -n "$result"
                  nvim $result
              else
                  echo "No file selected."
              end
          end
        '';
      };
    };
}
