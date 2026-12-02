hl.config({
    general = {
        gaps_in = 6,
        gaps_out = 12,
        border_size = 2,

        col = {
            active_border = {
                colors = {
                    "rgba(ef4444ff)",
                    "rgba(7f1d1dff)"
                },
                angle = 45
            },
            inactive_border = "rgba(27272fff)"
        },

        resize_on_border = true
    },

    decoration = {
        rounding = 12,
        rounding_power = 3,

        active_opacity = 1.0,
        inactive_opacity = 0.97,
        fullscreen_opacity = 1.0,

        shadow = {
            enabled = true,
            range = 18,
            render_power = 3,
            color = "rgba(000000aa)"
        },

        blur = {
            enabled = true,
            size = 5,
            passes = 2,
            vibrancy = 0.15
        }
    },

    animations = {
        enabled = true
    }
})

hl.curve("crimsonSmooth", {
    type = "bezier",
    points = {
        {0.16, 1},
        {0.3, 1}
    }
})

hl.curve("crimsonTransition", {
    type = "bezier",
    points = {
        {0.65, 0},
        {0.35, 1}
    }
})

hl.animation({
    leaf = "windowsIn",
    enabled = true,
    speed = 4,
    bezier = "crimsonSmooth",
    style = "popin 85%"
})

hl.animation({
    leaf = "windowsOut",
    enabled = true,
    speed = 3,
    bezier = "crimsonSmooth",
    style = "popin 90%"
})

hl.animation({
    leaf = "windowsMove",
    enabled = true,
    speed = 4,
    bezier = "crimsonSmooth"
})

hl.animation({
    leaf = "workspacesIn",
    enabled = true,
    speed = 5,
    bezier = "crimsonTransition",
    style = "slidefade 25%"
})

hl.animation({
    leaf = "workspacesOut",
    enabled = true,
    speed = 5,
    bezier = "crimsonTransition",
    style = "slidefade 25%"
})

hl.animation({
    leaf = "border",
    enabled = true,
    speed = 4,
    bezier = "crimsonSmooth"
})

