{ pkgs }:

pkgs.mkShell {
  name = "infra-dev";

  packages = with pkgs; [
    opentofu
    tofu-ls
    awscli2
  ];

  shellHook = ''
    echo "opentofu | aws"
  '';
}
