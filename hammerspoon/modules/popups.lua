local M = {}

local state = require('state')
local cache = require('cache')
local util  = require('util')


--------------------------------------------------------------------------------
-- Cycle menu corner positions.
--
-- Calls:
--   util.toggle_popups()
--
-- State changes:
--   state.wk.corner
--------------------------------------------------------------------------------
function M.cycle_corner_pos()
    return function(done)
        done = done or function() end

        local corners = {
            'bottom_right',
            'top_right',
            'bottom_left',
            'top_left',
        }

        local curr_corner = state.wk.corner
        local curr_idx    = 1

        -- Find the index of the current corner
        for i, v in ipairs(corners) do
            if v == curr_corner then
                curr_idx = i

                break
            end
        end

        -- Calculate the next index, wrapping around using modulo arithmetic
        local new_idx    = (curr_idx % #corners) + 1
        local new_corner = corners[new_idx]

        state.wk.corner = new_corner

        util.toggle_popups('wk', 'off', 'on')

        done()
    end
end


--------------------------------------------------------------------------------
-- Cycle menu layout (vertical/horizontal stacking).
--
-- Calls:
--   util.toggle_popups()
--
-- State changes:
--
--------------------------------------------------------------------------------
function M.cycle_stacking()
    return function(done)
        done = done or function() end

        local stack     = state.wk.stack
        local new_stack = (stack == 'vertical') and 'horizontal' or 'vertical'

        state.wk.stack = new_stack

        util.toggle_popups('wk', 'off', 'on')

        done()
    end
end


--------------------------------------------------------------------------------
-- Set poppup opacity.
--
-- Parameters:
--   direction (string):  'up' or 'down'
--
-- State changes:
--   state.wk.opacity
--------------------------------------------------------------------------------
function M.opacity(direction)
    assert(
        direction == 'up' or direction == 'down',
        "direction must be 'up' or 'down'"
    )

    return function(done)
        done = done or function() end

        local opacity  = state.wk.opacity
        local win      = state.windows.curr_win
        local app_name = win:application():name()

        local step = 0.1

        if direction == 'up' then
            opacity = math.min(opacity + step, 1.0)
        elseif direction == 'down' then
            opacity = math.max(opacity - step, 0.1)
        end

        -- App specific popup (if supported)
        if cache.assets[app_name] then
            cache.assets[app_name].popup:alpha(opacity)
        end

        -- Which key popup
        cache.assets.wk.popup:alpha(opacity)

        state.wk.opacity = opacity

        done()
    end
end

return M
