{
  flake.modules.homeManager.codex =
    {
      config,
      osConfig,
      pkgs,
      lib,
      ...
    }:
    {
      home.packages = lib.optionals pkgs.stdenv.hostPlatform.isLinux [
        pkgs.codex
        pkgs.bubblewrap
      ];

      home.file.".local/bin/codex" = lib.mkIf pkgs.stdenv.hostPlatform.isDarwin {
        source = config.lib.file.mkOutOfStoreSymlink "${osConfig.homebrew.prefix}/bin/codex";
      };
    };
}
