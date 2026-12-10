-- Personal input overrides, loaded after Omarchy's defaults
-- (/usr/share/omarchy/default/hypr/input.lua). Managed by chezmoi.
-- See https://wiki.hypr.land/Configuring/Basics/Variables/#input
hl.config({
  input = {
    -- Latin American Spanish first (Omarchy's bindings resolve against the
    -- first layout), then English (US). Switch with Left Alt + Right Alt.
    kb_layout = "latam,us",
    kb_variant = "",
    -- Keep Omarchy's Shift + Caps Lock compose key.
    kb_options = "omarchy:shift_caps_compose,grp:alts_toggle",

    -- Classic (non-natural) scrolling on mouse and touchpad.
    natural_scroll = false,
    touchpad = {
      natural_scroll = false,
    },
  },
})
