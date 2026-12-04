-- tmux session picker. Return connects, ctrl+d kills the session
-- (walker/config.toml binds the keys).
Name = "sesh"
NamePretty = "Sesh"
Icon = "utilities-terminal-symbolic"
-- Keeps the order of sesh: tmux sessions first.
FixedOrder = true
-- shortcut: a name with a single quote breaks the quoting; sesh names are
-- paths and tmux session names, which rarely contain one.
Actions = {
    -- The scope keeps a kitty started here alive when elephant restarts.
    connect = "systemd-run --user --scope --quiet kitty --single-instance -- sesh connect '%VALUE%'",
    kill = "tmux kill-session -t '%VALUE%'",
}

function GetEntries()
    local entries = {}
    local p = io.popen("sesh list --icons 2>/dev/null")
    if not p then
        return entries
    end
    for line in p:lines() do
        -- The icons contain colour codes.
        local text = line:gsub("\27%[[%d;]*m", "")
        -- The session name follows the icon.
        table.insert(entries, { Text = text, Value = text:match("^%S+%s+(.+)$") or text })
    end
    p:close()
    return entries
end
