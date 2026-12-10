-- Hyprland (0.57+, Lua config). The keys follow the common keymap
-- (keymap/keymap.json, KEYMAP.md at the repo root): change them there first.
-- Reference: https://wiki.hypr.land and /usr/share/hypr/stubs (autocompletion).

local mod      = "SUPER"
local terminal = "alacritty"              -- its shell attaches to tmux
local plain    = "alacritty -e zsh"       -- same terminal, no tmux
local tui      = "alacritty --class tui -e "  -- small terminal apps, floating

-- Colors: Catppuccin Mocha, like waybar, rofi and swaync.
local mauve   = "rgba(cba6f7ff)"
local surface = "rgba(45475aff)"

---------------------------------------------------------------- monitors

hl.monitor({ output = "", mode = "preferred", position = "auto", scale = "auto" })

---------------------------------------------------------------- look
-- The same as Forge on Fedora: thin border, small corners, no gaps.

hl.config({
    general = {
        gaps_in     = 0,
        gaps_out    = 0,
        border_size = 1,
        col = { active_border = mauve, inactive_border = surface },
        layout      = "dwindle",
    },
    decoration = {
        rounding = 4,
        shadow   = { enabled = false },
        blur     = { enabled = false },
    },
    animations = { enabled = true },
    dwindle = {
        preserve_split = true,   -- Mod+e flips a split and it stays flipped
    },
    group = {
        groupbar = { font_size = 11, gradients = false,
                     col = { active = mauve, inactive = surface } },
        col = { border_active = mauve, border_inactive = surface },
    },
    misc = {
        force_default_wallpaper = 0,
        disable_hyprland_logo   = true,
        disable_splash_rendering = true,
        focus_on_activate       = true,
    },
    binds = {
        movefocus_cycles_groupfirst = true,  -- Mod+h/l walk through tabs first
    },
    cursor = {
        no_warps = true,
    },
})

-- Short animations: speed first.
hl.curve("quick", { type = "bezier", points = { {0.15, 0}, {0.1, 1} } })
hl.animation({ leaf = "global",     enabled = true, speed = 2,   bezier = "quick" })
hl.animation({ leaf = "windows",    enabled = true, speed = 2,   bezier = "quick", style = "popin 90%" })
hl.animation({ leaf = "workspaces", enabled = true, speed = 1.5, bezier = "quick", style = "fade" })

---------------------------------------------------------------- input
-- The same keyboard as Fedora: Spanish first, US second (Mod+t switches),
-- Caps Lock and Escape swapped, Right Alt for third-level symbols, Right Ctrl
-- as Compose. Binds use the keys of the first layout.

hl.config({
    input = {
        kb_layout  = "es,us",
        kb_options = "caps:swapescape,lv3:ralt_switch,compose:rctrl",
        repeat_rate  = 40,
        repeat_delay = 250,
        follow_mouse = 1,
        touchpad = { natural_scroll = true, disable_while_typing = true },
    },
})

hl.gesture({ fingers = 3, direction = "horizontal", action = "workspace" })

---------------------------------------------------------------- autostart

hl.on("hyprland.start", function()
    hl.exec_cmd("waybar")
    -- swaync through systemd: a notification sent during login would otherwise
    -- D-Bus-start a second copy that fails over and over.
    hl.exec_cmd("systemctl --user start swaync")
    hl.exec_cmd("swayosd-server")                    -- volume / brightness pop-up
    hl.exec_cmd("hyprpaper")
    hl.exec_cmd("systemctl --user start hyprpolkitagent")
    hl.exec_cmd("wl-paste --watch cliphist store")   -- Mod+Shift+v history
    hl.exec_cmd("nm-applet --indicator")
end)

---------------------------------------------------------------- windows

for key, dir in pairs({ h = "left", j = "down", k = "up", l = "right" }) do
    hl.bind(mod .. " + " .. key,             hl.dsp.focus({ direction = dir }))
    hl.bind(mod .. " + SHIFT + " .. key,     hl.dsp.window.move({ direction = dir }))
end

