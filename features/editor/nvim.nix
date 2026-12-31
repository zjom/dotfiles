{
  flake.modules.homeManager.nvim =
    {
      pkgs,
      lib,
      config,
      osConfig,
      ...
    }:
    {
      # vim.pack updates nvim-pack-lock.json in the checkout. Language servers come from dev shells.
      xdg.configFile."nvim".source =
        config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/${osConfig.settings.flakeDir}/features/editor/nvim";
      # Git and Cargo are already available. macOS supplies its own C compiler.
      home.packages = [
        pkgs.neovim
        pkgs.tree-sitter
      ]
      ++ lib.optional pkgs.stdenv.hostPlatform.isLinux pkgs.gcc;
    };
}
