local M = {}

local state   = require('state')
local cache   = require('cache')
local keymaps = require('runtime_keymaps')


-- Locals.
--------------------------------------------------------------------------------
local _movement_timer = state.mouse.movement_timer
local _held_actions    = state.mouse.held_actions

local _queue = {
    running = false,
    items   = {},
}

local _mod_names = {
    cmd   = 'cmd',
    ctrl  = 'ctrl',
    alt   = 'alt',
    shift = 'shift',
}

local _base_chars = {
    ['`'] = '~',
    ['1'] = '!',
    ['2'] = '@',
    ['3'] = '#',
    ['4'] = '$',
    ['5'] = '%',
    ['6'] = '^',
    ['7'] = '&',
    ['8'] = '*',
    ['9'] = '(',
    ['0'] = ')',
    ['-'] = '_',
    ['='] = '+',
    ['['] = '{',
    [']'] = '}',
    ["'"] = '"',
    [','] = '<',
    ['.'] = '>',
    [';'] = ':',
    ['/'] = '?',
    ['\\'] = '|',
}

local _shifted_chars = {
    ['~'] = '`',
    ['!'] = '1',
    ['@'] = '2',
    ['#'] = '3',
    ['$'] = '4',
    ['%'] = '5',
    ['^'] = '6',
    ['&'] = '7',
    ['*'] = '8',
    ['('] = '9',
    [')'] = '0',
    ['_'] = '-',
    ['+'] = '=',
    ['{'] = '[',
    ['}'] = ']',
    ['"'] = "'",
    ['<'] = ',',
    ['>'] = '.',
    [':'] = ';',
    ['?'] = '/',
    ['|'] = '\\',
}


-- Format rgb table.
--
-- Parameters:
--   r       (number): Between 0 and 255
--   g       (number): Between 0 and 255
--   b       (number): Between 0 and 255
--   opacity (number): Between 0 and 1
--
-- Returns:
--   (table):  An rbg table compatible with hs.canvas fields
--------------------------------------------------------------------------------
local function rgb(r, g, b, opacity)
    opacity = opacity or 1.0

    return {
        red   = r / 255,
        green = g / 255,
        blue  = b / 255,
        alpha = opacity,
    }
end


