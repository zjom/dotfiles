# direnv, with nix-direnv to cache the shells of `use flake`.
{ leaf, ... }:
{
  nodes.direnv =
    leaf
      {
        name = "direnv";
        home = w: {
          xdg.configFile."direnv/direnvrc".source = w.constructFiles.direnvRc.outPath;
          xdg.configFile."direnv/direnv.toml".source = w.constructFiles.direnvToml.outPath;
          xdg.configFile."direnv/lib/nix-direnv.sh".source = w.constructFiles."nix-direnv.sh".outPath;
        };
      }
      (
        { ... }:
        {
          wrappers.direnv = {
            nix-direnv.enable = true;
            # Silent: direnv writes no log lines when you change the directory.
            silent = true;
          };
        }
      );
}
