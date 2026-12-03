-- The Spotify Connect devices. Return moves the playback to the device.
Name = "spotify-devices"
NamePretty = "Spotify devices"
Icon = "audio-speakers-symbolic"
Parent = "spotify"
Action = "spotify_player connect --id %VALUE%"

function GetEntries()
    local entries = {}
    local p = io.popen("spotify_player get key devices 2>/dev/null")
    if not p then
        return entries
    end
    local ok, devices = pcall(jsonDecode, p:read("*a"))
    p:close()
    if not ok or type(devices) ~= "table" then
        return entries
    end
    for _, d in ipairs(devices) do
        table.insert(entries, {
            Text = d.name .. "  · " .. d.type .. (d.is_active and "  (active)" or ""),
            Value = d.id,
        })
    end
    return entries
end