-- Queue chained actions (i.e. launch window then display related popup).
--
-- Parameters:
--   (function | table):  Action(s) to be queued for execution at runtime
--
-- State changes:
--   _queue.items
--   _queue.running
--------------------------------------------------------------------------------
local function queue_actions( ... )
    local actions = { ... }

    return function()
        for _, v in ipairs(actions) do
            if type(v) == 'function' then
                _queue.items[#_queue.items+1] = v

            elseif type(v) == 'table' then
                for _, w in ipairs(v) do
                    _queue.items[#_queue.items+1] = w
                end
            end
        end

        if _queue.running then
            return
        end

        _queue.running = true

        local function next_job()
            local job = table.remove(_queue.items, 1)

            if not job then
                _queue.running = false

                return
            end

            job(next_job)
        end

        next_job()
    end
end


-- Get the currently active modifiers.
--
-- Parameters:
--   event (table):  hs.event object
--
-- Return:
--   mods (table):  Modifier string names
--------------------------------------------------------------------------------
local function get_mods(event)
    local mods = {}

    local flags = event:getFlags()

    if flags.cmd   then mods[#mods+1] = 'cmd' end
    if flags.alt   then mods[#mods+1] = 'alt' end
    if flags.ctrl  then mods[#mods+1] = 'ctrl' end
    if flags.shift then mods[#mods+1] = 'shift' end

    return mods
end


-- Add shift modifier to a binding declaration using an uppercase letter.
--
-- Parameters:
--   mods (string):  mod name string i.e. 'ctrl'
--
-- Returns:
--   result (table):  A list of mod name strings
--------------------------------------------------------------------------------
local function add_shift(mods)
    local result = {}

    if mods then
        for i, v in ipairs(mods) do
            result[i] = v
        end
    end

    result[#result+1] = 'shift'

    return result
end


-- Normalize bindings with modifiers.
--
-- Parameters:
--   key  (string):  key name string i.e. 'space'
--   mods (table):   mod name strings i.e. 'ctrl'
--
-- Returns:
--   (table):  Formatted key / mod declaration strings
--------------------------------------------------------------------------------
local function binding_id(key, mods)
    if not mods or #mods == 0 then
        return key
    end

    table.sort(mods)

    return table.concat(mods, '+') .. '+' .. key
end


-- Format bindings with mods.
--
-- Parameters:
--   binding_tbl (table):  key, desc, and action data
--
-- Returns:
--   parts (table):  The formatted string representation of each binding
--------------------------------------------------------------------------------
local function fmt_key_combinations(binding_tbl)
    local mods = binding_tbl.mods or {}
    local key  = binding_tbl.key

    local consume_shift = false

    for _, v in ipairs(mods) do
        if v == 'shift' then
            if key:match('^[a-z]$') then
                key           = key:upper()
                consume_shift = true
            elseif _base_chars[key] then
                key           = _base_chars[key]
                consume_shift = true
            end

            break
        end
    end

    local parts = {}

    for _, v in ipairs(mods) do
        if v ~= 'shift' or not consume_shift then
            parts[#parts+1] = _mod_names[v] or v
        end
    end

    parts[#parts+1] = key

    return table.concat(parts, ' ')
end


-- Format menu contents.
--
-- Parameters:
--   app_name    (string):  hs.application:name()
--   binding_tbl (table):   All bindings for each declared app/module
--
-- Calls:
--   fmt_key_combinations()
--   rgb()
--
-- Returns:
--   text (string):  Text portion of the popup menus
--------------------------------------------------------------------------------
local function fmt_menu_text(app_name, binding_tbl)
    local len = 0

    -- Find longest key across all categories
    for _, v in ipairs(binding_tbl) do
        for _, w in ipairs(v.bindings) do
            len = math.max(len, #fmt_key_combinations(w))
        end
    end

    -- Text styling
    local title_font = { name = 'Menlo-BoldItalic', size = 18 }
    local base_font  = { name = 'Menlo',            size = 14 }

    local styles = {
        title = { font = title_font, color = rgb(205, 205, 205) },
        group = { font = base_font,  color = rgb(150, 200, 255) },
        key   = { font = base_font,  color = rgb(0, 255, 0)     },
        arrow = { font = base_font,  color = rgb(100, 100, 100) },
        desc  = { font = base_font,  color = rgb(255, 255, 255) },
    }

    local styled_text = require('hs.styledtext')
    local fmt         = ' %' .. len .. 's '
    local title       = ('* %s'):format(app_name)
    local text        = styled_text.new(title, styles.title)
                     .. styled_text.new('\n\n', styles.title)

    for i, v in ipairs(binding_tbl) do
        -- Heading
        text = text
            .. styled_text.new(v.category .. ':', styles.group)
            .. styled_text.new('\n', styles.group)

        -- Bindings
        for j, w in ipairs(v.bindings) do
            local display = fmt_key_combinations(w)
            local desc    = (w.desc and w.desc) or w.on_down.desc

            text = text
                .. styled_text.new(fmt:format(display), styles.key)
                .. styled_text.new('-> ', styles.arrow)
                .. styled_text.new(desc, styles.desc)
                .. ' '

            if j < #v.bindings then
                text = text .. styled_text.new('\n', styles.desc)
            end
        end

        -- Blank line between categories
        if i < #binding_tbl then
            text = text .. styled_text.new('\n\n', styles.desc)
        end
    end

    return text
end


-- Create binding popup menus.
--
-- Parameters:
--   app_name    (string):  hs.application:name()
--   binding_tbl (table):   All bindings for each declared app/module
--
-- Calls:
--   fmt_menu_text()
--   rbg()
--
-- Returns:
--   (table):  Popup contents and frame data
--------------------------------------------------------------------------------
local function fmt_popups(app_name, binding_tbl)
    local content = fmt_menu_text(app_name, binding_tbl)
    local size    = hs.drawing.getTextDrawingSize(content)

    local frame = {
        w = math.max(size.w) + 10,
        h = math.max(size.h) + 10,
    }

    local popup = hs.canvas.new(frame)

    popup:appendElements(
        {
            type        = 'rectangle',
            action      = 'strokeAndFill',
            fillColor   = rgb(1, 2, 3),        -- Black
            strokeColor = rgb(255, 255, 255),  -- White
            roundedRectRadii = {
                xRadius = 8,
                yRadius = 8,
            }
        },
        {
            type = 'text',
            text = content,
            frame = {
                x = 5,
                y = 5,
                w = '100%',
                h = '100%',
            }
        }
    )

    return {
        popup = popup,
        frame = frame,
    }
end


-- Pack binding lookup table.
--
-- Parameters:
--   binding_tbl (table):  The category field declared in runtime_keymaps
--
-- Calls:
--   add_shift()
--   binding_id()
--   queue_actions()
--
-- Returns:
--   lookup (table):  Key/fn pairs to be executed by the eventtap at runtime
--------------------------------------------------------------------------------
local function fmt_lookup(binding_tbl)
    local lookup = {}

    for _, v in ipairs(binding_tbl) do
        for _, w in ipairs(v.bindings) do
            local key  = w.key
            local mods = w.mods

            -- Uppercase letters and shifted punctuation implicitly mean shift
            if #key == 1 then
                if key:match('%u') then
                    key  = key:lower()
                    mods = add_shift(mods)
                elseif _shifted_chars[key] then
                    key  = _shifted_chars[key]
                    mods = add_shift(mods)
                end
            end

            local lookup_key = binding_id(key, mods)

            local on_down = (w.on_down and w.on_down.action) or w.action
            local on_up   = w.on_up and w.on_up.action

            lookup[lookup_key] = {
                on_down   = queue_actions(on_down),
                on_up     = on_up and queue_actions(on_up),
                direction = state.mouse.move_actions[on_down],
            }

        end
    end

    return lookup
end


-- Create the main orchestrator event tap.
--
-- Calls:
--   get_mods()
--   binding_id()
--   wk.refresh()()
--
-- Return:
--   tap (fn):  hs.eventtap function
--------------------------------------------------------------------------------
local function create_event_tap()
    local events = hs.eventtap.event

    local event_types = {
        events.types.keyDown,
        events.types.keyUp,
        events.types.flagsChanged,
    }

    local tap = hs.eventtap.new(event_types, function(event)
        local event_type = event:getType()
        local keycode    = event:getKeyCode()

        -- Key down
        if event_type == events.types.keyDown then
            local held = _held_actions[keycode]

            -- Handle autorepeat
            if held then
                -- Directional actions only execute once per key press
                if not held.direction and type(held.on_down) == 'function' then
                    held.on_down()
                end

                return true
            end

            local key = hs.keycodes.map[keycode]

            if key then
                local mods       = get_mods(event)
                local lookup_key = binding_id(key, mods)
                local action     = cache.lookup.wk[lookup_key]

                if action then
                    _held_actions[keycode] = action

                    if action.direction then
                        local directions = state.mouse.active_directions

                        if not directions[keycode] then
                            directions[keycode] = action.direction

                            if type(action.on_down) == 'function' then
                                action.on_down()
                            end
                        end
                    elseif type(action.on_down) == 'function' then
                        action.on_down()
                    end
                end
            end

            return true

        -- Key up
        elseif event_type == events.types.keyUp then
            local action = _held_actions[keycode]
            _held_actions[keycode] = nil

            local directions    = state.mouse.active_directions
            local was_direction = directions[keycode] ~= nil

            directions[keycode] = nil

            -- Stop movement after the final directional key is released
            if was_direction and next(directions) == nil then
                if _movement_timer and _movement_timer:running() then
                    _movement_timer:stop()
                end
            end

            -- Execute the original action's on_up handler
            if action and type(action.on_up) == 'function' then
                action.on_up()
            end

            return action ~= nil
        end

        return false
    end)

    return tap
end

-- Mouse events
--
-- NOTE: Do not consume mouse click events unless manually invoking
--       them within the 'mouse' fns otherwise clicks won't work.
-- else
--     local evt_type = event:getType(true)
--
--     if evt_type == event_types.leftMouseDown then
--         mouse.press()
--
--     elseif evt_type == event_types.leftMouseDragged then
--         mouse.drag(event:location())
--
--     elseif evt_type == event_types.leftMouseUp then
--         mouse.release(event:location())
--         wk.refresh()()
--     end


--------------------------------------------------------------------------------
-- Init module.
--
-- Calls:
--   fmt_popups()
--   fmt_lookup()
--   create_event_tap()
--   create_mouse_tap()
--
-- State changes:
--   cache.initialized
--------------------------------------------------------------------------------
function M.init()
    -- Insert mode bindings
    cache.assets.insert = fmt_popups('insert', keymaps.apps.insert)

    -- Runtime bindings/assets
    for i, v in pairs(keymaps.apps) do
        cache.lookup[i] = fmt_lookup(v)
        cache.assets[i] = fmt_popups(i, v)
    end

    -- Create taps
    cache.taps.wk = create_event_tap()

    cache.initialized = true
end

return M
