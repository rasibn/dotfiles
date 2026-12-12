-- Rex keybindings modelled on my tmux (.tmux.conf + tmux-pain-control) and
-- herdr (shared/herdr/config.toml) muscle memory.
--
-- tmux session  == herdr workspace == Rex session
-- tmux window   == herdr tab       == Rex tab
--
-- Reload after editing:  rex config reload
-- Inspect what loaded:   rex keymap

local P = "ctrl+a>"

local function prefix(key, action, args)
  rex.bind(P .. key, action, args)
end

prefix("ctrl+a", "pane.send_key", { key = "ctrl+a" })

prefix("c", "client.tab.new")
prefix("n", "client.tab.next")
prefix("p", "client.tab.previous")
prefix("shift+7", "client.tab.close") -- &
prefix("shift+t", "client.tab.rename")
prefix(",", "client.tab.rename")

for i = 1, 9 do
  prefix(tostring(i), "client.tab.goto", { index = i })
end
prefix("0", "client.tab.goto", { index = -1 }) -- last tab

prefix("shift+,", "client.tab.move.backward")  -- <
prefix("shift+.", "client.tab.move.forward")   -- >

prefix("shift+4", "session.rename")            -- $
prefix("s", "session.switch")
prefix("w", "pane.go_to")
prefix("shift+9", "session.previous")                     -- (
prefix("shift+0", "session.next")                         -- )

prefix("shift+\\", "pane.split", { direction = "right" }) -- |
prefix("\\", "pane.split", { direction = "right" })
prefix("-", "pane.split", { direction = "down" })
prefix("shift+-", "pane.split", { direction = "down" })  -- _
prefix("shift+5", "pane.split", { direction = "right" }) -- %
prefix("shift+'", "pane.split", { direction = "down" })  -- "

local dirs = { h = "left", j = "down", k = "up", l = "right" }
for key, dir in pairs(dirs) do
  prefix(key, "pane.focus", { direction = dir })
  prefix("ctrl+" .. key, "pane.focus", { direction = dir })
  prefix(dir, "pane.focus", { direction = dir })
end
prefix("o", "pane.focus_next")
prefix(";", "pane.focus_previous")

-- tmux repeats H/J/K/L with -r; Rex has no repeat, so prefix+r enters a
-- resize mode where h/j/k/l keep resizing.
for key, dir in pairs(dirs) do
  prefix("shift+" .. key, "pane.resize", { direction = dir })
end

rex.mode("resize", { exclusive = true })
prefix("r", "client.mode.enter", { name = "resize" })
for key, dir in pairs(dirs) do
  rex.bind("resize/" .. key, "pane.resize", { direction = dir })
  rex.bind("resize/" .. dir, "pane.resize", { direction = dir })
  rex.bind("resize/shift+" .. key, "pane.resize", { direction = dir, amount = 15 })
end
rex.bind("resize/=", "pane.balance")
rex.bind("resize/enter", "client.mode.exit")
rex.bind("resize/q", "client.mode.exit")

prefix("z", "pane.zoom")
prefix("x", "pane.close")
prefix("=", "pane.balance")
prefix("shift+1", "pane.move_to_new_tab") -- !
prefix("t", "pane.new_floating")

prefix("v", "pane.copy_mode.enter")
prefix("[", "client.tab.previous")
prefix("]", "client.tab.next")

prefix("shift+;", "client.palette.toggle") -- :
prefix("shift+/", "client.key_hints.show") -- ?
prefix("shift+r", "client.config.reload")
-- herdr opens settings on prefix+o, but o is tmux's "next pane" here.
prefix("shift+o", "client.settings")
