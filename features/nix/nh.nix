{
  flake.modules.homeManager.nh =
    {
      pkgs,
      config,
      osConfig,
      ...
    }:
    let
      platform = if pkgs.stdenv.hostPlatform.isDarwin then "darwin" else "os";
    in
    {
      programs.nh = {
        enable = true;
        flake = "${config.home.homeDirectory}/${osConfig.settings.flakeDir}";
      };
      # WSL's hostname differs from its flake configuration name.
      programs.fish.shellAliases.rebuild = "nh ${platform} switch -H ${osConfig.my.hostName}";
    };
}
