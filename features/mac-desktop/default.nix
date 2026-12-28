# The macOS desktop: the Spaceman window manager, skhd with the bindings that
# start kitty and the sesh picker, and the GUI apps.
#
# Spaceman is not in nixpkgs, so Homebrew installs it. Spaceman starts at login
# from its own menu ("Launch at Login"). Spaceman and skhd each need the
# Accessibility permission.
{ config, ... }:
let
  inherit (config) nodes;
in
{
  nodes.mac-desktop = { lib, ... }: {
    imports = with nodes; [
      skhd
      kitty
      shell
    ];

    # The shell also sets an entry.
    entry = lib.mkForce "skhd";

    # skhd runs with SHELL=/bin/sh (see below), and kitty opens $SHELL in new
    # windows. Without SHELL, kitty opens the login shell. Thus, each binding
    # that starts kitty unsets it. The quick-access terminal has no -d flag and
    # opens in the directory of skhd, which is /. Thus, its binding runs cd.
    wrappers.skhd.settings = ''
      alt - return : env -u SHELL kitty -d $HOME --single-instance
      alt - q : env -u SHELL kitty -d $HOME --single-instance -- sh -c 'session=$(sesh-pick) && sesh connect "$session"'
      alt - space : cd && env -u SHELL kitten quick-access-terminal -o margin_top=12 -o margin_right=12 -o margin_left=12 -o background_opacity=1
    '';
  };

  flake.modules.darwin.mac-desktop =
    { pkgs, ... }:
    {
      imports = [ nodes.mac-desktop ];

      # macOS lets only an app with Mozilla's signature use
      # ~/Library/Application Support/Firefox. The `firefox` package starts
      # from an unsigned wrapper script, so it fails with "Profile Missing".
      # `firefox-bin-unwrapped` is Mozilla's signed build, unchanged.
      environment.systemPackages = with pkgs; [
        firefox-bin-unwrapped
        ice-bar
        iina
        linear
        shottr
        utm
      ];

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
          "figma"
          "obs"
          "transmission"
          "ungoogled-chromium" # Homebrew disabled the `chromium` cask
        ];
        masApps = {
          "Bitwarden" = 1352778147; # only the App Store version has the Safari extension
          "Dropover" = 1355679052;
        };
      };

      home-manager.sharedModules = [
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
