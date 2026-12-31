{
  flake.modules.homeManager.codex = { pkgs, lib, ... }: {
    home.packages = [ pkgs.codex ] ++ lib.optional pkgs.stdenv.hostPlatform.isLinux pkgs.bubblewrap;
  };
}
