-- Loaded at runtime by Service.qml. Runs once per Hyprland config load.
if _G.maclike_windowing_loaded then return end
_G.maclike_windowing_loaded = true

local plugin = "maziak.maclike-windowing"

hl.config({ input = { touchpad = { natural_scroll = true } } })

local function gesture(fingers, direction, action)
  pcall(hl.gesture, { fingers = fingers, direction = direction, action = "unset" })
  hl.gesture({ fingers = fingers, direction = direction, action = action })
end

local function run(command)
  return function() hl.dispatch(hl.dsp.exec_cmd(command)) end
end

-- Three fingers: switch workspace, show all windows, put them back.
gesture(3, "left", function() hl.dispatch(hl.dsp.focus({ workspace = "r+1" })) end)
gesture(3, "right", function() hl.dispatch(hl.dsp.focus({ workspace = "r-1" })) end)
gesture(3, "up", run("omarchy-shell shell summon " .. plugin))
gesture(3, "down", run("omarchy-shell shell hide " .. plugin))

-- Four fingers: take the active window along.
gesture(4, "left", function() hl.dispatch(hl.dsp.window.move({ workspace = "r+1" })) end)
gesture(4, "right", function() hl.dispatch(hl.dsp.window.move({ workspace = "r-1" })) end)

-- Super + O: keep the active window with you on every workspace (again to undo).
-- Pinning would hold it above everything, so the window is tagged instead and
-- moved along on each workspace switch, underneath the windows already there.
local function is_sticky(window)
  local tags = window.tags
  if type(tags) == "string" then tags = { tags } end
  for _, tag in ipairs(tags or {}) do
    if tag:gsub("%*$", "") == "sticky" then return true end
  end
  return false
end

pcall(hl.unbind, "SUPER + O")
hl.bind("SUPER + O", function()
  local window = hl.get_active_window()
  if not window then return end
  if window.pinned then hl.dispatch(hl.dsp.window.pin({ window = window })) end
  local on = not is_sticky(window)
  hl.dispatch(hl.dsp.window.tag({ tag = on and "+sticky" or "-sticky", window = window }))
  hl.dispatch(hl.dsp.exec_cmd("omarchy-notification-send '" .. (on and "Window shown on all workspaces" or "Window stays on this workspace") .. "'"))
end, { description = "Show window on all workspaces" })

hl.on("workspace.active", function(workspace)
  if not workspace or workspace.id < 1 then return end
  for _, window in ipairs(hl.get_windows()) do
    if is_sticky(window) and window.workspace and window.workspace.id >= 1 and window.workspace.id ~= workspace.id
        and window.monitor and workspace.monitor and window.monitor.id == workspace.monitor.id then
      hl.dispatch(hl.dsp.window.move({ workspace = workspace.id, window = window, follow = false }))
      hl.dispatch(hl.dsp.window.alter_zorder({ mode = "bottom", window = window }))
    end
  end
end)
