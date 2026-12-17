-- Rex config, migrated from tmux, zellij, Herdr, Ghostty and Alacritty.
-- cmd+k keeps Rex's session picker (by choice).

------------------------------------------------------------------------
-- tmux: ~/.config/tmux/tmux.conf (prefix ctrl+a)
------------------------------------------------------------------------
rex.bind("ctrl+a>ctrl+a", "pane.send_key", { key = "ctrl+a" })
rex.bind("ctrl+a>h", "pane.focus", { direction = "left" })
rex.bind("ctrl+a>j", "pane.focus", { direction = "down" })
rex.bind("ctrl+a>k", "pane.focus", { direction = "up" })
rex.bind("ctrl+a>l", "pane.focus", { direction = "right" })
rex.bind("ctrl+a>-", "pane.split", { direction = "down" })
rex.bind("ctrl+a>shift+-", "pane.split", { direction = "right" })

------------------------------------------------------------------------
-- zellij: ~/.config/zellij/config.kdl (clear-defaults=true)
-- zellij's normal mode is Rex with no mode active.
------------------------------------------------------------------------
rex.action{
  name  = "then_normal",
  title = "Run an action and return to normal mode",
  args  = { action = "string", args = "object?" },
  run   = function(ctx, args)
    rex.client.queue(args.action, args.args or {})
    rex.client.queue("client.mode.exit_all")
  end,
}

local MODES = { "locked", "pane", "tab", "resize", "move", "scroll", "tmux" }
for _, m in ipairs(MODES) do
  rex.mode(m, { exclusive = true })
end

