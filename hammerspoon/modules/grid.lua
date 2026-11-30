local M = {}

local state = require('state')
local conf  = require('config').grid

-- Position coordinates
local Positions = {
    { key = conf.topLeft,      x = 1 / 6, y = 1 / 6 },
    { key = conf.topCenter,    x = 1 / 2, y = 1 / 6 },
    { key = conf.topRight,     x = 5 / 6, y = 1 / 6 },
    { key = conf.centerLeft,   x = 1 / 6, y = 1 / 2 },
    { key = conf.center,       x = 1 / 2, y = 1 / 2 },
    { key = conf.centerRight,  x = 5 / 6, y = 1 / 2 },
    { key = conf.bottomLeft,   x = 1 / 6, y = 5 / 6 },
    { key = conf.bottomCenter, x = 1 / 2, y = 5 / 6 },
    { key = conf.bottomRight,  x = 5 / 6, y = 5 / 6 },
}

local positions_by_key = {
    [Positions[1].key] = Positions[1],
    [Positions[2].key] = Positions[2],
    [Positions[3].key] = Positions[3],
    [Positions[4].key] = Positions[4],
    [Positions[5].key] = Positions[5],
    [Positions[6].key] = Positions[6],
    [Positions[7].key] = Positions[7],
    [Positions[8].key] = Positions[8],
    [Positions[9].key] = Positions[9],
}

-- Look up a position by its assigned key
local position_elements = {}

-- Grid lines
local gridLines = {
    { { x = '33.33%', y = '0%'     }, { x = '33.33%', y = '100%'   } },
    { { x = '66.67%', y = '0%'     }, { x = '66.67%', y = '100%'   } },
    { { x = '0%',     y = '33.33%' }, { x = '100%',   y = '33.33%' } },
    { { x = '0%',     y = '66.67%' }, { x = '100%',   y = '66.67%' } },
}


local canvas
local letter_elements = {}
local ring_elements   = {}

-- Grid state
local grid_frame
local grid_text_size = conf.textSize
local subgrid_active = false

-- Keyboard interception
local keytap
local jump_actions = {}

-- Ring animation
local pulse_canvas
local pulse_timer

local PULSE_DURATION = 0.28
local PULSE_INTERVAL = 1 / 60
local PULSE_SCALE    = 2.5


-- Stop and destroy the current ring animation.
--
-- State changes:
--   pulse_canvas
--   pulse_timer
--------------------------------------------------------------------------------
local function clear_pulse()
    if pulse_timer then
        pulse_timer:stop()
        pulse_timer = nil
    end

    if pulse_canvas then
        pulse_canvas:delete()
        pulse_canvas = nil
    end
end


-- Animate a ring at the selected position.
--
-- Parameters:
--   frame     (table):   Frame used to calculate the selected position
--   position  (table):   Selected grid position
--   text_size (number):  Current grid text size
--
-- Calls:
--   clear_pulse()
--
-- State changes:
--   pulse_canvas
--   pulse_timer
--------------------------------------------------------------------------------
local function animate_ring(frame, position, text_size)
    if not conf.ringVisible then
        return
    end

    clear_pulse()

    local scale        = text_size / conf.textSize
    local start_radius = conf.ringRadius * scale
    local end_radius   = start_radius * PULSE_SCALE

    local padding  = conf.ringStroke + 2
    local diameter = 2 * (end_radius + padding)
    local center   = diameter / 2

    local x = frame.x + position.x * frame.w
    local y = frame.y + position.y * frame.h

    local pulse = hs.canvas.new({
        x = x - center,
        y = y - center,
        w = diameter,
        h = diameter,
    })

    if not pulse then
        return
    end

    pulse_canvas = pulse

    pulse[1] = {
        type        = 'circle',
        action      = 'stroke',
        center      = { x = center, y = center },
        radius      = start_radius,
        strokeWidth = conf.ringStroke,
        strokeColor = conf.ringColor,
    }

    pulse:level(canvas:level())
    pulse:show(0)
    pulse:orderAbove(canvas)

    local start_time = hs.timer.secondsSinceEpoch()

    pulse_timer = hs.timer.doEvery(PULSE_INTERVAL, function()
        if pulse_canvas ~= pulse then
            return
        end

        local progress = math.min(
            (hs.timer.secondsSinceEpoch() - start_time) / PULSE_DURATION,
            1
        )

        -- Ease out the radius expansion
        local eased = 1 - (1 - progress) ^ 3

        pulse[1].radius = start_radius + (end_radius - start_radius) * eased

        -- Fade the overlay until completely invisible
        pulse:alpha(1 - progress)

        if progress >= 1 then
            clear_pulse()
        end
    end)