hl.bind(mod .. " + x",             hl.dsp.window.close())
hl.bind(mod .. " + f",             hl.dsp.window.fullscreen({ mode = "fullscreen", action = "toggle" }))
hl.bind(mod .. " + SHIFT + space", hl.dsp.window.float({ action = "toggle" }))
hl.bind(mod .. " + e",             hl.dsp.layout("togglesplit"))
hl.bind(mod .. " + w",             hl.dsp.group.toggle())          -- tabs
hl.bind(mod .. " + SHIFT + minus", hl.dsp.workspace.toggle_special("scratchpad"))

hl.bind(mod .. " + mouse:272", hl.dsp.window.drag(),   { mouse = true })
hl.bind(mod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })

-- Mod+r: resize mode. h/l narrower/wider, j/k taller/shorter, Esc leaves.
hl.bind(mod .. " + r", hl.dsp.submap("resize"))
hl.define_submap("resize", function()
    local step = 40
    hl.bind("h", hl.dsp.window.resize({ x = -step, y = 0, relative = true }), { repeating = true })
    hl.bind("l", hl.dsp.window.resize({ x =  step, y = 0, relative = true }), { repeating = true })
    hl.bind("j", hl.dsp.window.resize({ x = 0, y =  step, relative = true }), { repeating = true })
    hl.bind("k", hl.dsp.window.resize({ x = 0, y = -step, relative = true }), { repeating = true })
    hl.bind("Escape", hl.dsp.submap("reset"))
    hl.bind("Return", hl.dsp.submap("reset"))
end)

---------------------------------------------------------------- workspaces
-- u i o p 7 8 9 0 = workspaces 1-8; with Shift the window goes there too.

local ws_keys = { "u", "i", "o", "p", "7", "8", "9", "0" }
for i, key in ipairs(ws_keys) do
    hl.bind(mod .. " + " .. key,         hl.dsp.focus({ workspace = i }))
    hl.bind(mod .. " + SHIFT + " .. key, hl.dsp.window.move({ workspace = i }))
end

hl.bind(mod .. " + Tab",          hl.dsp.focus({ workspace = "previous" }))
hl.bind(mod .. " + CTRL + h",     hl.dsp.focus({ workspace = "e-1" }))
hl.bind(mod .. " + CTRL + l",     hl.dsp.focus({ workspace = "e+1" }))
hl.bind(mod .. " + comma",        hl.dsp.focus({ monitor = "-1" }))
hl.bind(mod .. " + period",       hl.dsp.focus({ monitor = "+1" }))
hl.bind(mod .. " + SHIFT + Tab",  hl.dsp.window.move({ monitor = "+1" }))
hl.bind(mod .. " + mouse_down",   hl.dsp.focus({ workspace = "e+1" }))
hl.bind(mod .. " + mouse_up",     hl.dsp.focus({ workspace = "e-1" }))

---------------------------------------------------------------- apps

hl.bind(mod .. " + a",              hl.dsp.exec_cmd(terminal))
hl.bind(mod .. " + Return",         hl.dsp.exec_cmd(terminal))
hl.bind(mod .. " + SHIFT + t",      hl.dsp.exec_cmd(plain))
hl.bind(mod .. " + b",              hl.dsp.exec_cmd("firefox"))
hl.bind(mod .. " + d",              hl.dsp.exec_cmd("brave"))
hl.bind(mod .. " + z",              hl.dsp.exec_cmd("zen"))
hl.bind(mod .. " + g",              hl.dsp.exec_cmd("alacritty -e yazi " .. os.getenv("HOME")))
hl.bind(mod .. " + space",          hl.dsp.exec_cmd("rofi -show drun"))
hl.bind(mod .. " + y",              hl.dsp.exec_cmd("rofi -show window"))
hl.bind("CTRL + SHIFT + Escape",    hl.dsp.exec_cmd(tui .. "btop"))

---------------------------------------------------------------- system

