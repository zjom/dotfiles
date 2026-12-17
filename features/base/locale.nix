{
  flake.modules.nixos.base = {
    i18n.defaultLocale = "en_AU.UTF-8";
  };

  # nix-darwin has no locale option.
  flake.modules.darwin.base = {
    environment.variables.LANG = "en_AU.UTF-8";
  };
}
