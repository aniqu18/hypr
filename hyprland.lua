-- Hyprland config, Lua format (Hyprland 0.55+).
--
-- hyprland.conf holds the SAME config in the old format for machines on
-- Hyprland <= 0.54. Newer Hyprland reads only this file; older reads only
-- the .conf. Keep the two in sync when changing either.
--
-- Wiki: https://wiki.hypr.land/configuring/
-- API reference (types for every option): /usr/share/hypr/stubs/hl.meta.lua

local home = os.getenv("HOME")
local hypr = home .. "/.config/hypr"


------------------
---- MONITORS ----
------------------

hl.monitor({ output = "", mode = "preferred", position = "auto", scale = "auto" })

-- Laptop screen off while the lid is closed. Read the lid state directly on
-- every config load, so a reload never re-enables a closed screen.
-- (hyprland.conf does this via lid.sh writing lid-monitor.conf.)
local function lid_closed()
    local p = io.popen("cat /proc/acpi/button/lid/*/state 2>/dev/null")
    if not p then return false end
    local state = p:read("*a") or ""
    p:close()
    return state:find("closed") ~= nil
end

if lid_closed() then
    hl.monitor({ output = "eDP-1", disabled = true })
end


---------------------
---- MY PROGRAMS ----
---------------------

local terminal    = "kitty"
local fileManager = "nautilus --new-window"
local menu        = "wofi --show drun"


-------------------
---- AUTOSTART ----
-------------------

hl.on("hyprland.start", function()
    hl.exec_cmd("waybar")
    hl.exec_cmd("systemctl --user start hyprpolkitagent")
    hl.exec_cmd("hypridle")
    hl.exec_cmd("nm-applet --indicator")   -- Wi-Fi menu in the waybar tray
    hl.exec_cmd("hyprpaper")               -- wallpaper: see hyprpaper.conf
    -- mako (notifications) starts automatically via D-Bus when needed

    -- On login, Hyprland numbers workspaces per monitor (1, 2, 3...); switch to the linked "workspace 1"
    hl.exec_cmd("sleep 1 && " .. hypr .. "/ws.sh go 1")

    -- Ghost-cursor fix (cursor-reset.sh) is NOT run here: it's only needed on the
    -- hybrid Intel+NVIDIA laptop and can crash Hyprland elsewhere. On the
    -- laptop, put this in its local.lua:
    --   hl.on("hyprland.start", function()
    --       hl.exec_cmd(os.getenv("HOME") .. "/.config/hypr/cursor-reset.sh 2 5 10")
    --   end)
end)


-------------------------------
---- ENVIRONMENT VARIABLES ----
-------------------------------

hl.env("XCURSOR_SIZE", "24")
hl.env("HYPRCURSOR_SIZE", "24")

-- Hybrid Intel+NVIDIA: hardware cursors leave a ghost second cursor.
-- This alone is not enough: the laptop's local.lua runs cursor-reset.sh at login.
hl.config({
    cursor = {
        no_hardware_cursors = true,
    },
})


-----------------------
---- LOOK AND FEEL ----
-----------------------

hl.config({
    general = {
        gaps_in  = 5,
        gaps_out = 20,

        border_size = 2,

        col = {
            active_border   = { colors = { "rgba(33ccffee)", "rgba(00ff99ee)" }, angle = 45 },
            inactive_border = "rgba(595959aa)",
        },

        resize_on_border = false,
        allow_tearing    = false,

        layout = "dwindle",
    },

    decoration = {
        rounding       = 10,
        rounding_power = 2,

        active_opacity   = 1.0,
        inactive_opacity = 1.0,

        shadow = {
            enabled      = true,
            range        = 4,
            render_power = 3,
            color        = 0xee1a1a1a,
        },

        blur = {
            enabled  = true,
            size     = 3,
            passes   = 1,
            vibrancy = 0.1696,
        },
    },

    animations = {
        enabled = true,
    },
})

hl.curve("easeOutQuint",   { type = "bezier", points = { {0.23, 1},    {0.32, 1} } })
hl.curve("easeInOutCubic", { type = "bezier", points = { {0.65, 0.05}, {0.36, 1} } })
hl.curve("linear",         { type = "bezier", points = { {0, 0},       {1, 1}    } })
hl.curve("almostLinear",   { type = "bezier", points = { {0.5, 0.5},   {0.75, 1} } })
hl.curve("quick",          { type = "bezier", points = { {0.15, 0},    {0.1, 1}  } })

