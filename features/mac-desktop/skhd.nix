# skhd starts programs from global keys: Spaceman bindings can only run window
# commands. The mac-desktop composite adds the bindings that start kitty and
# the sesh picker.
{ leaf, ... }:
let
  module =
    {
      config,
      lib,
      pkgs,
      wlib,
      ...
    }:
    {
      imports = [ wlib.modules.default ];

      options.settings = lib.mkOption {
        type = lib.types.lines;
        default = "";
        description = "skhdrc.";
      };

      config = {
        package = lib.mkDefault pkgs.skhd;
        flags."-c" = "${pkgs.writeText "skhdrc" config.settings}";
      };
    };
in
{
  nodes.skhd =
    leaf
      {
        name = "skhd";
        inherit module;
        # The skhd server starts at login.
        home = w: {
          services.skhd = {
            enable = true;
            inherit (w) package;
            config = w.settings;
          };
        };
      }
      {
        wrappers.skhd.settings = builtins.readFile ./skhdrc;
      };
}
