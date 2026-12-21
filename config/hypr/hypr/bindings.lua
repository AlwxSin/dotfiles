local vars = require("hypr.vars")
local mod  = vars.mainMod

-- Basic bindings
hl.bind(mod .. " + Q",     hl.dsp.exec_cmd(vars.terminal))
hl.bind(mod .. " + C",     hl.dsp.window.close())
hl.bind(mod .. " + M",     hl.dsp.exec_cmd("uwsm stop"))
hl.bind(mod .. " + E",     hl.dsp.exec_cmd(vars.fileManager))
hl.bind(mod .. " + V",     hl.dsp.window.float({ action = "toggle" }))
hl.bind(mod .. " + space", hl.dsp.exec_cmd(vars.menu))
hl.bind(mod .. " + P",     hl.dsp.window.pseudo()) -- dwindle pseudotile
hl.bind(mod .. " + D",     hl.dsp.layout("togglesplit"))

local lock = "~/.config/hypr/hyprlock/lock.sh"
hl.bind("switch:on:Lid Switch", hl.dsp.exec_cmd(lock), { locked = true, bypass_inhibitor = true })
hl.bind(mod .. " + SHIFT + CTRL + L", hl.dsp.exec_cmd(lock))
hl.bind(mod .. " + SHIFT + R",        hl.dsp.exec_cmd("hyprctl reload"))

-- Move focus with mainMod + hjkl
hl.bind(mod .. " + H", hl.dsp.focus({ direction = "left" }))
hl.bind(mod .. " + L", hl.dsp.focus({ direction = "right" }))
hl.bind(mod .. " + K", hl.dsp.focus({ direction = "up" }))
hl.bind(mod .. " + J", hl.dsp.focus({ direction = "down" }))

-- Swap window with mainMod + SHIFT + hjkl
hl.bind(mod .. " + SHIFT + H", hl.dsp.window.swap({ direction = "left" }), { desc = "Swap window to the left" })
hl.bind(mod .. " + SHIFT + L", hl.dsp.window.swap({ direction = "right" }), { desc = "Swap window to the right" })
hl.bind(mod .. " + SHIFT + K", hl.dsp.window.swap({ direction = "up" }), { desc = "Swap window up" })
hl.bind(mod .. " + SHIFT + J", hl.dsp.window.swap({ direction = "down" }), { desc = "Swap window down" })

-- Workspaces 1..10 (10 maps to key 0)
for i = 1, 10 do
    local key = i % 10
    hl.bind(mod .. " + " .. key,             hl.dsp.focus({ workspace = i }))
    hl.bind(mod .. " + SHIFT + " .. key,     hl.dsp.window.move({ workspace = i }))
end

-- Special workspace (scratchpad)
hl.bind(mod .. " + grave",         hl.dsp.workspace.toggle_special("magic"))
hl.bind(mod .. " + SHIFT + grave", hl.dsp.window.move({ workspace = "special:magic" }))

-- Scroll through existing workspaces with mainMod + scroll
hl.bind(mod .. " + mouse_down", hl.dsp.focus({ workspace = "e+1" }))
hl.bind(mod .. " + mouse_up",   hl.dsp.focus({ workspace = "e-1" }))

-- Move window with mainMod + LMB drag (replaces bindm)
hl.bind(mod .. " + mouse:272", hl.dsp.window.drag(), { mouse = true })

-- Resize active window via "-"/"=" keys (code:20 / code:21)
hl.bind(mod .. " + code:20",         hl.dsp.window.resize({ x = -100, y = 0,   relative = true }), { desc = "Expand window left" })
hl.bind(mod .. " + code:21",         hl.dsp.window.resize({ x = 100,  y = 0,   relative = true }), { desc = "Shrink window left" })
hl.bind(mod .. " + SHIFT + code:20", hl.dsp.window.resize({ x = 0,    y = -100, relative = true }), { desc = "Shrink window up" })
hl.bind(mod .. " + SHIFT + code:21", hl.dsp.window.resize({ x = 0,    y = 100,  relative = true }), { desc = "Expand window down" })

-- Switch keyboard layouts (Alt L → us, Alt R → ru)
-- Bare consuming binds — the original form that never upset Electron (Loop).
-- Don't rewrite this as key-event tap-detection: unconsumed Alt makes
-- Electron move focus from the input to the menu bar (tried on 0.56).
-- For windows in alt_passthrough the binds are disabled entirely,
-- so the app gets Alt natively (factorio alt-mode etc.)
-- 0.57+: a bind doesn't match while a non-modifier key is still held, so
-- fast-typing rollover misses the switch. release = true doesn't help: the
-- same check runs on release.
local layout_binds = {
    hl.bind("ALT_L", hl.dsp.exec_cmd("hyprctl switchxkblayout all 0")),
    hl.bind("ALT_R", hl.dsp.exec_cmd("hyprctl switchxkblayout all 1")),
}