end


-- Add an element to the canvas table.
--
-- Parameters:
--   element (table):  hs.canvas compatible config table
--
-- Returns:
--   idx (number):  Index of the canvas element
--------------------------------------------------------------------------------
local function add_element(element)
    local idx = canvas:elementCount() + 1

    canvas[idx] = element

    return idx
end


-- Format and create the jump grid canvas.
--
-- Parameters:
--   win_frame (table):  hs.window:frame() object
--
-- Returns:
--   canvas (table):  hs.canvas object
--------------------------------------------------------------------------------
local function create_canvas(win_frame)
    canvas = hs.canvas.new(win_frame)

    -- Grid lines
    if conf.lineVisible then
        for _, coordinates in ipairs(gridLines) do
            add_element({
                type        = 'segments',
                action      = 'stroke',
                coordinates = coordinates,
                strokeWidth = conf.lineStroke,
                strokeColor = conf.lineColor,
            })
        end
    end

    -- Position rings
    if conf.ringVisible then
        for _, v in ipairs(Positions) do
            local idx = add_element({
                type        = 'circle',
                action      = 'stroke',
                radius      = conf.ringRadius,
                strokeWidth = conf.ringStroke,
                strokeColor = conf.ringColor,
                center = {
                    x = string.format('%.2f%%', v.x * 100),
                    y = string.format('%.2f%%', v.y * 100),
                }
            })

            ring_elements[#ring_elements + 1] = idx

            position_elements[v.key]      = position_elements[v.key] or {}
            position_elements[v.key].ring = idx
        end
    end

    -- Position letters
    for _, v in ipairs(Positions) do
        local idx = add_element({
            type          = 'text',
            textAlignment = 'center',
            text          = v.key,
            textSize      = conf.textSize,
            textFont      = conf.font,
            textColor     = { white = 1 },
            frame = {
                x = v.x * win_frame.w - conf.textBoxSize / 2,
                y = v.y * win_frame.h - conf.textBoxSize / 2 + conf.textOffsetY,
                w = conf.textBoxSize,
                h = conf.textBoxSize,
            }
        })

        letter_elements[#letter_elements + 1] = {
            index    = idx,
            position = v,
        }

        position_elements[v.key]        = position_elements[v.key] or {}
        position_elements[v.key].letter = idx
    end

    return canvas
end


-- Render the grid using the current frame and text size.
--
-- State changes:
--   state.grid.main_displayed
--------------------------------------------------------------------------------
local function render_grid()
    local position = positions_by_key[string.lower(conf.center)]
    local visible  = not subgrid_active
    local elements = position_elements[position.key]

    if not elements then
        return
    end

    local action = visible and nil or 'skip'

    -- Set the visibility of a position's ring and letter
    if elements.ring then
        canvas[elements.ring].action = visible and 'stroke' or action
    end
    if elements.letter then
        canvas[elements.letter].action = visible and 'strokeAndFill' or action
    end

    -- Update letter geometry and corresponding ring radius
    canvas:frame(grid_frame)

    local scale         = grid_text_size / conf.textSize
    local text_box_size = conf.textBoxSize * scale

    for _, v in ipairs(letter_elements) do
        canvas[v.index].textSize = grid_text_size

        canvas[v.index].frame = {
            x = v.position.x * grid_frame.w - text_box_size / 2,
            y = v.position.y * grid_frame.h - text_box_size / 2 + conf.textOffsetY * scale,
            w = text_box_size,
            h = text_box_size,
        }
    end

    for _, v in ipairs(ring_elements) do
        canvas[v].radius = conf.ringRadius * scale
    end

    canvas:show(0)

    state.grid.main_displayed = true
end


-- Stop keyboard interception.
--------------------------------------------------------------------------------
local function stop_keytap()
    if keytap and keytap:isEnabled() then
        keytap:stop()
    end
end


-- Hide the grid and reset its local state.
--
-- Calls:
--   stop_keytap()
--
-- State changes:
--   state.grid.main_displayed
--   grid_frame
--   grid_text_size
--   subgrid_active
--------------------------------------------------------------------------------
local function hide_grid()
    stop_keytap()

    if canvas then
        canvas:hide(0)
    end

    state.grid.main_displayed = false

    grid_frame     = nil
    grid_text_size = conf.textSize
    subgrid_active = false
end


-- Display a subgrid inside the selected cell.
--
-- Parameters:
--   position (table):  Selected position
--
-- Calls:
--   render_grid()
--
-- State changes:
--   grid_frame
--   grid_text_size
--   subgrid_active
--------------------------------------------------------------------------------
local function show_subgrid(position)
    local width   = grid_frame.w / 3
    local height  = grid_frame.h / 3
    local centerX = grid_frame.x + (position.x * grid_frame.w)
    local centerY = grid_frame.y + (position.y * grid_frame.h)

    grid_frame = {
        x = centerX - width / 2,
        y = centerY - height / 2,
        w = width,
        h = height,
    }

    grid_text_size = math.max(
        grid_text_size / 3,
        conf.minTextSize
    )

    subgrid_active = true

    -- Display the sub grid
    render_grid()
end


-- Create the action associated with a jump key.
--
-- Parameters:
--   position (table):  Position associated with the key
--
-- Notes:
--   First selection moves the mouse and displays a subgrid
--   Second selection moves the mouse and hides the grid
--
-- Calls:
--   show_subgrid()
--   hide_subgrid()
--   animate_ring()
--
-- Returns:
--   (function):  Jump action
--------------------------------------------------------------------------------
local function create_jump_action(position)
    return function()
        if not state.grid.main_displayed or not grid_frame then
            return
        end

        local frame     = grid_frame
        local text_size = grid_text_size

        hs.mouse.absolutePosition({
            x = frame.x + position.x * frame.w,
            y = frame.y + position.y * frame.h,
        })

        if not subgrid_active then
            show_subgrid(position)
        else
            hide_grid()
        end

        animate_ring(frame, position, text_size)
    end
end

-- Map each configured jump key to its corresponding action
for _, position in ipairs(Positions) do
    jump_actions[string.lower(position.key)] = create_jump_action(position)
end


-- Handle keyboard events while the grid is active.
--
-- Parameters:
--   event (table):  hs.event object
--
-- Notes:
--   Escape:         Hides the grid
--   Jump key:       Selects a position or moves the mouse
--   Any other key:  Consumed without further processing
--
-- Calls:
--   stop_keytap()
--
-- Returns:
--   (boolean):  true to consume the keyboard event
--------------------------------------------------------------------------------
local function handle_keydown(event)
    if not state.grid.main_displayed then
        stop_keytap()
        return true
    end

    -- Ignore key-repeat events
    if event:getProperty(hs.eventtap.event.properties.keyboardEventAutorepeat) ~= 0 then
        return true
    end

    -- Do not allow modifier combinations to trigger jump actions
    local flags = event:getFlags()

    if flags.cmd or flags.alt or flags.ctrl or flags.fn then
        return true
    end

    local key = event:getCharacters(true)

    if key then
        local action = jump_actions[string.lower(key)]

        if action then
            action()
        end
    end

    -- Consume every key-down, including unrecognized keys
    return true
end


-- Start temporary eventtap.
--
-- Calls:
--   handle_keydown()
--------------------------------------------------------------------------------
local function start_keytap()
    if not keytap then
        keytap = hs.eventtap.new({ hs.eventtap.event.types.keyDown }, handle_keydown)
    end

    if not keytap:isEnabled() then
        keytap:start()
    end
end


-- Show the jump grid.
--
-- Parameters:
--   jump_key (string):  If passed, display the subgrid associated with this key
--
-- Calls:
--   create_canvas()
--   render_grid()
--   show_subgrid()
--   start_keytap()
--
-- State changes:
--   state.grid.main_displayed
--------------------------------------------------------------------------------
function M.show(jump_key)
    return function(done)
        done = done or function() end

        local window = state.windows.curr_win or hs.window.focusedWindow()

        if not window then
            done()
            return
        end

        local window_frame = window:frame()

        if not canvas then
            create_canvas(window_frame)
        end

        if not canvas then
            done()
            return
        end

        if jump_key then
            local position = positions_by_key[string.lower(jump_key)]

            if not position then
                done()
                return
            end

            if not state.grid.main_displayed or not grid_frame then
                grid_frame     = window_frame
                grid_text_size = conf.textSize
                subgrid_active = false
            end

            show_subgrid(position)
        else
            grid_frame     = window_frame
            grid_text_size = conf.textSize
            subgrid_active = false

            render_grid()
        end

        start_keytap()

        done()
    end
end


-- Hide the jump grid.
--
-- Calls:
--   hide_grid()
--------------------------------------------------------------------------------
function M.hide()
    return function(done)
        done = done or function() end

        hide_grid()

        done()
    end
end

return M
