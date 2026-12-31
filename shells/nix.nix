{ pkgs }:
pkgs.mkShell {
  name = "nix-dev";
  packages = [
    pkgs.nixd
    pkgs.nixfmt
  ];
}
