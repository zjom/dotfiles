{
  flake.modules.homeManager.walker =
    { osConfig, pkgs, ... }:
    let
      inherit (osConfig.settings) colors;
      configDir = pkgs.runCommandLocal "walker-config" { } ''
        mkdir -p $out/themes/dotfiles
        cp ${./walker/config.toml} $out/config.toml
        # The upstream theme with the colours of the scheme.
        substitute ${pkgs.walker.src}/resources/themes/default/style.css \
          $out/themes/dotfiles/style.css \
          --replace-fail '#1f1f28' '#${colors.bg}' \
          --replace-fail '#54546d' '#${colors.floatBorder}' \
          --replace-fail '#f2ecbc' '#${colors.fg}' \
          --replace-fail '#C34043' '#${colors.error}' \
          --replace-fail '#DCD7BA' '#${colors.fg}'
      '';
    in
    {
      home.packages = [ pkgs.walker ];
      xdg.configFile."walker".source = configDir;
      systemd.user.services.walker.Unit.X-Restart-Triggers = [ "${configDir}" ];
    };
}
