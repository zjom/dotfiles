# On the NixOS desktop, the spotify-player daemon plays the audio. Thus, music
# continues when the Spotify app closes (the Linux app has no tray). The app is
# only a remote there. On the MacBook and on WSL, spotify-player controls the
# Spotify app through Spotify Connect.
#
# spotify-player signs in when it starts for the first time.
let
  # The streaming device must not use the host name, because the Spotify app
  # already uses it.
  streamingDevice = "spotify-player";
in
{
  flake.modules.darwin.mac-desktop =
    { pkgs, ... }:
    {
      environment.systemPackages = [ pkgs.spotify ];
    };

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

  flake.modules.homeManager.desktop.programs.spotify-player.settings = {
    enable_streaming = "Always";
    device.name = streamingDevice;
    default_device = streamingDevice;
  };

  flake.modules.homeManager.spotify-player =
    {
      config,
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
          X-Restart-Triggers = [ "${config.xdg.configFile."spotify-player/app.toml".source}" ];
          Documentation = "https://github.com/aome510/spotify-player";
        };
        Install.WantedBy = [ "default.target" ];
        Service = {
          Type = "forking";
          ExecStart = "${lib.getExe' config.programs.spotify-player.package "spotify_player"} --daemon";
          Restart = "on-failure";
          RestartSec = 12;
        };
      };
    };
}
