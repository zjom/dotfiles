{ leaf, ... }:
{
  nodes.codex =
    leaf
      {
        name = "codex";
        home = _: { };
      }
      (
        { lib, pkgs, ... }:
        {
          wrappers.codex.package = pkgs.codex;
          packages = lib.optional pkgs.stdenv.hostPlatform.isLinux pkgs.bubblewrap;
        }
      );
}
