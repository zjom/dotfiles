# walker is the launcher window. elephant is its backend: elephant lists the
# entries (apps, clipboard, the menus in ./elephant/menus) and runs the
# selected entry.
{ leaf, ... }:
{
  nodes.elephant = leaf "elephant" (
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      toml = pkgs.formats.toml { };
      # fd skips the excluded directories, so elephant neither indexes nor
      # watches them. The first flags are elephant's default fd_flags.
      # shortcut: elephant adds a directory created later (a new node_modules)
      # to the watches, because it does not filter watch events.
      files = toml.generate "files.toml" {
        watch = true;
        fd_flags = [
          "--ignore-vcs"
          "--type"
          "file"
          "--type"
          "directory"
        ]
        ++ lib.concatMap (dir: [
          "--exclude"
          dir
        ]) config.settings.searchIgnores;
      };
      configDir = pkgs.runCommandLocal "elephant-config" { } ''
        cp -r ${./elephant} $out
        chmod u+w $out
        cp ${files} $out/files.toml
      '';
    in
    {
      wrappers.elephant = {
        package = pkgs.elephant;
        # elephant reads the provider configs and the menus only from this
        # directory.
        flags."--config" = "${configDir}";
        runtimePkgs = [
          # The spotify menu reads JSON with jq.
          pkgs.jq
          # The OCR of the clipboard history (./elephant/clipboard.toml).
          (pkgs.tesseract.override { enableLanguages = [ "eng" ]; })
        ];
      };
    }
  );

  nodes.walker = leaf "walker" (
    { config, pkgs, ... }:
    let
      inherit (config.settings) colors;
      # walker has no flag for its config file. walker looks for
      # walker/config.toml and walker/themes in XDG_CONFIG_DIRS after
      # ~/.config.
      configDir = pkgs.runCommandLocal "walker-config" { } ''
        mkdir -p $out/walker/themes/dotfiles
        cp ${./walker/config.toml} $out/walker/config.toml
        # The upstream theme with the colours of the scheme.
        substitute ${pkgs.walker.src}/resources/themes/default/style.css \
          $out/walker/themes/dotfiles/style.css \
          --replace-fail '#1f1f28' '#${colors.bg}' \
          --replace-fail '#54546d' '#${colors.floatBorder}' \
          --replace-fail '#f2ecbc' '#${colors.fg}' \
          --replace-fail '#C34043' '#${colors.error}' \
          --replace-fail '#DCD7BA' '#${colors.fg}'
      '';
    in
    {
      wrappers.walker = {
        package = pkgs.walker;
        prefixVar = [
          [
            "XDG_CONFIG_DIRS"
            ":"
            "${configDir}"
          ]
        ];
      };
    }
  );
}
