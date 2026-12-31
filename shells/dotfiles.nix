{ pkgs }:
pkgs.mkShell {
  name = "dotfiles-dev";
  inputsFrom = [
    (import ./lua.nix { inherit pkgs; })
    (import ./nix.nix { inherit pkgs; })
  ];
  packages = [ pkgs.tombi ];
}
