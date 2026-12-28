# The wrapper copies ./nvim into the store. vim.pack installs the plugins at
# run time, and nvim-pack-lock.json pins them (see default.nix). The language
# servers come from the dev shell, which comes first on PATH.
{ leaf, ... }:
{
  nodes.nvim =
    leaf
      {
        name = "neovim";
        entry = "nvim";
        # On darwin, the unwrapped Neovim reads ~/.config/nvim, which Home
        # Manager links to the checkout (default.nix). git and cargo are on
        # PATH already, and the C compiler of macOS builds the grammars.
        home =
          _:
          { pkgs, ... }:
          {
            home.packages = [ pkgs.tree-sitter ];
          };
      }
      (
        { pkgs, ... }:
        {
          wrappers.neovim = {
            settings.config_directory = ./nvim;

            # options.lua disables the Ruby provider. The Ruby host reads its gems
            # from a store path that `nix flake check --no-build` cannot create.
            hosts.ruby.nvim-host.enable = false;

            # The tools that the plugin manager and the plugins call:
            # git for vim.pack, a C compiler and the tree-sitter CLI for the
            # grammars, and cargo for the fuzzy matcher of blink.cmp. options.lua
            # disables the language providers.
            runtimePkgs = with pkgs; [
              cargo
              gcc
              git
              tree-sitter
            ];
          };
        }
      );
}
