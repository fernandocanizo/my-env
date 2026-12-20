-- Personal bindings loaded by Quattro after its stock bindings.

o.rebind("SUPER + SPACE", "Apps", { ipc = "omarchy.dock.apps" })
o.rebind("SUPER + ALT + SPACE", "Omarchy menu", { menu = "root" })

hl.unbind("PRINT")
hl.unbind("SUPER + CTRL + ALT + C")
o.rebind("CTRL + PRINT", "Screenshot (edit before saving)", "omarchy-capture-screenshot --editor overlay")

-- Do not cycle back into automatic tiling. Explicit splits will get their own bindings.
for _, keys in ipairs({ "SUPER + J", "SUPER + L", "SUPER + ALT + L", "XF86Display" }) do
  hl.unbind(keys)
end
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

    -- A background tab must become the visible member before it can take focus.
    local group = target.group
    if group and group.current and group.current.address ~= target.address then
      for index, member in ipairs(group.members) do
        if member.address == target.address then
          hl.dispatch(hl.dsp.group.active({ window = group.current, index = index }))
          break
        end
      end
    end

    hl.dispatch(hl.dsp.focus({ window = target }))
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