hl.animation({ leaf = "global",        enabled = true, speed = 10,   bezier = "default" })
hl.animation({ leaf = "border",        enabled = true, speed = 5.39, bezier = "easeOutQuint" })
hl.animation({ leaf = "windows",       enabled = true, speed = 4.79, bezier = "easeOutQuint" })
hl.animation({ leaf = "windowsIn",     enabled = true, speed = 4.1,  bezier = "easeOutQuint", style = "popin 87%" })
hl.animation({ leaf = "windowsOut",    enabled = true, speed = 1.49, bezier = "linear",       style = "popin 87%" })
hl.animation({ leaf = "fadeIn",        enabled = true, speed = 1.73, bezier = "almostLinear" })
hl.animation({ leaf = "fadeOut",       enabled = true, speed = 1.46, bezier = "almostLinear" })
hl.animation({ leaf = "fade",          enabled = true, speed = 3.03, bezier = "quick" })
hl.animation({ leaf = "layers",        enabled = true, speed = 3.81, bezier = "easeOutQuint" })
hl.animation({ leaf = "layersIn",      enabled = true, speed = 4,    bezier = "easeOutQuint", style = "fade" })
hl.animation({ leaf = "layersOut",     enabled = true, speed = 1.5,  bezier = "linear",       style = "fade" })
hl.animation({ leaf = "fadeLayersIn",  enabled = true, speed = 1.79, bezier = "almostLinear" })
hl.animation({ leaf = "fadeLayersOut", enabled = true, speed = 1.39, bezier = "almostLinear" })
hl.animation({ leaf = "workspaces",    enabled = true, speed = 1.94, bezier = "almostLinear", style = "fade" })
hl.animation({ leaf = "workspacesIn",  enabled = true, speed = 1.21, bezier = "almostLinear", style = "fade" })
hl.animation({ leaf = "workspacesOut", enabled = true, speed = 1.94, bezier = "almostLinear", style = "fade" })
hl.animation({ leaf = "zoomFactor",    enabled = true, speed = 7,    bezier = "quick" })

hl.config({
    dwindle = {
        preserve_split = true,
        -- (the old "pseudotile" switch no longer exists; Super+P still pseudotiles)
    },
    master = {
        new_status = "master",
    },
    misc = {
        force_default_wallpaper          = -1,
        disable_hyprland_logo            = false,
        disable_hyprland_guiutils_check  = true, -- Ubuntu does not package hyprland-guiutils
    },
})


---------------
---- INPUT ----
---------------

hl.config({
    input = {
        kb_layout  = "se",   -- per-machine layout goes in local.lua
        kb_variant = "",
        kb_model   = "",
        kb_options = "",
        kb_rules   = "",

        follow_mouse = 1,
        sensitivity  = 0,

        touchpad = {
            natural_scroll = false,
        },
    },
})

hl.gesture({ fingers = 3, direction = "horizontal", action = "workspace" })

hl.device({ name = "epic-mouse-v1", sensitivity = -0.5 })


---------------------
---- KEYBINDINGS ----
---------------------

local mainMod = "SUPER"
local function exec(cmd) return hl.dsp.exec_cmd(cmd) end

hl.bind(mainMod .. " + Q", exec(terminal))
hl.bind(mainMod .. " + C", hl.dsp.window.close())
hl.bind(mainMod .. " + M", exec("command -v hyprshutdown >/dev/null 2>&1 && hyprshutdown || hyprctl dispatch 'hl.dsp.exit()'"))
hl.bind(mainMod .. " + E", exec(fileManager))
hl.bind(mainMod .. " + V", hl.dsp.window.float({ action = "toggle" }))
hl.bind(mainMod .. " + R", exec(menu))
hl.bind(mainMod .. " + P", hl.dsp.window.pseudo())
hl.bind(mainMod .. " + J", hl.dsp.layout("togglesplit"))

-- Focus: Super+arrows. Move window: Super+Shift+arrows
for _, dir in ipairs({ "left", "right", "up", "down" }) do
    hl.bind(mainMod .. " + " .. dir,             hl.dsp.focus({ direction = dir }))
    hl.bind(mainMod .. " + SHIFT + " .. dir,     hl.dsp.window.move({ direction = dir }))
end

