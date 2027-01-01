# The macOS desktop: the Spaceman window manager, skhd with the bindings that
# open Rex and its session picker, and the GUI apps.
#
# Spaceman is not in nixpkgs, so Homebrew installs it. Spaceman starts at login
# from its own menu ("Launch at Login"). Spaceman and skhd each need the
# Accessibility permission.
{ config, ... }:
let
  inherit (config.flake.modules) homeManager;
in
{
  flake.modules.homeManager.mac-desktop = {
    imports = [ homeManager.skhd ];

    # `perform` acts on the last used window, so alt - return activates Rex only
    # after the new window exists. Otherwise, macOS goes to the old window.
    services.skhd.config = ''
      alt - return : osascript -e 'tell application "Rex"' -e 'perform "client.window.new"' -e 'activate' -e 'end tell'
      alt - q : osascript -e 'tell application "Rex"' -e 'activate' -e 'perform "session.switch"' -e 'end tell'
    '';
  };

  flake.modules.darwin.mac-desktop =
    { pkgs, ... }:
    {
      # macOS lets only an app with Mozilla's signature use
      # ~/Library/Application Support/Firefox. The `firefox` package starts
      # from an unsigned wrapper script, so it fails with "Profile Missing".
      # `firefox-bin-unwrapped` is Mozilla's signed build, unchanged.
      environment.systemPackages = with pkgs; [
        firefox-bin-unwrapped
        google-chrome
        ice-bar
        iina
        linear
        shottr
        utm
      ];

      system.defaults.CustomUserPreferences."com.superlogical.rex" = {
        "Workspace.terminalPaddingX" = 12;
        "Workspace.terminalPaddingY" = 12;
      };

      # Nix updates Firefox. Firefox cannot write to the store to update itself.
      system.defaults.CustomUserPreferences."org.mozilla.firefox" = {
        EnterprisePoliciesEnabled = true;
        DisableAppUpdate = true;
      };

      # nixpkgs does not have these apps for macOS, or does not build their GUI.
      homebrew = {
        brews = [ "mas" ]; # brew bundle uses mas to install masApps
        casks = [
          "alfred"
          "anomaly-spaceman" # `spaceman` is a different app
          "codex" # Keep the upstream macOS signature for Computer Use.
          "figma"
          "obs"
          "rex-app"
          "transmission"
        ];
        masApps = {
          "Bitwarden" = 1352778147; # only the App Store version has the Safari extension
          "Dropover" = 1355679052;
        };
      };

      home-manager.sharedModules = [
        homeManager.mac-desktop
        (
          { config, ... }:
          {
            # launchd gives skhd a minimal PATH without the Nix profiles. skhd
            # runs each command with $SHELL, so the commands use sh, not fish.
            launchd.agents.skhd.config.EnvironmentVariables = {
              SHELL = "/bin/sh";
              PATH = "/etc/profiles/per-user/${config.home.username}/bin:/run/current-system/sw/bin:/opt/homebrew/bin:/usr/bin:/bin:/usr/sbin:/sbin";
            };

            home.file."Library/Application Support/Spaceman/config.toml".source = ./spaceman.toml;
          }
        )
      ];
    };
}
