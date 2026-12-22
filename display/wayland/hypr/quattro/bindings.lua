-- Personal bindings loaded by Quattro after its stock bindings.

o.rebind("SUPER + SPACE", "Apps", { ipc = "omarchy.dock.apps" })
o.rebind("SUPER + ALT + SPACE", "Omarchy menu", { menu = "root" })

-- Remove Quattro's window resizing shortcuts and restore Omarchy 3 scratchpad keys.
for _, modifiers in ipairs({ "", "SHIFT + ", "ALT + ", "SHIFT + ALT + ", "CTRL + ", "CTRL + SHIFT + " }) do
  hl.unbind("SUPER + " .. modifiers .. "code:20")
  hl.unbind("SUPER + " .. modifiers .. "code:21")
end
hl.unbind("SUPER + mouse:273")
hl.bind("SUPER + code:20", hl.dsp.workspace.toggle_special("scratchpad"), { description = "Toggle scratchpad" })

hl.unbind("PRINT")
hl.unbind("SUPER + CTRL + ALT + C")
o.rebind("CTRL + PRINT", "Screenshot (edit before saving)", "omarchy-capture-screenshot --editor overlay")

-- Do not cycle back into automatic tiling. Explicit splits will get their own bindings.
for _, keys in ipairs({ "SUPER + J", "SUPER + L", "SUPER + ALT + L", "XF86Display" }) do
  hl.unbind(keys)
end

-- Hyprland moves the whole group unless the focused tab is detached first.
---@param window HL.Window
local function detach_focused_tab(window)
  local group = window.group
  if not group or group.size <= 1 then return true end

  group:remove(window)
  local active, remaining = hl.get_active_window(), window.group
  return active ~= nil and active.address == window.address and (not remaining or remaining.size <= 1)
end

local scratchpad = "special:scratchpad"
function o.move_tab_to_scratchpad()
  local window = hl.get_active_window()
  local workspace = window and window.workspace
  if not window or not workspace or window.pinned or workspace.name == scratchpad then return end
  if not detach_focused_tab(window) then return end
  hl.dispatch(hl.dsp.window.move({ window = window, workspace = scratchpad, follow = false }))
end

o.bind_expressions[o.move_tab_to_scratchpad] = "o.move_tab_to_scratchpad"
for _, keys in ipairs({ "SUPER + SHIFT + code:20", "SUPER + ALT + S" }) do
  o.rebind(keys, "Move focused window to scratchpad", o.move_tab_to_scratchpad)
end

-- Keep Quattro's per-monitor workspace slots, but move just the focused tab.
o.move_tab_to_workspace = {}
local function move_tab_to_workspace(slot, follow)
  local move = o.workspaces.move_window(slot, follow)
  return function()
    local window = hl.get_active_window()
    local monitor = hl.get_active_monitor()
    local workspace = window and window.workspace
    if not window or not monitor or not workspace or window.pinned
        or workspace.id == o.workspaces.workspace_id(monitor, slot) then return end

    if detach_focused_tab(window) then move() end
  end
end

-- Restore Omarchy 3: Shift stays here, Shift+Alt follows the moved window.
for slot = 1, 10 do
  local key = "code:" .. tostring(slot + 9)
  local stay = move_tab_to_workspace(slot, false)
  local follow = move_tab_to_workspace(slot, true)
  o.move_tab_to_workspace[slot] = { stay = stay, follow = follow }
  o.bind_expressions[stay] = "o.move_tab_to_workspace[" .. slot .. "].stay"
  o.bind_expressions[follow] = "o.move_tab_to_workspace[" .. slot .. "].follow"
  o.rebind("SUPER + SHIFT + " .. key, "Move focused window silently to workspace " .. slot, stay)
  o.rebind("SUPER + SHIFT + ALT + " .. key, "Move focused window to workspace " .. slot .. " and follow", follow)
end

---@param window HL.Window
local function focus_tab(window)
  local group = window.group
  if group and group.current and group.current.address ~= window.address then
    for index, member in ipairs(group.members) do
      if member.address == window.address then
        hl.dispatch(hl.dsp.group.active({ window = group.current, index = index }))
        break
      end
    end
  end
  hl.dispatch(hl.dsp.focus({ window = window }))
end

local telegram_classes = { ["org.telegram.desktop"] = true, telegram = true, telegramdesktop = true }

local function toggle_telegram()
  local workspace = hl.get_active_workspace()
  if not workspace then return end

  for _, window in ipairs(hl.get_windows({ mapped = true })) do
    if telegram_classes[window.class:lower()] then
      local active = hl.get_active_window()
      local here = window.workspace and window.workspace.id == workspace.id
      local hiding = here and active and active.address == window.address
      if hiding or not here then
        -- Hyprland moves the whole group unless we first detach this tab.
        local group = window.group
        if group and group.size > 1 then group:remove(window) end
        local destination = hiding and "special:telegram" or tostring(workspace.id)
        hl.dispatch(hl.dsp.window.move({ window = window, workspace = destination, follow = false }))
      end
      if not hiding then focus_tab(window) end
      return
    end
  end

  hl.dispatch(hl.dsp.exec_cmd("uwsm-app -- Telegram"))
end

o.rebind("SUPER + ALT + T", "Toggle Telegram", toggle_telegram)

local function cycle_workspace_windows(step)
  return function()
    local workspace = hl.get_active_special_workspace() or hl.get_active_workspace()
    if not workspace then return end

    local windows = {}
    for _, window in ipairs(hl.get_workspace_windows(workspace)) do
      if window.workspace and window.workspace.id == workspace.id
          and window.mapped and (window.group or (not window.hidden and window.accepts_input)) then
        windows[#windows + 1] = window
      end
    end
    if #windows == 0 then return end

    -- Raising a floating window must not change the order of the next cycle.
    table.sort(windows, function(a, b) return a.stable_id < b.stable_id end)
    local active = hl.get_active_window()
    local target = step == 1 and windows[1] or windows[#windows]
    for i, window in ipairs(windows) do
      if active and window.address == active.address then
        if #windows == 1 then return end
        target = windows[(i - 1 + step) % #windows + 1]
        break
      end
    end

    focus_tab(target)
    local focused = hl.get_active_window()
    if target.floating and focused and focused.address == target.address then
      hl.dispatch(hl.dsp.window.bring_to_top())
    end
  end
end

-- Restore the old behavior on both modifier keys. Quattro otherwise changes
-- workspaces on Super+Tab and Super+Shift+Tab.
for _, modifier in ipairs({ "ALT", "SUPER" }) do
  o.rebind(modifier .. " + TAB", "Next window on current workspace", cycle_workspace_windows(1))
  o.rebind(modifier .. " + SHIFT + TAB", "Previous window on current workspace", cycle_workspace_windows(-1))
end