-- Workspaces 1-10, linked across monitors (see ws.sh)
for i = 1, 10 do
    local key = i % 10
    hl.bind(mainMod .. " + " .. key,         exec(hypr .. "/ws.sh go " .. i))
    hl.bind(mainMod .. " + SHIFT + " .. key, exec(hypr .. "/ws.sh move " .. i))
end

-- Special workspace (scratchpad)
hl.bind(mainMod .. " + S",         hl.dsp.workspace.toggle_special("magic"))
hl.bind(mainMod .. " + SHIFT + S", hl.dsp.window.move({ workspace = "special:magic" }))

-- Scroll through workspaces
hl.bind(mainMod .. " + mouse_down", exec(hypr .. "/ws.sh next"))
hl.bind(mainMod .. " + mouse_up",   exec(hypr .. "/ws.sh prev"))

-- Move/resize windows with mouse
hl.bind(mainMod .. " + mouse:272", hl.dsp.window.drag(),   { mouse = true })
hl.bind(mainMod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })

-- Volume / brightness keys (work on the lock screen, repeat when held)
local held = { locked = true, repeating = true }
hl.bind("XF86AudioRaiseVolume",  exec("wpctl set-mute @DEFAULT_AUDIO_SINK@ 0 && wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+"), held)
hl.bind("XF86AudioLowerVolume",  exec("wpctl set-mute @DEFAULT_AUDIO_SINK@ 0 && wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"),      held)
hl.bind("XF86AudioMute",         exec("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"),   held)
hl.bind("XF86AudioMicMute",      exec("wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle"), held)
hl.bind("XF86MonBrightnessUp",   exec("brightnessctl -e4 -n2 set 5%+"), held)
hl.bind("XF86MonBrightnessDown", exec("brightnessctl -e4 -n2 set 5%-"), held)

-- Media keys (playerctl)
hl.bind("XF86AudioNext",  exec("playerctl next"),       { locked = true })
hl.bind("XF86AudioPause", exec("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioPlay",  exec("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioPrev",  exec("playerctl previous"),   { locked = true })

-- Lock screen: Super+L
hl.bind(mainMod .. " + L", exec("loginctl lock-session"))

-- Capture: Print = menu (screenshot / record), Shift+Print = whole screen -> ~/Pictures
hl.bind("Print",         exec(hypr .. "/capture.sh"))
hl.bind("SHIFT + Print", exec("mkdir -p ~/Pictures && grim ~/Pictures/screenshot-$(date +%F_%H-%M-%S).png"))

-- Fullscreen: Super+F. Maximize (keeps the bar): Super+Shift+F
hl.bind(mainMod .. " + F",         hl.dsp.window.fullscreen({ mode = "fullscreen" }))
hl.bind(mainMod .. " + SHIFT + F", hl.dsp.window.fullscreen({ mode = "maximized" }))

-- Laptop lid: reload the config (which re-reads the lid state above), then
-- tidy up the cursor and, when opening, give the laptop screen its workspace.
local function on_lid(opening)
    return function()
        hl.dispatch(hl.dsp.reload_config())
        hl.exec_cmd(hypr .. "/cursor-reset.sh 1")
        if opening then
            hl.exec_cmd("sleep 0.5 && " .. hypr .. "/ws.sh sync")
        end
    end
end
hl.bind("switch:on:Lid Switch",  on_lid(false), { locked = true })
hl.bind("switch:off:Lid Switch", on_lid(true),  { locked = true })


--------------------------------
---- WINDOWS AND WORKSPACES ----
--------------------------------

hl.window_rule({
    -- Ignore maximize requests from all apps
    name  = "suppress-maximize-events",
    match = { class = ".*" },
    suppress_event = "maximize",
})

hl.window_rule({
    -- Fix some dragging issues with XWayland
    name  = "fix-xwayland-drags",
    match = {
        class      = "^$",
        title      = "^$",
        xwayland   = true,
        float      = true,
        fullscreen = false,
        pin        = false,
    },
    no_focus = true,
})

hl.window_rule({
    name  = "move-hyprland-run",
    match = { class = "hyprland-run" },
    move  = "20 monitor_h-120",
    float = true,
})


-------------------------------
---- PER-MACHINE OVERRIDES ----
-------------------------------

-- local.lua (gitignored) holds settings for this machine only: keyboard
-- layout, monitors, scaling... Loaded last so it wins. Optional: skipped if
-- missing, so a fresh clone works without it.
local localCfg = hypr .. "/local.lua"
local f = io.open(localCfg, "r")
if f then
    f:close()
    dofile(localCfg)
end
