{
  flake.modules.homeManager.spotify-player = { osConfig, lib, ... }: {
    programs.spotify-player = {
      enable = true;
      settings = {
        default_device = lib.mkDefault osConfig.my.hostName;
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
  };
}
