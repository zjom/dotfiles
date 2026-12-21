# default.nix sets `default_device`, and on the NixOS desktop it turns on
# streaming.
{ leaf, ... }:
let
  # nix-wrapper-modules has no module for spotify-player.
  module =
    {
      config,
      lib,
      pkgs,
      wlib,
      ...
    }:
    let
      toml = pkgs.formats.toml { };
    in
    {
      imports = [ wlib.modules.default ];

      options.settings = lib.mkOption {
        inherit (toml) type;
        default = { };
        description = "spotify-player's app.toml.";
      };

      config = {
        package = lib.mkDefault pkgs.spotify-player;
        flags."--config-folder" = "${pkgs.linkFarm "spotify-player-config" {
          "app.toml" = toml.generate "app.toml" config.settings;
        }}";
      };
    };
in
{
  nodes.spotify-player =
    leaf
      {
        name = "spotify-player";
        entry = "spotify_player";
        inherit module;
        home = w: { xdg.configFile."spotify-player".source = w.flags."--config-folder".data; };
      }
      (
        { lib, ... }:
        {
          wrappers.spotify-player = {
            settings = {
              client_id = "6698cb5b027840b9a170b92747ed8903";
              # By default, the Spotify app plays the audio. spotify-player
              # connects to the app by name.
              enable_streaming = lib.mkDefault "Never";
              playback_window_position = "Top";
              # By default, spotify-player reads playlists through the shared ncspot
              # client. The quota of that client is almost always used up. Thus,
              # send the requests through our own client first. If the response is a
              # 4xx error, spotify-player still uses ncspot. An example is a
              # playlist that Spotify owns.
              ncspot_only_get_endpoints = [ ];
              enable_notify = false;
            };
          };
        }
      );
}
