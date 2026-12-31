{
  flake.modules.homeManager.elephant =
    {
      osConfig,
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
        ]) osConfig.settings.searchIgnores;
      };
      configDir = pkgs.runCommandLocal "elephant-config" { } ''
        cp -r ${./elephant} $out
        chmod u+w $out
        cp ${files} $out/files.toml
      '';
    in
    {
      xdg.configFile."elephant".source = configDir;
      home.packages = [ pkgs.elephant ];
      systemd.user.services.elephant = {
        Unit.X-Restart-Triggers = [ "${configDir}" ];
        # OCR and the Spotify menu need these tools in the service environment.
        Service.Environment =
          let
            tools = lib.makeBinPath [
              pkgs.jq
              (pkgs.tesseract.override { enableLanguages = [ "eng" ]; })
            ];
          in
          [
            "PATH=${tools}:/etc/profiles/per-user/${osConfig.my.username}/bin:/run/current-system/sw/bin:/run/wrappers/bin"
          ];
      };
    };
}
