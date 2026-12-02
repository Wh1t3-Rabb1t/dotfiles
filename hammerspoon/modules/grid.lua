local M = {}

local state = require('state')
local conf  = require('config').grid


-- Locals.
--------------------------------------------------------------------------------
-- Canvas
local _canvas
local _letter_elements   = {}
local _ring_elements     = {}
local _position_elements = {}

local _positions = {
    { key = conf.letters.top_left,      x = 1 / 6, y = 1 / 6 },
    { key = conf.letters.top_center,    x = 1 / 2, y = 1 / 6 },
    { key = conf.letters.top_right,     x = 5 / 6, y = 1 / 6 },
    { key = conf.letters.center_left,   x = 1 / 6, y = 1 / 2 },
    { key = conf.letters.center,        x = 1 / 2, y = 1 / 2 },
    { key = conf.letters.center_right,  x = 5 / 6, y = 1 / 2 },
    { key = conf.letters.bottom_left,   x = 1 / 6, y = 5 / 6 },
    { key = conf.letters.bottom_center, x = 1 / 2, y = 5 / 6 },
    { key = conf.letters.bottom_right,  x = 5 / 6, y = 5 / 6 },
}

-- Grid
local _grid_frame
local _grid_text_size   = conf.text.font_size
local _main_grid_active = false
local _sub_grid_active  = false

local _grid_lines = {
    { { x = '33.33%', y = '0%'     }, { x = '33.33%', y = '100%'   } },
    { { x = '66.67%', y = '0%'     }, { x = '66.67%', y = '100%'   } },
    { { x = '0%',     y = '33.33%' }, { x = '100%',   y = '33.33%' } },
    { { x = '0%',     y = '66.67%' }, { x = '100%',   y = '66.67%' } },
}

-- Eventtap
local _keytap
local _jump_actions     = {}
local _positions_by_key = {}

-- Ring animation
local _pulse_canvas
local _pulse_timer


-- Constants.
--------------------------------------------------------------------------------
local PULSE_DURATION = 0.28
local PULSE_INTERVAL = 1 / 60
local PULSE_SCALE    = 2.5


