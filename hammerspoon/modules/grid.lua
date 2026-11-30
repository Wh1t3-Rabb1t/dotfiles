local M = {}

local state = require('state')
local conf  = require('config').grid

-- Position coordinates
local positions = {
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

-- Look up a position by its assigned key
local positions_by_key  = {}
local position_elements = {}

for _, position in ipairs(positions) do
    positions_by_key[string.lower(position.key)] = position
end

-- Grid lines
local gridLines = {
    {
        { x = '33.33%', y = '0%'   },
        { x = '33.33%', y = '100%' },
    },
    {
        { x = '66.67%', y = '0%'   },
        { x = '66.67%', y = '100%' },
    },
    {
        { x = '0%',   y = '33.33%' },
        { x = '100%', y = '33.33%' },
    },
    {
        { x = '0%',   y = '66.67%' },
        { x = '100%', y = '66.67%' },
    },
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


-- Set the visibility of a position's ring and letter.
--
-- Parameters:
--   position (table):  Target position
--   visible  (boolean): Whether its elements should be displayed
--------------------------------------------------------------------------------
local function set_position_visible(position, visible)
    local elements = position_elements[position.key]

    if not elements then
        return
    end

    local action = visible and nil or 'skip'

    if elements.ring then
        canvas[elements.ring].action = visible and 'stroke' or action
    end

    if elements.letter then
        canvas[elements.letter].action = visible and 'strokeAndFill' or action
    end
end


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
--   frame      (table):   Frame used to calculate the selected position
--   position   (table):   Selected grid position
--   text_size  (number):  Current grid text size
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


-- Calculate the enclosing cell for a selected position.
--
-- Parameters:
--   frame    (table):  Parent grid frame
--   position (table):  Selected position
--
-- Returns:
--   (table):  The x, y, w, h values for the target position
--------------------------------------------------------------------------------
local function get_subgrid_frame(frame, position)
    local width  = frame.w / 3
    local height = frame.h / 3

    local centerX = frame.x + (position.x * frame.w)
    local centerY = frame.y + (position.y * frame.h)

    return {
        x = centerX - width / 2,
        y = centerY - height / 2,
        w = width,
        h = height,
    }
end


-- Update letter geometry and corresponding ring radius.
--
-- Parameters:
--   text_size (number):  Desired font size
--   frame     (table):   Current canvas frame
--
-- State changes:
--   Updates canvas textSize, text frames and circle radii.
--------------------------------------------------------------------------------
local function set_visual_size(text_size, frame)
    local scale         = text_size / conf.textSize
    local text_box_size = conf.textBoxSize * scale

    for _, element in ipairs(letter_elements) do
        local position = element.position

        canvas[element.index].textSize = text_size

        canvas[element.index].frame = {
            x = position.x * frame.w - text_box_size / 2,
            y = position.y * frame.h - text_box_size / 2 + conf.textOffsetY * scale,
            w = text_box_size,
            h = text_box_size,
        }
    end

    for _, element in ipairs(ring_elements) do
        canvas[element].radius = conf.ringRadius * scale
    end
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
        for _, position in ipairs(positions) do
            local idx = add_element({
                type        = 'circle',
                action      = 'stroke',
                radius      = conf.ringRadius,
                strokeWidth = conf.ringStroke,
                strokeColor = conf.ringColor,
                center = {
                    x = string.format('%.2f%%', position.x * 100),
                    y = string.format('%.2f%%', position.y * 100),
                }
            })

            ring_elements[#ring_elements + 1] = idx

            position_elements[position.key]      = position_elements[position.key] or {}
            position_elements[position.key].ring = idx
        end
    end

    -- Position letters
    for _, position in ipairs(positions) do
        local idx = add_element({
            type          = 'text',
            textAlignment = 'center',
            text          = position.key,
            textSize      = conf.textSize,
            textFont      = conf.font,
            textColor     = { white = 1 },
            frame = {
                x = position.x * win_frame.w - conf.textBoxSize / 2,
                y = position.y * win_frame.h - conf.textBoxSize / 2 + conf.textOffsetY,
                w = conf.textBoxSize,
                h = conf.textBoxSize,
            }
        })

        letter_elements[#letter_elements + 1] = {
            index    = idx,
            position = position,
        }

        position_elements[position.key]        = position_elements[position.key] or {}
        position_elements[position.key].letter = idx
    end

    return canvas
end


-- Render the grid using the current frame and text size.
--
-- Calls:
--   set_position_visible()
--   set_visual_size()
--
-- State changes:
--   state.grid.main_displayed
--------------------------------------------------------------------------------
local function render_grid()
    set_position_visible(
        positions_by_key[string.lower(conf.center)],
        not subgrid_active
    )

    canvas:frame(grid_frame)

    set_visual_size(grid_text_size, grid_frame)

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
--   get_subgrid_frame()
--   render_grid()
--
-- State changes:
--   grid_frame
--   grid_text_size
--   subgrid_active
--------------------------------------------------------------------------------
local function show_subgrid(position)
    grid_frame = get_subgrid_frame(grid_frame, position)

    grid_text_size = math.max(
        grid_text_size / 3,
        conf.minTextSize
    )

    subgrid_active = true

    render_grid()
end


-- Move the mouse to the selected position in the current grid.
--
-- Parameters:
--   position (table):  Position associated with the key
--------------------------------------------------------------------------------
local function move_mouse(position)
    local frame = grid_frame

    hs.mouse.absolutePosition({
        x = frame.x + position.x * frame.w,
        y = frame.y + position.y * frame.h,
    })
end


-- Select a position in the current grid.
--
-- Parameters:
--   position (table):  Selected position
--
-- Notes:
--   First selection moves the mouse and displays a subgrid
--   Second selection moves the mouse and hides the grid
--
-- Calls:
--   move_mouse()
--   show_subgrid()
--   hide_subgrid()
--   animate_ring()
--------------------------------------------------------------------------------
local function select_position(position)
    local frame     = grid_frame
    local text_size = grid_text_size

    move_mouse(position)

    if not subgrid_active then
        show_subgrid(position)
    else
        hide_grid()
    end

    animate_ring(frame, position, text_size)
end


-- Create the action associated with a jump key.
--
-- Parameters:
--   position (table):  Position associated with the key
--
-- Calls:
--   select_position()
--
-- Returns:
--   (function):  Jump action
--------------------------------------------------------------------------------
local function create_jump_action(position)
    return function()
        if not state.grid.main_displayed or not grid_frame then
            return
        end

        select_position(position)
    end
end


-- Map each configured jump key to its corresponding action
for _, position in ipairs(positions) do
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
--   hide_grid()
--
-- Returns:
--   (boolean):  true to consume the keyboard event
--------------------------------------------------------------------------------
local function handle_keydown(event)
    if not state.grid.main_displayed then
        stop_keytap()
        return true
    end

    -- local keycode = event:getKeyCode()

    -- -- Escape cancels the jump
    -- if keycode == hs.keycodes.map.escape then
    --     hide_grid()
    --     return true
    -- end

    -- Ignore key-repeat events
    if event:getProperty(
        hs.eventtap.event.properties.keyboardEventAutorepeat
    ) ~= 0 then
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


-- Start keyboard interception.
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
--
-- State changes:
--   state.grid.main_displayed
--------------------------------------------------------------------------------
function M.hide()
    return function(done)
        done = done or function() end

        hide_grid()

        done()
    end
end

return M
