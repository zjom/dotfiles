# General-purpose host tools. Language servers belong in dev shells.
{ inputs, ... }:

let
  packages =
    { pkgs, ... }:
    {
      environment.systemPackages = with pkgs; [
        bottom
        cargo
        claude-code
        dnsutils
        jq
        lsof
        nixfmt
        nodejs_26
        oxfmt
        python3
        shfmt
        unzip
        wget

        inputs.eep.packages.${pkgs.stdenv.hostPlatform.system}.default
      ];
    };
in
{
  flake.modules.nixos.base = packages;
  flake.modules.darwin.base = packages;
}
