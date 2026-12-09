# direnv, with nix-direnv to cache the shells of `use flake`.
{ leaf, ... }:
{
  nodes.direnv = leaf "direnv" (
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
