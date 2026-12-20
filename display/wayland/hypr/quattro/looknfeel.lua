-- Omarchy writes the current palette here and reloads Hyprland on theme changes.
local palette = {}
local home = os.getenv("HOME")
local colors = home and io.open(home .. "/.local/state/omarchy/current/theme/colors.toml", "r")
if colors then
  for line in colors:lines() do
    local key, hex = line:match('^%s*([%w_]+)%s*=%s*"#(%x%x%x%x%x%x)"')
    if key then palette[key] = hex end
  end
  colors:close()
end

---@param hex string
local function luminance(hex)
  local function channel(start)
    local value = assert(tonumber(hex:sub(start, start + 1), 16)) / 255
    return value <= 0.04045 and value / 12.92 or ((value + 0.055) / 1.055) ^ 2.4
  end
  return 0.2126 * channel(1) + 0.7152 * channel(3) + 0.0722 * channel(5)
end

local function contrasting_text(background, preferred)
  local bg = luminance(background)
  if preferred then
    local fg = luminance(preferred)
    if (math.max(bg, fg) + 0.05) / (math.min(bg, fg) + 0.05) >= 4.5 then
      return preferred
    end
  end
  return bg > 0.179 and "000000" or "ffffff"
end

local function rgb(hex) return "rgb(" .. hex .. ")" end
local accent = palette.accent or "7d82d9"
local surface = palette.lighter_background or palette.selection or "131a3a"
if surface:lower() == accent:lower() then surface = contrasting_text(accent) end
local active_text = rgb(contrasting_text(accent))
local inactive_text = rgb(contrasting_text(surface, palette.foreground))

-- Use native Hyprland groups as the tab strip, with no automatic splits.
hl.config({
  general = {
    layout = "monocle",
    gaps_in = 0,
    gaps_out = 0,
  },
  group = {
    auto_group = false, -- Group by destination workspace, not by focused window.
    groupbar = {
      enabled = true,
      disable_when_only = false,
      gradients = true, -- Hyprland draws the tab fill only with this enabled.
      font_size = 14,
      height = 27,
      indicator_height = 0,
      indicator_gap = 0,
      text_color = active_text,
      text_color_inactive = inactive_text,
      text_color_locked_active = active_text,
      text_color_locked_inactive = inactive_text,
      col = {
        active = rgb(accent),
        inactive = rgb(surface),
        locked_active = rgb(accent),
        locked_inactive = rgb(surface),
      },
    },
  },
})

-- Enlarge Omarchy's standard modals without resizing unrelated floating windows.
hl.window_rule({
  match = { tag = "floating-window" },
  size = { "monitor_w*0.8", "monitor_h*0.8" },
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
