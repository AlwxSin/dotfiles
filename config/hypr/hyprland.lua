-- Hyprland 0.55+ Lua config. See https://wiki.hypr.land/Configuring/Start/

local vars = require("hypr.vars")

------------------
---- MONITORS ----
------------------

-- Explicit positions: both externals are the same model with identical rules,
-- so "auto-left" gave no stable left/right — re-plugging the cables silently
-- swapped them. Logical widths: externals 2560/1.25 = 2048, eDP-1 2880/2 = 1440.
hl.monitor({ output = vars.extMonitorLeft, mode = "preferred", position = "-4096x0", scale = 1.25, vrr = 1 })
hl.monitor({ output = vars.extMonitorRight, mode = "preferred", position = "-2048x0", scale = 1.25, vrr = 1 })
hl.monitor({ output = "eDP-1", mode = "preferred", position = "0x0", scale = "auto", vrr = 1 })

-------------------
---- MY PROGRAMS --
-------------------

hl.env("TERMINAL", vars.terminal)

----------------------
---- SUB-MODULES -----
----------------------

require("hypr.envs")
require("hypr.apps")
require("hypr.autostart")
require("hypr.looknfeel")
require("hypr.input")
require("hypr.bindings")
require("hypr.windows")
