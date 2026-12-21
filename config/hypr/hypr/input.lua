hl.config({
    input = {
        kb_layout         = "us,ru",
        kb_variant        = "",
        kb_model          = "",
        kb_options        = "caps:none", -- physical key 66 controls dictation
        kb_rules          = "",

        follow_mouse      = 1,
        sensitivity       = 0, -- -1.0 ... 1.0
        repeat_rate       = 50,
        repeat_delay      = 200,
        numlock_by_default = true,

        touchpad = {
            natural_scroll = false,
            -- clickfinger_behavior = true,
        },
    },
})

-- Per-device configs
hl.device({
    name      = "mx-keys-keyboard",
    kb_layout = "us,ru",
    kb_options = "caps:none",
})

hl.device({
    name        = "epic-mouse-v1",
    sensitivity = -0.5,
})

hl.device({
    name        = "apple-inc.-magic-trackpad-usb-c",
    sensitivity = 0.3,
})

-- Trackpad gestures (apply to all touchpads)
-- XF86Back/XF86Forward instead of Alt+Left/Right: browsers understand them,
-- terminals/tmux don't treat them as word navigation
hl.gesture({
    fingers   = 3,
    direction = "left",
    action    = function() hl.dispatch(hl.dsp.send_shortcut({ mods = "", key = "XF86Back" })) end,
})
hl.gesture({
    fingers   = 3,
    direction = "right",
    action    = function() hl.dispatch(hl.dsp.send_shortcut({ mods = "", key = "XF86Forward" })) end,
})
hl.config({
    gestures = {
        workspace_swipe_invert = false, -- no "natural" direction
    },
})
hl.gesture({
    fingers   = 4,
    direction = "horizontal",
    action    = "workspace",
})

-- Scratchpad: 4 fingers down shows it, up hides it (no-op if already in that state)
local function set_scratchpad(shown)
    local active = hl.get_active_special_workspace()
    local is_shown = active ~= nil and active.name == "special:magic"
    if is_shown ~= shown then
        hl.dispatch(hl.dsp.workspace.toggle_special("magic"))
    end
end
hl.gesture({ fingers = 4, direction = "down", action = function() set_scratchpad(true) end })
hl.gesture({ fingers = 4, direction = "up",   action = function() set_scratchpad(false) end })

-- Hold the wheel and move the mouse to scroll (incl. horizontally)
hl.device({
    name          = "bt-wm-v60",
    scroll_method = "on_button_down",
    scroll_button = 274, -- BTN_MIDDLE
})

-- Scroll nicely in the terminal
hl.window_rule({
    name  = "nice-scroll-alacritty-kitty",
    match = { class = "(Alacritty|kitty)" },
    scroll_touchpad = 1.5,
})

hl.window_rule({
    name  = "nice-scroll-ghostty",
    match = { class = "com.mitchellh.ghostty" },
    scroll_touchpad = 0.2,
})
