local M = {}

local state = require('state')
local cache = require('cache')


-- Get popups width and height.
--
-- Parameters:
--   popups   (table):   hs.canvas objects
--   spacing  (number):  Number of pixels to use as spacing
--   stacking (string):  'horizontal' or 'vertical'
--
-- Returns:
--   (table): Width and height of each popup
--------------------------------------------------------------------------------
local function get_popup_w_h(popups, spacing, stacking)
    local width  = 0
    local height = 0

    for i, v in ipairs(popups) do
        if stacking == 'vertical' then
            width  = math.max(width, v.frame.w)
            height = height + v.frame.h

            if i < #popups then
                height = height + spacing
            end
        elseif stacking == 'horizontal' then
            width  = width + v.frame.w
            height = math.max(height, v.frame.h)

            if i < #popups then
                width = width + spacing
            end
        end
    end

    return {
        w = width,
        h = height
    }
end


-- Get popups x and y coords.
--
-- Parameters:
--   popups   (table):   hs.canvas objects
--   spacing  (number):  Number of pixels to use as spacing
--   stacking (string):  'horizontal' or 'vertical'
--
-- Returns:
--   coords (table):  x and y coordinates of each popup
--------------------------------------------------------------------------------
local function get_popup_x_y(popups, spacing, stacking)
    local x = 0
    local y = 0

    local coords = {}

    for i, v in ipairs(popups) do
        if stacking == 'horizontal' then
            coords[i] = {
                x = x,
                y = 0,
            }

            x = x + v.frame.w + spacing

        elseif stacking == 'vertical' then
            coords[i] = {
                x = 0,
                y = y,
            }

            y = y + v.frame.h + spacing
        end
    end

    return coords
end


-- Get popup anchor position.
--
-- Parameters:
--   frame  (table):   hs.window:frame()
--   width  (number):  Width of the canvas object
--   height (number):  Height of the canvas object
--
-- Returns:
--   anchor (table):  Width and height of each popup
--------------------------------------------------------------------------------
local function get_popup_anchor(frame, width, height)
    local corner = state.wk.corner

    local padding = 25

    local anchor = {}

    if corner == 'top_left' then
        anchor.x = frame.x + padding
        anchor.y = frame.y + padding
    elseif corner == 'top_right' then
        anchor.x = frame.x + frame.w - width - padding
        anchor.y = frame.y + padding
    elseif corner == 'bottom_left' then
        anchor.x = frame.x + padding
        anchor.y = frame.y + frame.h - height - padding
    elseif corner == 'bottom_right' then
        anchor.x = frame.x + frame.w - width - padding
        anchor.y = frame.y + frame.h - height - padding
    end

    return anchor
end


-- Calculate popup coordinates relative to the focused window.
--
-- Parameters:
--   popups   (table):   Popups containing frame dimensions
--   spacing  (number):  Space between adjacent popups
--   stacking (string):  'horizontal' or 'vertical'
--
-- Calls:
--   get_popup_w_h()
--   get_popup_x_y()
--   get_popup_anchor()
--
-- Returns:
--   coords (table):  x and y coordinates for each popup
--------------------------------------------------------------------------------
local function get_popup_coords(win, popups)
    local stack        = state.wk.stack
    local screen_frame = state.screens[win:screen():id()].frame

    local spacing = 25

    local coords = {}

    local dimensions = get_popup_w_h(popups, spacing, stack)

    -- Arrange popups side by side if stack height exceeds the screen height
    if dimensions.h > screen_frame.h then
        dimensions = get_popup_w_h(popups, spacing, 'horizontal')
        coords     = get_popup_x_y(popups, spacing, 'horizontal')
    else
        coords = get_popup_x_y(popups, spacing, stack)
    end

    local anchor = get_popup_anchor(win:frame(), dimensions.w, dimensions.h)

    for _, v in ipairs(coords) do
        v.x = v.x + anchor.x
        v.y = v.y + anchor.y
    end

    return coords
end


--------------------------------------------------------------------------------
-- Toggle popup visibility.
--
-- Parameters:
--   (table):  Contains strings, either 'on' or 'off'
--
-- Calls:
--   get_popup_coords()
--------------------------------------------------------------------------------
function M.toggle_popups(target, ... )
    for _, v in ipairs({ ... }) do
        if v == 'on' then
            local win = state.windows.curr_win

            local popups = {}

            popups[#popups+1] = cache.assets[target]

            -- If toggling which key show app specific popup
            if target == 'wk' then
                local app_name = win:application():name()

                if cache.assets[app_name] then
                    popups[#popups+1] = cache.assets[app_name]
                end
            end

            local coords = get_popup_coords(win, popups)

            for j, w in ipairs(popups) do
                w.popup:topLeft(coords[j])
                w.popup:alpha(state[target].opacity)
                w.popup:show(0.15)
            end

        elseif v == 'off' then
            for _, w in pairs(cache.assets) do
                if w.popup:isShowing() then
                    w.popup:hide()
                end
            end
        end
    end
end


--------------------------------------------------------------------------------
-- Toggle border visibility.
--
-- Parameters:
--   (table):  Contains strings, either 'on' or 'off'
--
-- State changes:
--   windows.border
--------------------------------------------------------------------------------
function M.toggle_border( ... )
    for _, v in ipairs({ ... }) do
        local win    = state.windows.curr_win
        local border = state.windows.border

        if v == 'on' then
            -- Create border if it doesn't already exist
            if not border then
                border = hs.canvas.new(win:frame())

                border:appendElements({
                    type        = 'rectangle',
                    action      = 'stroke',
                    strokeColor = { white = 1, alpha = 1 },
                    strokeWidth = 3,
                })

                border:level(hs.canvas.windowLevels.overlay)
                border:behavior(hs.canvas.windowBehaviors.canJoinAllSpaces)

                state.windows.border = border
            else
                border:frame(win:frame())
            end

            border:show()

        elseif v == 'off' then
            border:hide()
        end
    end
end


--------------------------------------------------------------------------------
-- Toggle event tap.
--
-- Parameters:
--   target (string):  Either 'wk' or 'mouse'
--   (string):         Either 'on' or 'off'
--
-- State changes:
--   state.wk.tap_active
--------------------------------------------------------------------------------
function M.toggle_tap(target, ... )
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


--------------------------------------------------------------------------------
-- Check if tables have been initialized.
--
-- Parameters:
--   (table):  Either with or without entries
--
-- Returns:
--   true (bool):   Table is not empty (has entries)
--   false (bool):  Table is empty (has no entries)
--------------------------------------------------------------------------------
function M.tbl(obj)
    if type(obj) == 'table' and next(obj) ~= nil then
        return true
    end
end

return M
