-- Use this file on reload instead of Omarchy's saved monitor-panel settings.
_G.omarchy_monitor_panel_settings = false

-- Uncomment one alternate scale, then run `hyprctl reload`.
local scale = 1.6
-- scale = 2
-- scale = 1.875
-- scale = 1.5
-- scale = 4 / 3 -- 1.333…

hl.monitor({ output = "desc:LG Display 0x06AA", mode = "preferred", position = "auto", scale = scale })
