local M = {}

local state = require('state')
local cache = require('cache')
local util  = require('util')


--------------------------------------------------------------------------------
-- Temporarily bind 'enter' to relaunch menu, 'escape' to cancel auto relaunch.
--
-- Calls:
--   util.toggle_popups()
--   util.toggle_tap()
--   end_insert_mode()
--   M.launch()
--------------------------------------------------------------------------------
function M.insert()
    return function(done)
        done = done or function() end

        util.toggle_popups('wk', 'off')
        util.toggle_tap('wk', 'off')

        local frame = state.windows.curr_win:frame()
        local popup = cache.assets.insert.popup

        local function end_insert_mode(hotkeys, active_popup)
            for _, v in ipairs(hotkeys) do
                v:disable()
            end

            active_popup:hide()
        end

        local pos = {
            x = frame.x + 10,
            y = frame.y + 10,
        }

        popup:topLeft(pos)
        popup:alpha(state.wk.opacity)
        popup:show(0.15)

        local hotkeys = {}

        -- Send 'enter' key and re-launch wk
        hotkeys[1] = hs.hotkey.bind({}, 'return', function()
            end_insert_mode(hotkeys, popup)
            hs.eventtap.keyStroke({}, 'return')
            M.launch()
        end)

        -- Send 'escape' key and cancel re-launching wk
        hotkeys[2] = hs.hotkey.bind({}, 'escape', function()
            end_insert_mode(hotkeys, popup)
        end)

        done()
    end
end


--------------------------------------------------------------------------------
-- Quit wk.
--
-- Calls:
--   util.toggle_popups()
--   util.toggle_border()
--   util.toggle_tap()
--------------------------------------------------------------------------------
function M.quit()
    return function(done)
        done = done or function() end

        util.toggle_popups('wk', 'off')
        util.toggle_border('off')
        util.toggle_tap('wk', 'off')

        done()
    end
end


--------------------------------------------------------------------------------
-- Launch which key.
--
-- Calls:
--   screens.init()
--   apps.init()
--   windows.init()
--   runtime_assets.init()
--   util.toggle_popups()
--   util.toggle_tap()
--------------------------------------------------------------------------------
function M.launch()
    if state.wk.tap_active then
        return
    end

    require('screens').init()
    require('apps').init()
    require('windows').init()

    -- Init runtime_assets if not already existing
    if not cache.initialized then
        require('runtime_assets').init()
    end

    util.toggle_popups('wk', 'on')
    util.toggle_tap('wk', 'on')
end

return M
