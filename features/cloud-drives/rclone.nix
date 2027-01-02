{
  flake.modules.homeManager.rclone =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      home = config.home.homeDirectory;
      footage = "${home}/Movies/Footage";
      rclone = lib.getExe pkgs.rclone;
    in
    {
      home.activation.footage = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
        run mkdir -p "${footage}/Archive" "${footage}/Working"
      '';

      launchd.agents.footage-archive.enable = true;
      launchd.agents.footage-archive.config = {
        ProgramArguments = [
          rclone
          "nfsmount"
          "gdrive:Footage/Archive"
          "${footage}/Archive"
          "--read-only"
          "--vfs-cache-mode"
          "off"
        ];
        KeepAlive = true;
        ThrottleInterval = 60;
        StandardErrorPath = "${home}/Library/Logs/footage-archive.log";
      };

      launchd.agents.footage-working.enable = true;
      launchd.agents.footage-working.config = {
        ProgramArguments = [
          rclone
          "copy"
          "${footage}/Working"
          "gdrive:Footage/Working"
          "--min-age"
          "1m"
          "--exclude"
          ".DS_Store"
        ];
        RunAtLoad = true;
        StartInterval = 300;
        StandardErrorPath = "${home}/Library/Logs/footage-working.log";
      };
    };
}
