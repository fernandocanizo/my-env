-- Local window rules.
-- Migrated from local rules in ../hyprland.conf for Hyprland 0.55 Lua config.

-- Evince is floated by Omarchy defaults. Keep PDFs opened from the CLI on the
-- current workspace as tiled/tabbed instead.
hl.window_rule({
  match = { class = "org.gnome.Evince" },
  tag = "-floating-window",
  tile = true,
})

-- Tile the main Steam window in hy3; keep Friends List and dialogs floating.
hl.window_rule({
  name = "steam-main-tiled",
  match = { class = "steam", initial_title = "Steam" },
  float = false,
  tile = true,
})

-- Large centered modal for btop launched from waybar load average.
hl.window_rule({
  name = "btop-modal-float",
  match = { class = "org.omarchy.btop-modal" },
  float = true,
})

hl.window_rule({
  name = "btop-modal-size",
  match = { class = "org.omarchy.btop-modal" },
  size = { 2112, 1320 },
})

hl.window_rule({
  name = "btop-modal-center",
  match = { class = "org.omarchy.btop-modal" },
  center = true,
})

-- Give Impala the same large centered terminal size as the btop modal.
hl.window_rule({
  name = "impala-modal",
  match = { class = "org.omarchy.impala" },
  tag = "-floating-window",
  float = true,
  size = { 2112, 1320 },
  center = true,
})

-- Make Geeqie's Ctrl+R rename dialog large enough to edit long filenames.
hl.window_rule({
  name = "geeqie-rename-dialog-size",
  match = { class = "org.geeqie.Geeqie", title = "Rename - Geeqie" },
  size = { 1200, 840 },
})

hl.window_rule({
  name = "geeqie-rename-dialog-center",
  match = { class = "org.geeqie.Geeqie", title = "Rename - Geeqie" },
  center = true,
})

-- VCMI (HoMM 3 engine) runs under XWayland and ignores its own fullscreen
-- setting on Hyprland, opening a small floating window. Force fullscreen.
hl.window_rule({
  name = "vcmi-fullscreen",
  match = { class = "^vcmiclient$" },
  fullscreen = true,
})
