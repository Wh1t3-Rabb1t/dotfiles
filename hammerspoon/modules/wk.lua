local M = {}

local state = require('state')
local cache = require('cache')
local util  = require('util')


-- Locals.
--------------------------------------------------------------------------------
local _mouse             = state.mouse
local _active_directions = _mouse.active_directions
local _held_actions      = _mouse.held_actions
local _movement_timer    = _mouse.movement_timer


-- Toggle event tap.
--
-- Parameters:
--   target (string):  Either 'wk' or 'mouse'
--   (string):         Either 'on' or 'off'
--
-- State changes:
--   state.wk.tap_active
--------------------------------------------------------------------------------
local function toggle_tap(target, ... )
    for _, v in ipairs({ ... }) do
        if v == 'on' then
            state[target].tap_active = true
            cache.taps[target]:start()
        elseif v == 'off' then
            state[target].tap_active = false
            cache.taps[target]:stop()
        end
    end
end


-- Regenerate cache assets (screen, app, and window data).
--
-- Calls:
--   util.toggle_border()
--   screens.init()
--   apps.init()
--   windows.init()
--   util.toggle_popups()
--------------------------------------------------------------------------------
local function refresh_cache()
    local start_win = state.windows.curr_win

    -- Border is toggled back on during windows.init()
    util.toggle_border('off')

    require('screens').init()
    require('apps').init()
    require('windows').init()

    if start_win ~= state.windows.curr_win then
        util.toggle_popups('wk', 'off', 'on')
    end
end


--------------------------------------------------------------------------------
-- Invoke keystrokes as if typed (while bypassing active eventtap).
--
-- Parameters:
--   mods (table):   Modifier strings i.e. 'cmd'
--   key  (string):  Key strings i.e. 't', 'space'
--
-- Calls:
--   toggle_tap()
--   refresh_cache()
--------------------------------------------------------------------------------
function M.send_keys(mods, key, reload)
    return function(done)
        done = done or function() end

        toggle_tap('wk', 'off')

        hs.eventtap.keyStroke(mods, key, 0)

        toggle_tap('wk', 'on')

        if reload and reload == 'reload' then
            refresh_cache()
        end

        done()
    end
end


--------------------------------------------------------------------------------
-- Temporarily bind 'enter' to relaunch menu, 'escape' to cancel auto relaunch.
--
-- Calls:
--   util.toggle_popups()
--   toggle_tap()
--   end_insert_mode()
--   M.launch()
--------------------------------------------------------------------------------
function M.insert()
    return function(done)
        done = done or function() end

        util.toggle_popups('wk', 'off')
        toggle_tap('wk', 'off')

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
--   toggle_tap()
--------------------------------------------------------------------------------
function M.quit()
    return function(done)
        done = done or function() end

        util.toggle_popups('wk', 'off')
        util.toggle_border('off')
        toggle_tap('wk', 'off')

        if _movement_timer and _movement_timer:running() then
            _movement_timer:stop()
        end

        for i in pairs(_active_directions) do
            _active_directions[i] = nil
        end

        for i in pairs(_held_actions) do
            _held_actions[i] = nil
        end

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
--   toggle_tap()
--------------------------------------------------------------------------------
function M.launch()
    if state.wk.tap_active then
        return
    end

    require('screens').init()
    require('apps').init()
    require('windows').init()
    require('grid').init()

    -- Init runtime_assets if not already existing
    if not cache.initialized then
        require('runtime_assets').init()
    end

    util.toggle_popups('wk', 'on')
    toggle_tap('wk', 'on')
end

return M
