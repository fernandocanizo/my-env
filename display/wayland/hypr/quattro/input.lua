-- Keep US punctuation on its usual keys and type Spanish accents with Right Alt.
hl.config({
  input = {
    kb_layout = "us",
    kb_variant = "altgr-intl",
    -- Disable Caps Lock and Omarchy's Shift+Caps Lock Compose shortcut.
    kb_options = "caps:none",
  },
})
