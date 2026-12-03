-- Searches Spotify for the query. Return plays the track, or starts the
-- album, artist or playlist. Each value is a full command, so one action runs
-- all four kinds.
Name = "spotify-search"
NamePretty = "Spotify search"
Icon = "system-search-symbolic"
Parent = "spotify"
Action = "%VALUE%"

local function artists(item)
    local names = {}
    for _, a in ipairs(item.artists or {}) do
        table.insert(names, a.name)
    end
    return table.concat(names, ", ")
end

-- elephant calls GetEntries for each change of the query.
function GetEntries(query)
    local entries = {}
    -- shortcut: no debounce beyond walker's own; each query of 3 or more
    -- characters is one Spotify API call.
    if not query or #query < 3 then
        return entries
    end
    local quoted = "'" .. query:gsub("'", "'\\''") .. "'"
    local p = io.popen("spotify_player search " .. quoted .. " 2>/dev/null")
    if not p then
        return entries
    end
    local ok, r = pcall(jsonDecode, p:read("*a"))
    p:close()
    if not ok or type(r) ~= "table" then
        return entries
    end

    -- IDs are base62, so the commands need no quoting.
    local function add(text, cmd)
        table.insert(entries, { Text = text, Value = cmd })
    end
    for _, t in ipairs(r.tracks or {}) do
        add("🎵  " .. t.name .. "  · " .. artists(t), "spotify_player playback start track --id " .. t.id)
    end
    for _, a in ipairs(r.albums or {}) do
        add("💿  " .. a.name .. "  · " .. artists(a), "spotify_player playback start context --id " .. a.id .. " album")
    end
    for _, a in ipairs(r.artists or {}) do
        add("🎤  " .. a.name, "spotify_player playback start context --id " .. a.id .. " artist")
    end
    for _, pl in ipairs(r.playlists or {}) do
        local owner = type(pl.owner) == "table" and pl.owner[1] or pl.owner or ""
        add("📜  " .. pl.name .. "  · " .. tostring(owner), "spotify_player playback start context --id " .. pl.id .. " playlist")
    end
    return entries
end
