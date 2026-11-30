-- ===============================================
-- Nyverune Hyprland - Monitors Configuration
-- https://wiki.hypr.land/configuring/core/monitors/
-- ===============================================

hl.monitor({
    output   = "eDP-1",
    mode     = "preferred",
    position = "0x0",
    scale    = "1",
})

-- External HDMI (primary when connected). Placed right after eDP-1 (1366px wide)
-- with no gap, so the cursor can move freely between both screens.
hl.monitor({
    output   = "HDMI-A-1",
    mode     = "preferred",
    position = "1366x0",
    scale    = "1",
})

hl.monitor({
    output   = "",
    mode     = "preferred",
    position = "auto",
    scale    = "1",
})
