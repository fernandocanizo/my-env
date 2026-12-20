-- Use native Hyprland groups as the tab strip, with no automatic splits.
hl.config({
  general = { layout = "monocle" },
  group = {
    auto_group = false, -- Group by destination workspace, not by focused window.
    groupbar = { enabled = true, disable_when_only = false },
  },
})

---@param window HL.Window|nil
local function tab_window(window)
  if not window or not window.mapped or window.floating or window.pinned then return end
  local workspace = window.workspace
  if not workspace or workspace.special or workspace.tiled_layout ~= "monocle" then return end
  local current_group = window.group
  if current_group and (current_group.locked or current_group.denied) then return end

  for _, peer in ipairs(hl.get_workspace_windows(workspace)) do
    local group = peer.group
    if peer.mapped and not peer.floating and group and group ~= current_group
        and not group.locked and not group.denied then
      group:add(window)
      return
    end
  end

  if not current_group then
    hl.dispatch(hl.dsp.group.toggle({ window = window }))
  end
end

hl.on("window.open", tab_window)

hl.on("window.move_to_workspace", function(window)
  -- The move event can arrive before the layout target is attached at its destination.
  hl.timer(function() tab_window(window) end, { timeout = 1, type = "oneshot" })
end)

hl.on("config.reloaded", function()
  local focused = hl.get_active_window()
  for _, workspace in ipairs(hl.get_workspaces()) do
    if not workspace.special and workspace.tiled_layout == "monocle" then
      for _, window in ipairs(hl.get_workspace_windows(workspace)) do
        tab_window(window)
      end
    end
  end
  -- Adopting existing tiles can select the last attached tab; keep the user's focus.
  if focused and focused.mapped then
    local group = focused.group
    if group and group.current and group.current.address ~= focused.address then
      for index, member in ipairs(group.members) do
        if member.address == focused.address then
          hl.dispatch(hl.dsp.group.active({ index = index, window = group.current }))
          break
        end
      end
    end
  end
end)
