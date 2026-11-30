local M = {}

-- Commented out entries are populated on init

M.grid = {
    main_displayed = false,
    sub_displayed  = false,
}

M.mouse = {
    tap_active        = false,
    corner            = 'bottom_right',
    -- stack             = 'horizontal',
    opacity           = 1,
    active_directions = {},
    consumed          = {},
    move_actions      = setmetatable({}, { __mode = 'k' })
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