-- Normal mode ("") plus every mode but locked, minus the ones named.
local function except(...)
  local skip = {}
  for _, m in ipairs({ ... }) do skip[m] = true end
  local out = {}
  for _, m in ipairs({ "", "pane", "tab", "resize", "move", "scroll", "tmux" }) do
    if not skip[m] then out[#out + 1] = m end
  end
  return out
end

local function bind_in(modes, key, action, args)
  for _, m in ipairs(modes) do
    local k = (m == "") and key or (m .. "/" .. key)
    if args then rex.bind(k, action, args) else rex.bind(k, action) end
  end
end

-- shared_except "locked"
bind_in(except(), "ctrl+g", "client.mode.enter", { name = "locked" })
bind_in(except(), "alt+i", "client.tab.move", { direction = "backward" })
bind_in(except(), "alt+n", "pane.split", { direction = "auto" })
bind_in(except(), "alt+o", "client.tab.move", { direction = "forward" })
-- shared_except "locked" "move"
bind_in(except("move"), "ctrl+h", "client.mode.enter", { name = "move" })
-- shared_except "locked" "scroll"
for _, d in ipairs({ { "left", "left" }, { "down", "down" }, { "up", "up" }, { "right", "right" },
                     { "h", "left" }, { "j", "down" }, { "k", "up" }, { "l", "right" } }) do
  bind_in(except("scroll"), "alt+" .. d[1], "pane.focus", { direction = d[2] })
end
-- shared_except "locked" "scroll" "search" "tmux"
bind_in(except("scroll", "tmux"), "ctrl+b", "client.mode.enter", { name = "tmux" })
-- shared_except "locked" "scroll" "search"
bind_in(except("scroll"), "ctrl+s", "client.mode.enter", { name = "scroll" })
-- shared_except "locked" "tab" / "pane" / "resize"
bind_in(except("tab"), "ctrl+t", "client.mode.enter", { name = "tab" })
bind_in(except("pane"), "ctrl+p", "client.mode.enter", { name = "pane" })
bind_in(except("resize"), "ctrl+n", "client.mode.enter", { name = "resize" })
-- shared_except "normal" "locked" ...: enter and esc return to normal
local IN_MODES = { "pane", "tab", "resize", "move", "scroll", "tmux" }
bind_in(IN_MODES, "enter", "client.mode.exit_all")
bind_in(IN_MODES, "esc", "client.mode.exit_all")
-- shared_among "pane" "tmux"
bind_in({ "pane", "tmux" }, "x", "then_normal", { action = "pane.close" })

-- locked
rex.bind("locked/ctrl+g", "client.mode.exit_all")

-- pane
for _, d in ipairs({ { "left", "left" }, { "down", "down" }, { "up", "up" }, { "right", "right" },
                     { "h", "left" }, { "j", "down" }, { "k", "up" }, { "l", "right" } }) do
  rex.bind("pane/" .. d[1], "pane.focus", { direction = d[2] })
end
rex.bind("pane/c", "then_normal", { action = "pane.rename" })
rex.bind("pane/d", "then_normal", { action = "pane.split", args = { direction = "down" } })
rex.bind("pane/f", "then_normal", { action = "pane.zoom" })
rex.bind("pane/n", "then_normal", { action = "pane.split", args = { direction = "auto" } })
rex.bind("pane/p", "pane.focus_next")
rex.bind("pane/ctrl+p", "client.mode.exit_all")
rex.bind("pane/r", "then_normal", { action = "pane.split", args = { direction = "right" } })

-- tab
for _, k in ipairs({ "left", "up", "h", "k" }) do rex.bind("tab/" .. k, "client.tab.previous") end
for _, k in ipairs({ "down", "right", "j", "l" }) do rex.bind("tab/" .. k, "client.tab.next") end
for i = 1, 9 do
  rex.bind("tab/" .. i, "then_normal", { action = "client.tab.goto", args = { index = i } })
end
rex.bind("tab/b", "then_normal", { action = "pane.move_to_new_tab" })
rex.bind("tab/n", "then_normal", { action = "client.tab.new" })
rex.bind("tab/r", "then_normal", { action = "client.tab.rename" })
rex.bind("tab/ctrl+t", "client.mode.exit_all")
rex.bind("tab/x", "then_normal", { action = "client.tab.close" })

-- resize
for _, d in ipairs({ { "left", "left" }, { "down", "down" }, { "up", "up" }, { "right", "right" },
                     { "h", "left" }, { "j", "down" }, { "k", "up" }, { "l", "right" } }) do
  rex.bind("resize/" .. d[1], "pane.resize", { direction = d[2] })
end
rex.bind("resize/ctrl+n", "client.mode.exit_all")

-- move
for _, d in ipairs({ { "left", "left" }, { "down", "down" }, { "up", "up" }, { "right", "right" },
                     { "h", "left" }, { "j", "down" }, { "k", "up" }, { "l", "right" } }) do
  rex.bind("move/" .. d[1], "pane.move", { direction = d[2] })
end
rex.bind("move/ctrl+h", "client.mode.exit_all")

-- scroll
for _, d in ipairs({ { "left", "left" }, { "down", "down" }, { "up", "up" }, { "right", "right" },
                     { "h", "left" }, { "j", "down" }, { "k", "up" }, { "l", "right" } }) do
  rex.bind("scroll/alt+" .. d[1], "then_normal", { action = "pane.focus", args = { direction = d[2] } })
end
-- shared_among "scroll" "search"
rex.bind("scroll/pagedown", "client.scroll.page_down")
rex.bind("scroll/pageup", "client.scroll.page_up")
rex.bind("scroll/left", "client.scroll.page_up")
rex.bind("scroll/down", "client.scroll.lines", { count = 1 })
rex.bind("scroll/up", "client.scroll.lines", { count = -1 })
rex.bind("scroll/right", "client.scroll.page_down")
rex.bind("scroll/ctrl+b", "client.scroll.page_up")
rex.bind("scroll/ctrl+c", "then_normal", { action = "client.scroll.bottom" })
rex.bind("scroll/d", "client.scroll.pages", { count = 0.5 })
rex.bind("scroll/ctrl+f", "client.scroll.page_down")
rex.bind("scroll/h", "client.scroll.page_up")
rex.bind("scroll/j", "client.scroll.lines", { count = 1 })
rex.bind("scroll/k", "client.scroll.lines", { count = -1 })
rex.bind("scroll/l", "client.scroll.page_down")
rex.bind("scroll/ctrl+s", "client.mode.exit_all")
rex.bind("scroll/u", "client.scroll.pages", { count = -0.5 })

-- tmux
for _, d in ipairs({ { "left", "left" }, { "down", "down" }, { "up", "up" }, { "right", "right" },
                     { "h", "left" }, { "j", "down" }, { "k", "up" }, { "l", "right" } }) do
  rex.bind("tmux/" .. d[1], "then_normal", { action = "pane.focus", args = { direction = d[2] } })
end
rex.bind("tmux/shift+'", "then_normal", { action = "pane.split", args = { direction = "down" } })
rex.bind("tmux/shift+5", "then_normal", { action = "pane.split", args = { direction = "right" } })
rex.bind("tmux/,", "then_normal", { action = "client.tab.rename" })
rex.bind("tmux/[", "client.mode.enter", { name = "scroll" })
rex.bind("tmux/ctrl+b", "then_normal", { action = "pane.send_key", args = { key = "ctrl+b" } })
rex.bind("tmux/c", "then_normal", { action = "client.tab.new" })
rex.bind("tmux/n", "then_normal", { action = "client.tab.next" })
rex.bind("tmux/o", "pane.focus_next")
rex.bind("tmux/p", "then_normal", { action = "client.tab.previous" })
rex.bind("tmux/z", "then_normal", { action = "pane.zoom" })

-- >>> termbook (managed by `termbook rex install`; edit the options freely)
-- termbook.lua is installed locally by termbook, not kept in dotfiles; skip it when absent.
local has_termbook, termbook = pcall(require, "termbook")
if has_termbook then termbook.setup{ resume_trust = true } end
-- <<< termbook
