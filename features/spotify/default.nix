# The official Spotify app plays the audio. spotify-player controls the app
# through Spotify Connect. On the NixOS desktop, Nix installs the app. On the
# MacBook, Homebrew installs it (hosts/macbook.nix).
#
# spotify-player signs in when it starts for the first time.
{ config, ... }:

let
  inherit (config) nodes;

  # On Linux, the Spotify app uses the host name as its device name.
  # spotify-player connects to that device. If no device has that name,
  # spotify-player uses the first available device.
  player =
    { config, ... }:
    {
      imports = [ nodes.spotify-player ];
      wrappers.spotify-player.settings.default_device = config.my.hostName;
    };
in
{
  flake.modules.nixos.base = player;
  flake.modules.darwin.base = player;

  flake.modules.nixos.desktop =
    { pkgs, ... }:
    {
      environment.systemPackages = [ pkgs.spotify ];

      # 57621/tcp syncs local files with other devices. 5353/udp (mDNS) finds
      # Spotify Connect and Google Cast devices on the LAN.
      networking.firewall = {
        allowedTCPPorts = [ 57621 ];
        allowedUDPPorts = [ 5353 ];
      };
    };

  flake.modules.homeManager.base =
    {
      osConfig,
      lib,
      pkgs,
      ...
    }:
    {
      # spotify-player without its TUI. Thus, `spotify_player playback ...` and
      # the walker spotify menu use the client that runs, and each command does
      # not start its own client. -d forks and detaches, so the service uses
      # Type=forking.
      systemd.user.services.spotify-player = lib.mkIf pkgs.stdenv.hostPlatform.isLinux {
        Unit = {
          Description = "spotify-player daemon";
          Documentation = "https://github.com/aome510/spotify-player";
        };
        Install.WantedBy = [ "default.target" ];
        Service = {
          Type = "forking";
          ExecStart = "${lib.getExe' osConfig.wrappers.spotify-player.wrapper "spotify_player"} --daemon";
          Restart = "on-failure";
          RestartSec = 12;
        };
      };
    };
}
