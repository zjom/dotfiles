{ inputs, ... }:
{
  flake.modules.homeManager.rex =
    {
      config,
      lib,
      osConfig,
      pkgs,
      ...
    }:
    {
      imports = [ inputs.rex.homeManagerModules.default ];

      programs.rex = {
        enable = true;
        # The macOS app bundles the CLI and runs its own server.
        package = lib.mkIf pkgs.stdenv.hostPlatform.isDarwin null;
        config = lib.mkIf pkgs.stdenv.hostPlatform.isDarwin ./rex.lua;
        # Home Manager does not own ~/.ssh/config.
        sshGuard = false;
      };
      services.rex.enable = pkgs.stdenv.hostPlatform.isLinux;

      # Fish has ~/.local/bin on PATH, but not Homebrew's bin directory.
      home.file.".local/bin/rex" = lib.mkIf pkgs.stdenv.hostPlatform.isDarwin {
        source = config.lib.file.mkOutOfStoreSymlink "${osConfig.homebrew.prefix}/bin/rex";
      };
    };

  flake.modules.darwin.mac-desktop =
    { config, ... }:
    {
      system.defaults.CustomUserPreferences."com.superlogical.rex" = {
        "Workspace.darkThemeID" = "merino-dark";
        "Workspace.lightThemeID" = "merino-light";
        "Workspace.interfaceStyle" = "blendTheme";
        "Workspace.animationStyle" = "snappy";

        "Workspace.paneDensity" = "compact";
        "Workspace.paneHeaderVisibility" = "onHover";
        "Workspace.showsPaneHeaders" = false;
        "Workspace.showsActivePaneBorder" = true;
        "Workspace.inactivePaneContentOpacity" = 0.8031594669117647;
        "Workspace.inactivePaneSurfaceOpacity" = 0.7981158088235293;
        "Workspace.terminalPaddingX" = 12;
        "Workspace.terminalPaddingY" = 12;

        "Workspace.activityGrouping" = "priority";
        "Workspace.sidebarPosition" = "left";
        "Workspace.sidebarCollapsed" = true;
        "Workspace.sidebarShowsActivity" = false;
        "Workspace.toolbarBehavior" = "hidden";
        "Workspace.tabStyle" = "vertical";
        "Workspace.tabBarEdge" = "bottom";
        "Workspace.tabIconTintMode" = "off";
        "Workspace.shellIconTheme" = "themed";
        "Workspace.lastTabCloseBehavior" = "closeSession";

        "Workspace.quickTerminalStyle" = "custom";
        "Workspace.quickTerminalPaneDensity" = "compact";
        "Workspace.quickTerminalToolbarBehavior" = "hidden";
        "Workspace.quickTerminalTransparencyPercent" = 100;

        "Workspace.terminalFontName" = "JetBrains Mono NL";
        "Workspace.terminalFontSmoothing" = true;
        "Workspace.terminalBoldBrightColors" = "always";
        "Workspace.terminalUsesDisplayP3" = true;
        "Workspace.terminalCopyOnSelect" = true;
        "Workspace.terminalCursorRounded" = true;
        "Workspace.terminalSmoothCursorMovement" = false;
        "Workspace.terminalSmoothScrolling" = false;

        "rex.agents.names-sessions" = true;
        "rex.client.label" = config.my.hostName;
        "rex.client.remoteControl" = true;
        "rex.server.run-mode" = "bundled";
        "rex.server.automatic-restart-enabled" = true;
        "rex.server.block-plugin-reload-enabled" = false;
        "rex.server.web-client-origin-patterns" = [ ];
        "rex.server.tailnet-enabled" = true;
        "rex.server.tailnet-allow-tailnet-members" = false;
        "rex.server.tailnet-hostname" = "${config.my.hostName}-rex";
        "rex.server.tailnet-outbound" = true;

        SUAutomaticallyUpdate = true;
        SUEnableAutomaticChecks = true;
      };
    };

  flake.modules.nixos.base =
    { config, ... }:
    {
      # Keep Rex sessions alive after the last SSH connection closes.
      users.users.${config.my.username}.linger = true;
    };
}
