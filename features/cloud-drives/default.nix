# Google Drive as a folder in /run/user/<uid>, mounted with rclone. Each host
# gets the rclone CLI. Only a host with the desktop mounts the drive.
#
# The mounts are not in ~, so that programs that walk ~ do not go into the cloud
# providers. /run/user/<uid> is where the user's FUSE mounts usually go: the
# user owns it, and systemd removes it at logout. A symlink in ~ points to each
# mount. Programs such as fd and rg do not follow symlinks unless told to.
#
# rclone keeps the tokens in ~/.config/rclone/rclone.conf, outside this
# repository. On each machine, create the remote one time with `rclone config`:
#
#   gdrive   type `drive`, OAuth in the browser
#
# Until a remote exists, its mount service fails and tries again every minute.
# After you create the remote, run `systemctl --user restart rclone-<remote>`.
let
  # Each remote mounts on /run/user/<uid>/<remote>.
  homeLinkOfRemote = {
    gdrive = "GoogleDrive";
  };
in
{
  flake.modules.homeManager.base =
    { pkgs, ... }:
    {
      home.packages = [ pkgs.rclone ];
    };

  flake.modules.homeManager.desktop =
    { lib, pkgs, ... }:
    let
      rclone = lib.getExe pkgs.rclone;

      mount =
        remote: link:
        let
          # systemd replaces %t with /run/user/<uid>, and %h with ~.
          path = "%t/${remote}";
        in
        lib.nameValuePair "rclone-${remote}" {
          Unit = {
            Description = "rclone mount of ${remote}: on ${path}";
            Documentation = "https://rclone.org/commands/rclone_mount/";
          };
          Install.WantedBy = [ "default.target" ];
          Service = {
            Type = "notify";
            # rclone runs fusermount3, and NixOS has the setuid fusermount3 only
            # in /run/wrappers/bin.
            Environment = [ "PATH=/run/wrappers/bin" ];
            ExecStartPre = [
              "${lib.getExe' pkgs.coreutils "mkdir"} -p ${path}"
              # The uid is not known when Nix builds the config, so the service
              # makes the symlink. -T makes ln fail, not write into ~/${link},
              # if ~/${link} is a folder.
              "${lib.getExe' pkgs.coreutils "ln"} -sfnT ${path} %h/${link}"
            ];
            ExecStart = lib.escapeShellArgs [
              rclone
              "mount"
              "${remote}:"
              path
              # Full caching, so programs can open files for writing and seek in
              # them. The cache is in ~/.cache/rclone.
              "--vfs-cache-mode"
              "full"
              "--vfs-cache-max-size"
              "10G"
              # A stat that misses the cache needs the network, and while the
              # network is down it blocks the caller, which then blocks suspend.
              # Drive polls for changes every minute, so it can keep listings
              # long.
              "--dir-cache-time"
              "1000h"
            ];
            ExecStop = "/run/wrappers/bin/fusermount3 -uz ${path}";
            Restart = "on-failure";
            RestartSec = 60;
          };
        };
    in
    {
      systemd.user.services = lib.mapAttrs' mount homeLinkOfRemote;
    };
}
