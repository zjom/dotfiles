# Hosts and dev shells share the same overlays and package policy.
{ inputs, ... }:

let
  overlays = [
    (import ./overlays/_sesh.nix)
  ];
  config.allowUnfree = true;

  nixpkgs = {
    nixpkgs = { inherit overlays config; };
  };
in
{
  flake.modules.nixos.base = nixpkgs;
  flake.modules.darwin.base = nixpkgs;

  perSystem =
    { system, ... }:
    {
      _module.args.pkgs = import inputs.nixpkgs { inherit system overlays config; };
    };
}