hl.bind(mod .. " + s",              hl.dsp.exec_cmd("swaync-client -t -sw"))   -- quick settings panel
hl.bind(mod .. " + SHIFT + s",      hl.dsp.exec_cmd("rofi-settings"))          -- every setting, from the keyboard
hl.bind(mod .. " + v",              hl.dsp.exec_cmd("swaync-client -t -sw"))   -- same panel, notifications below
hl.bind(mod .. " + SHIFT + v",      hl.dsp.exec_cmd("cliphist list | rofi -dmenu -p clipboard | cliphist decode | wl-copy"))
hl.bind(mod .. " + n",              hl.dsp.exec_cmd("swaync-client --action-default -sw"))  -- open the last notification
hl.bind(mod .. " + SHIFT + n",      hl.dsp.exec_cmd("swaync-client -d -sw"))   -- do not disturb
hl.bind(mod .. " + c",              hl.dsp.exec_cmd("grim -g \"$(slurp)\" - | wl-copy"))
hl.bind(mod .. " + SHIFT + c",      hl.dsp.exec_cmd("grim -g \"$(slurp)\" - | satty -f - --copy-command wl-copy"))
hl.bind("Print",                    hl.dsp.exec_cmd("grim - | satty -f - --copy-command wl-copy"))
hl.bind(mod .. " + minus",          hl.dsp.exec_cmd("pkill -SIGUSR1 waybar"))  -- hide / show the bar
hl.bind(mod .. " + t",              hl.dsp.exec_cmd("hyprctl switchxkblayout all next"))
hl.bind(mod .. " + SHIFT + d",      hl.dsp.exec_cmd("nwg-displays"))
hl.bind(mod .. " + SHIFT + apostrophe", hl.dsp.exec_cmd("xdg-open " .. os.getenv("HOME") .. "/dotfiles/keymap/keymap.html"))

-- Mod+Shift+e: session mode. q shut down, w restart, e log out, l lock,
-- r reload this config, Esc cancel.
hl.bind(mod .. " + SHIFT + e", hl.dsp.submap("session"))
hl.define_submap("session", function()
    local function leave_and(cmd)
        return function()
            hl.dispatch(hl.dsp.submap("reset"))
            hl.dispatch(hl.dsp.exec_cmd(cmd))
        end
    end
    hl.bind("q", leave_and("systemctl poweroff"))
    hl.bind("w", leave_and("systemctl reboot"))
    hl.bind("e", function() hl.dispatch(hl.dsp.exit()) end)
    hl.bind("l", leave_and("hyprlock"))
    hl.bind("r", function()
        hl.dispatch(hl.dsp.submap("reset"))
        hl.dispatch(hl.dsp.reload_config())
    end)
    hl.bind("Escape", hl.dsp.submap("reset"))
end)

---------------------------------------------------------------- hardware keys

local function key(sym, cmd, opts) hl.bind(sym, hl.dsp.exec_cmd(cmd), opts) end
local held = { locked = true, repeating = true }
-- swayosd shows a small pop-up with the new level.
key("XF86AudioRaiseVolume",  "swayosd-client --output-volume raise --max-volume 100", held)
key("XF86AudioLowerVolume",  "swayosd-client --output-volume lower",       held)
key("XF86AudioMute",         "swayosd-client --output-volume mute-toggle", { locked = true })
key("XF86AudioMicMute",      "swayosd-client --input-volume mute-toggle",  { locked = true })
key("XF86MonBrightnessUp",   "swayosd-client --brightness raise",          held)
key("XF86MonBrightnessDown", "swayosd-client --brightness lower",          held)
key("XF86AudioPlay",         "playerctl play-pause", { locked = true })
key("XF86AudioPause",        "playerctl play-pause", { locked = true })
key("XF86AudioNext",         "playerctl next",       { locked = true })
key("XF86AudioPrev",         "playerctl previous",   { locked = true })

---------------------------------------------------------------- rules

-- Small terminal apps (btop, settings TUIs) float in the middle.
hl.window_rule({ name = "tui-float", match = { class = "^tui$" },
                 float = true, size = "1100 700", center = true })
hl.window_rule({ name = "float-dialogs",
                 match = { class = "^(nwg-displays|nwg-look|org.pulseaudio.pavucontrol|nm-connection-editor)$" },
                 float = true })
-- From the official example: no maximize requests, and XWayland drag fixes.
hl.window_rule({ name = "suppress-maximize-events", match = { class = ".*" },
                 suppress_event = "maximize" })
hl.window_rule({ name = "fix-xwayland-drags",
                 match = { class = "^$", title = "^$", xwayland = true, float = true,
                           fullscreen = false, pin = false },
                 no_focus = true })