local alt_passthrough = { ["com.factorio.Factorio"] = true }

local function update_alt_binds()
    local win = hl.get_active_window()
    local pass = win ~= nil and alt_passthrough[win.class] == true
    for _, b in ipairs(layout_binds) do b:set_enabled(not pass) end
end

hl.on("window.active", update_alt_binds)
update_alt_binds() -- config may reload while a passthrough window is focused

-- Some apps close the window on Ctrl+W; remap it to delete-word there.
-- Enabled only while such a window is focused, so other apps keep native Ctrl+W.
local ctrl_w = hl.bind("CTRL + W", hl.dsp.send_shortcut({ mods = "CTRL", key = "BackSpace" }))

local ctrl_w_remap = {
    ["Loop"]                 = true,
    ["org.telegram.desktop"] = true,
}

local function update_ctrl_w_bind()
    local win = hl.get_active_window()
    ctrl_w:set_enabled(win ~= nil and ctrl_w_remap[win.class] == true)
end

hl.on("window.active", update_ctrl_w_bind)
update_ctrl_w_bind()

-- Media keys
hl.bind("XF86AudioRaiseVolume",  hl.dsp.exec_cmd("pamixer --increase=5 --unmute"), { repeating = true })
hl.bind("XF86AudioLowerVolume",  hl.dsp.exec_cmd("pamixer --decrease=5 --unmute"), { repeating = true })
hl.bind("XF86AudioMute",         hl.dsp.exec_cmd("pamixer --toggle-mute"))

hl.bind("XF86MonBrightnessUp",   hl.dsp.exec_cmd("brightnessctl set +10%"), { repeating = true })
hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd(
    "sh -c 'cur=$(brightnessctl get); if [ \"$cur\" -le 50 ]; then brightnessctl set 10-; else brightnessctl set 10%-; fi'"
), { repeating = true })

-- Apple AirPods play/pause (bindl → locked screen)
hl.bind("XF86AudioPlay", hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioNext", hl.dsp.exec_cmd("playerctl next"),       { locked = true })
hl.bind("XF86AudioPrev", hl.dsp.exec_cmd("playerctl previous"),   { locked = true })

-- Screenshots (grimblast + satty)
-- S            → active window → clipboard
-- CTRL+S       → region        → clipboard
-- SHIFT+S      → active window → satty → clipboard
-- CTRL+SHIFT+S → region        → satty → clipboard
hl.bind(mod .. " + S",                hl.dsp.exec_cmd("grimblast --notify --freeze --scale 2 copy active"))
hl.bind(mod .. " + CTRL + S",         hl.dsp.exec_cmd("grimblast --notify --freeze --scale 2 copy area"))
hl.bind(mod .. " + SHIFT + S",        hl.dsp.exec_cmd("sh -c 'grimblast --freeze --scale 2 save active - | satty --filename - --early-exit --copy-command wl-copy'"))
hl.bind(mod .. " + CTRL + SHIFT + S", hl.dsp.exec_cmd("sh -c 'grimblast --freeze --scale 2 save area - | satty --filename - --early-exit --copy-command wl-copy'"))

-- OCR: extract text from screen region → clipboard
local ocr_cmd = [[sh -c 'grimblast --freeze --scale 2 save area - | tesseract stdin stdout --oem 1 --psm 6 -l eng+rus --dpi 300 2>/dev/null | tr -d "\f" | wl-copy && notify-send "OCR" "Copied to clipboard"']]
hl.bind(mod .. " + CTRL + O", hl.dsp.exec_cmd(ocr_cmd))

-- Voxtype: toggle push-to-talk dictation
hl.bind(mod .. " + CTRL + X", hl.dsp.exec_cmd("voxtype record toggle"))
local dictate = "python -B ~/.config/bin/giga-dictate/trigger.py"
hl.bind(mod .. " + CTRL + SHIFT + X", hl.dsp.exec_cmd(dictate))
-- code:66 = Caps Lock. Hold to dictate, release to stop.
-- Only consume full matches. While Caps Lock is held, virtual keystrokes
-- partially match both binds. Keep release armed across those keystrokes.
hl.bind("code:66", hl.dsp.exec_cmd(dictate .. " --hold"), { auto_consuming = true })
hl.bind("code:66", hl.dsp.exec_cmd(dictate .. " --release"), {
    release = true, ignore_mods = true, transparent = true, auto_consuming = true,
})
