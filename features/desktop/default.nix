# The niri desktop. A host that imports nixos.desktop gets niri from a greetd
# login, nodes.desktop and homeManager.desktop.
{ config, ... }:
let
  inherit (config.flake.modules) homeManager;
  inherit (config) nodes;
in
{
  nodes.desktop =
    { lib, pkgs, ... }:
    {
      imports = with nodes; [
        niri
        waybar
        mako
        swaylock
        kitty
        imv
        launcher
      ];

      # The launcher also sets an entry.
      entry = lib.mkForce "niri";

      # niri merges the binds of an included file with its own binds.
      wrappers.niri."config.kdl".content = lib.mkAfter ''
        include "${pkgs.writeText "desktop-binds.kdl" ''
          binds {
              Mod+Q hotkey-overlay-title="Sesh picker" { spawn "walker" "-m" "menus:sesh"; }
              Mod+Return hotkey-overlay-title="Terminal" { spawn "kitty" "--single-instance"; }
              Mod+E hotkey-overlay-title="File manager" { spawn-sh "xdg-open \"$HOME\""; }
              Mod+Space hotkey-overlay-title="Launcher" { spawn "walker"; }
              Mod+F1 hotkey-overlay-title="Scripts" { spawn "walker" "-m" "menus:scripts"; }
              Mod+F2 hotkey-overlay-title="Spotify" { spawn "walker" "-m" "menus:spotify"; }
              Mod+F3 hotkey-overlay-title="Clipboard history" { spawn "walker" "-m" "clipboard"; }
              Mod+F4 hotkey-overlay-title="Session ctl" { spawn "walker" "-m" "menus:session"; }
          }
        ''}"
      '';

      wrappers.waybar.settings = {
        network.on-click = "kitty nmtui";
        bluetooth.on-click = "kitty bluetui";
        mpris.on-click-right = "walker -m menus:spotify";
      };
    };

  flake.modules.nixos.desktop =
    { config, pkgs, ... }:
    {
      imports = [ nodes.desktop ];

      home-manager.sharedModules = [ homeManager.desktop ];

      programs.niri = {
        enable = true;
        package = config.wrappers.niri.wrapper;
      };

      services.greetd = {
        enable = true;
        settings.default_session = {
          command = "${pkgs.tuigreet}/bin/tuigreet --time --remember --asterisks --cmd niri-session";
          user = "greeter";
        };
      };

      # Unlock the GNOME keyring with the login password. programs.niri enables
      # the GNOME keyring for its portals. programs.niri also creates the PAM
      # service for swaylock.
      security.pam.services.greetd.enableGnomeKeyring = true;

      environment.sessionVariables.NIXOS_OZONE_WL = "1";
    };
}