-- Stop and destroy the current ring animation.
--
-- State changes:
--   _pulse_canvas
--   _pulse_timer
--------------------------------------------------------------------------------
local function clear_pulse()
    if _pulse_timer then
        _pulse_timer:stop()
        _pulse_timer = nil
    end

    if _pulse_canvas then
        _pulse_canvas:delete()
        _pulse_canvas = nil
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
--   _pulse_canvas
--   _pulse_timer
--------------------------------------------------------------------------------
local function animate_ring(frame, position, text_size)
    if not conf.rings.jump_animation then
        return
    end

    clear_pulse()

    local scale        = text_size / conf.text.font_size
    local start_radius = conf.rings.radius * scale
    local end_radius   = start_radius * PULSE_SCALE

    local padding  = conf.rings.stroke + 2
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

    _pulse_canvas = pulse

    pulse[1] = {
        type        = 'circle',
        action      = 'stroke',
        center      = { x = center, y = center },
        radius      = start_radius,
        strokeWidth = conf.rings.stroke,
        strokeColor = conf.rings.color,
    }

    pulse:level(_canvas:level())
    pulse:show(0)
    pulse:orderAbove(_canvas)

    local start_time = hs.timer.secondsSinceEpoch()

    _pulse_timer = hs.timer.doEvery(PULSE_INTERVAL, function()
        if _pulse_canvas ~= pulse then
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


-- Render the grid using the current frame and text size.
--
-- State changes:
--   _main_grid_active
--------------------------------------------------------------------------------
local function render_grid()
    local position = _positions_by_key[string.lower(conf.letters.center)]
    local visible  = not _sub_grid_active
    local elements = _position_elements[position.key]

    if not elements then
        return
    end

    local action = visible and nil or 'skip'

    -- Set the visibility of a position's ring and letter
    if elements.ring then
        _canvas[elements.ring].action = visible and 'stroke' or action
    end
    if elements.letter then
        _canvas[elements.letter].action = visible and 'strokeAndFill' or action
    end

    -- Update letter geometry and corresponding ring radius
    _canvas:frame(_grid_frame)

    local scale         = _grid_text_size / conf.text.font_size
    local text_box_size = conf.text.box_size * scale

    for _, v in ipairs(_letter_elements) do
        _canvas[v.index].textSize = _grid_text_size

        _canvas[v.index].frame = {
            x = v.position.x * _grid_frame.w - text_box_size / 2,
            y = v.position.y * _grid_frame.h - text_box_size / 2 + conf.text.offset_y * scale,
            w = text_box_size,
            h = text_box_size,
        }
    end

    for _, v in ipairs(_ring_elements) do
        _canvas[v].radius = conf.rings.radius * scale
    end

    _canvas:show(0)

    _main_grid_active = true
end


-- Hide the grid and reset its local state.
--
-- State changes:
--   _keytap
--   _grid_frame
--   _grid_text_size
--   _main_grid_active
--   _sub_grid_active
--------------------------------------------------------------------------------
local function hide_grid()
    if _keytap and _keytap:isEnabled() then
        _keytap:stop()
    end

    if _canvas then
        _canvas:hide(0)
    end

    _main_grid_active = false
    _grid_frame       = nil
    _grid_text_size   = conf.text.font_size
    _sub_grid_active  = false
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
--   _grid_frame
--   _grid_text_size
--   _sub_grid_active
--------------------------------------------------------------------------------
local function show_subgrid(position)
    local width   = _grid_frame.w / 3
    local height  = _grid_frame.h / 3
    local centerX = _grid_frame.x + (position.x * _grid_frame.w)
    local centerY = _grid_frame.y + (position.y * _grid_frame.h)

    _grid_frame = {
        x = centerX - width / 2,
        y = centerY - height / 2,
        w = width,
        h = height,
    }

    _grid_text_size = math.max(
        _grid_text_size / 3,
        conf.text.min_font_size
    )

    _sub_grid_active = true

    render_grid()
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
-- State changes:
--   _keytap
--
-- Returns:
--   (boolean):  true to consume the keyboard event
--------------------------------------------------------------------------------
local function handle_keydown(event)
    if not _main_grid_active then
        if _keytap and _keytap:isEnabled() then
            _keytap:stop()
        end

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
        local action = _jump_actions[string.lower(key)]

        if action then
            action()
        end
    end

    -- Consume every key-down, including unrecognized keys
    return true
end


-- Add an element to the _canvas table.
--
-- Parameters:
--   element (table):  hs.canvas compatible config table
--
-- Returns:
--   idx (number):  Index of the _canvas element
--------------------------------------------------------------------------------
local function add_element(element)
    local idx = _canvas:elementCount() + 1

    _canvas[idx] = element

    return idx
end


-- Format and create the jump grid canvas.
--
-- Parameters:
--   win_frame (table):  hs.window:frame() object
--
-- Returns:
--   _canvas (table):  hs.canvas object
--------------------------------------------------------------------------------
local function create_canvas(win_frame)
    _canvas = hs.canvas.new(win_frame)

    -- Positional letters/rings
    for _, v in ipairs(_positions) do
        -- Letters
        local letter_idx = add_element({
            type          = 'text',
            textAlignment = 'center',
            text          = v.key,
            textSize      = conf.text.font_size,
            textFont      = conf.text.font,
            textColor     = { white = 1 },
            frame = {
                x = v.x * win_frame.w - conf.text.box_size / 2,
                y = v.y * win_frame.h - conf.text.box_size / 2 + conf.text.offset_y,
                w = conf.text.box_size,
                h = conf.text.box_size,
            }
        })

        _letter_elements[#_letter_elements+1] = {
            index    = letter_idx,
            position = v,
        }

        _position_elements[v.key]        = _position_elements[v.key] or {}
        _position_elements[v.key].letter = letter_idx

        -- Rings
        if conf.rings.visible then
            local ring_idx = add_element({
                type        = 'circle',
                action      = 'stroke',
                radius      = conf.rings.radius,
                strokeWidth = conf.rings.stroke,
                strokeColor = conf.rings.color,
                center = {
                    x = string.format('%.2f%%', v.x * 100),
                    y = string.format('%.2f%%', v.y * 100),
                }
            })

            _ring_elements[#_ring_elements+1] = ring_idx

            _position_elements[v.key].ring = ring_idx
        end
    end

    -- Grid lines
    if conf.lines.visible then
        for _, v in ipairs(_grid_lines) do
            add_element({
                type        = 'segments',
                action      = 'stroke',
                coordinates = v,
                strokeWidth = conf.lines.stroke,
                strokeColor = conf.lines.color,
            })
        end
    end

    return _canvas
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
        if not _main_grid_active or not _grid_frame then
            return
        end

        local frame     = _grid_frame
        local text_size = _grid_text_size

        hs.mouse.absolutePosition({
            x = frame.x + position.x * frame.w,
            y = frame.y + position.y * frame.h,
        })

        if not _sub_grid_active then
            show_subgrid(position)
        else
            hide_grid()
        end

        animate_ring(frame, position, text_size)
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
--   _main_grid_active
--   _sub_grid_active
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

        if not _canvas then
            create_canvas(window_frame)
        end

        if not _canvas then
            done()
            return
        end

        if jump_key then
            local position = _positions_by_key[string.lower(jump_key)]

            if not position then
                done()
                return
            end

            if not _main_grid_active or not _grid_frame then
                _grid_frame      = window_frame
                _grid_text_size  = conf.text.font_size
                _sub_grid_active = false
            end

            show_subgrid(position)
        else
            _grid_frame      = window_frame
            _grid_text_size  = conf.text.font_size
            _sub_grid_active = false

            render_grid()
        end

        -- Start temporary eventtap
        if not _keytap then
            _keytap = hs.eventtap.new({ hs.eventtap.event.types.keyDown }, handle_keydown)
        end

        if not _keytap:isEnabled() then
            _keytap:start()
        end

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


-- Init.
--
-- Calls:
--   create_jump_action()
--------------------------------------------------------------------------------
function M.init()
    -- Map each configured jump key to its corresponding action
    for _, v in ipairs(_positions) do
        local key = string.lower(v.key)

        _jump_actions[key]     = create_jump_action(v)
        _positions_by_key[key] = v
    end
end

return M
