local M = {}

-- Commented out entries are populated on init

-- tap_active        = false,
-- opacity           = 1,
-- stack             = 'horizontal',

M.mouse = {
    corner            = 'bottom_right',
    active_directions = {},
    held_actions      = {},
    move_actions      = setmetatable({}, { __mode = 'k' }),
    movement_timer    = nil,
}

M.wk = {
    tap_active = false,
    corner     = 'bottom_right',
    stack      = 'horizontal',
    opacity    = 1,
}

M.screens = {
    -- [screen:id()] = {
    --     frame      = {},
    --     overlay    = {},
    --     brightness = (1..100),
    --     divider    = .50,  (0.20 .. 0.80)
    --     layout = {
    --         maximized = (win|false),
    --         left      = (win|false),
    --         right     = (win|false),
    --     }
    -- },
    -- ...
}

M.apps = {
    -- list = { ... },
    -- [application:name()] = {
    --     idx  = 1,
    --     wins = { ... },
    -- },
    -- ...
}

M.windows = {
    -- idx      = 1,
    -- border   = obj,
    -- curr_win = win,
    -- wins     = { ... },
}

return M
