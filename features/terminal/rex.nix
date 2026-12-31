{ inputs, ... }:
{
  flake.modules.homeManager.rex =
    {
      config,
      lib,
      osConfig,
      pkgs,
      ...
    }:
    {
      imports = [ inputs.rex.homeManagerModules.default ];

      programs.rex = {
        enable = true;
        # The macOS app bundles the CLI and runs its own server.
        package = lib.mkIf pkgs.stdenv.hostPlatform.isDarwin null;
        config = lib.mkIf pkgs.stdenv.hostPlatform.isDarwin ./rex.lua;
        # Home Manager does not own ~/.ssh/config.
        sshGuard = false;
      };
      services.rex.enable = pkgs.stdenv.hostPlatform.isLinux;

      # Fish has ~/.local/bin on PATH, but not Homebrew's bin directory.
      home.file.".local/bin/rex" = lib.mkIf pkgs.stdenv.hostPlatform.isDarwin {
        source = config.lib.file.mkOutOfStoreSymlink "${osConfig.homebrew.prefix}/bin/rex";
      };
    };

  flake.modules.nixos.base =
    { config, ... }:
    {
      # Keep Rex sessions alive after the last SSH connection closes.
      users.users.${config.my.username}.linger = true;
    };
}
