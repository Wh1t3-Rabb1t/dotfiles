local M = {}

M.mouse = {
    follow_window_focus = true,
}

M.disallowed_apps = {
    ['Hammerspoon'] = true,
}

M.grid = {
    text = {
        font          = 'Courier',
        font_size     = 30,
        min_font_size = 14,
        box_size      = 60,
        offset_y      = 8,
    },

    lines = {
        stroke  = 2,
        color   = { white = 1, alpha = 0.5 },
        visible = false,
    },

    rings = {
        radius         = 24,
        stroke         = 2,
        color          = { red = 1, green = 0, blue = 0, alpha = 1 },
        visible        = false,
        jump_animation = true,
    },

    -- Grid jump invocation key bindings
    letters = {
        top_left    = 'w', top_center    = 'e', top_right    = 'r',
        center_left = 's', center        = 'd', center_right = 'f',
        bottom_left = 'x', bottom_center = 'c', bottom_right = 'v',
    }
}

return M
