{ leaf, envOf, ... }:
{
  # eza has no configuration file for its flags, so on darwin a fish alias
  # passes them.
  nodes.eza =
    leaf
      {
        name = "eza";
        home = w: {
          programs.fish.shellAliases.eza = "eza --icons=${w.flags."--icons".data}";
          home.sessionVariables = envOf w;
        };
      }
      (
        { pkgs, lib, ... }:
        {
          wrappers.eza = {
            package = pkgs.eza;
            flags."--icons" = "always";
            env.EZA_CONFIG_DIR = lib.mkForce "${pkgs.emptyDirectory}";
          };
        }
      );
}
