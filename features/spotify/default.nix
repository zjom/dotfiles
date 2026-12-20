# On the NixOS desktop, the spotify-player daemon plays the audio. Thus, music
# continues when the Spotify app closes (the Linux app has no tray). The app is
# only a remote there. On the MacBook and on WSL, spotify-player controls the
# Spotify app through Spotify Connect.
#
# spotify-player signs in when it starts for the first time.
{ config, ... }:

let
  inherit (config) nodes;

  # On Linux, the Spotify app uses the host name as its device name.
  # spotify-player connects to that device. If no device has that name,
  # spotify-player uses the first available device.
  player =
    { config, lib, ... }:
    {
      imports = [ nodes.spotify-player ];
      wrappers.spotify-player.settings.default_device = lib.mkDefault config.my.hostName;
    };

  # The streaming device must not use the host name, because the Spotify app
  # already uses it.
  streamingDevice = "spotify-player";
in
{
  flake.modules.nixos.base = player;
  flake.modules.darwin.base = player;

  flake.modules.darwin.mac-desktop =
    { pkgs, ... }:
    {
      environment.systemPackages = [ pkgs.spotify ];
    };

  flake.modules.nixos.desktop =
    { pkgs, ... }:
    {
      environment.systemPackages = [ pkgs.spotify ];

      wrappers.spotify-player.settings = {
        enable_streaming = "Always";
        device.name = streamingDevice;
        default_device = streamingDevice;
      };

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
