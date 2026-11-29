local M = {}

local wk      = require('wk')
local mouse   = require('mouse')
local grid    = require('jump_grids')
local screens = require('screens')
local win     = require('windows')
local wifi    = require('wifi')

M.apps = {}


-- Mouse controll bindings.
--------------------------------------------------------------------------------
M.apps.mouse = {
    {
        category = 'Move',
        bindings = {
            { key = 'i', desc = 'Up',    action = mouse.move('up')    },
            { key = 'k', desc = 'Down',  action = mouse.move('down')  },
            { key = 't', desc = 'Left',  action = mouse.move('left')  },
            { key = 'l', desc = 'Right', action = mouse.move('right') },
        },
    },
    -- {
    --     category = 'Grid',
    --     bindings = {
    --         {
    --             key      = ';',
    --             on_up   = { desc = 'Show', action = grid.show() },
    --             on_down = { desc = 'Hide', action = grid.hide() },
    --         },
    --     },
    -- },
    {
        category = 'Scroll',
        bindings = {
            { key = 'up',   desc = 'Up',   action = mouse.scroll('up')   },
            { key = 'down', desc = 'Down', action = mouse.scroll('down') },
        },
    },
    {
        category = 'Misc',
        bindings = {
            { key = 'escape', desc = 'Cancel', action = mouse.quit() },
        },
    },
}


-- Which key bindings.
--------------------------------------------------------------------------------
M.apps.wk = {
    -- MacOS default keybindings:  https://support.apple.com/en-ca/102650
    {
        category = 'Windows',
        bindings = {
            -- { key = ':', desc = 'Next window', action = win.cycle_open('next')                       },
            -- { key = 'H', desc = 'Prev window', action = win.cycle_open('prev')                       },
            { key = 'n', desc = 'Open window', action = { wk.send_keys({'cmd'}, 'n'), wk.refresh() } },
            { key = 'm', desc = 'Open tab',    action = { wk.send_keys({'cmd'}, 't'), wk.refresh() } },
            { key = 'W', desc = 'Close tab',   action = { wk.send_keys({'cmd'}, 'w'), wk.refresh() } },
        },
    },
    {
        category = 'Layout',
        bindings = {
            { key = 'l', desc = 'Next slot',      action = win.traverse_slots('next') },
            { key = 't', desc = 'Prev slot',      action = win.traverse_slots('prev') },
            { key = 'L', desc = 'To right slot',  action = win.move_to_slot('right')  },
            { key = 'T', desc = 'To left slot',   action = win.move_to_slot('left')   },
            { key = 'f', desc = 'Resize right',   action = win.resize('right')        },
            { key = 's', desc = 'Resize left',    action = win.resize('left')         },
            { key = 'g', desc = 'Maximize',       action = win.maximize()             },
            { key = 'G', desc = 'Swap positions', action = win.swap()                 },
        },
    },
    {
        category = 'Popups',
        bindings = {
            { key = 'R', desc = 'Cycle positions', action = wk.cycle_corner_pos() },
            { key = 'A', desc = 'Cycle stacking',  action = wk.cycle_stacking()   },
            { key = 'V', desc = 'Opacity up',      action = wk.opacity('up')      },
            { key = 'Y', desc = 'Opacity down',    action = wk.opacity('down')    },
        },
    },
    -- {
    --     category = 'Clipboard',
    --     bindings = {
    --         { key = 'c', desc = 'Copy',  action = wk.send_keys({'cmd'}, 'c') },
    --         { key = 'x', desc = 'Cut',   action = wk.send_keys({'cmd'}, 'x') },
    --         { key = 'v', desc = 'Paste', action = wk.send_keys({'cmd'}, 'v') },
    --     },
    -- },
    {
        category = 'Brightness',
        bindings = {
            { key = 'z', desc = 'Up',    action = screens.brightness('up')   },
            { key = 'j', desc = 'Down',  action = screens.brightness('down') },
            { key = 'P', desc = 'Print', action = screens.print_brightness() },
        },
    },
    {
        category = 'Misc',
        bindings = {
            { key = 'Z',      desc = 'Zoom in',     action = wk.send_keys({'cmd'}, '=') },
            { key = 'J',      desc = 'Zoom out',    action = wk.send_keys({'cmd'}, '-') },
            { key = 'X',      desc = 'Toggle wifi', action = wifi.toggle_wifi()         },
            { key = 'escape', desc = 'Cancel',      action = wk.quit()                  },
        },
    },
}


-- Brave bindings.
--------------------------------------------------------------------------------
M.apps['Brave Browser'] = {
    -- brave://settings/system/shortcuts
    --
    -- Test these:
    --   Dev tools inspect                (Command Shift c|Command Alt c)
    --   Dev tools toggle                 F12
    --   Move Tab to New Window
    --   New Split View with Current Tab  Command Alt n
    --   Find next                        Command g
    --   Find previous                    Command Shift g
    --   Stop                             Command .
    --   New Private Window               Command Shift n
    --   Reopen Closed Tab                Command Shift t
    --   New Split View with Current Tab  Command Alt n
    --   Collapse Tabs                    Command Shift l
    --   Add new tab to group             Command Control c
    --   Create new tab group             Command Control p
    --   Focus next tab group             Command Control x
    --   Focus previous tab group         Command Control z
    --   Close tab group                  Command Control w
    --   View Source                      Command Alt u
    --   Focus next pane                  Command Alt ArrowDown
    --   Focus previous pane              Command Alt ArrowUp
    --   Developer Tools                  Command Alt i
    --   JavaScript Console               Command Alt j
    --   Show Bookmarks Bar               Command Shift b
    --   Show history                     Command y
    --   Show bookmark manager            Command Alt b
    --   Options                          Command ,
    --   Reading Mode                     Command Alt r
    --   New Private Window with Tor      Command Alt n
    --   Toggle tab mute                  Control m
    --   Toggle sidebar                   Command b
    --   Quick Commands                   Command Shift p
    --   Remove tab from current group
    --   Unsplit Tabs
    --   Swap Tab Positions
    --   Toggle sidebar position
    --   Focus web contents pane
    --   Take Screenshot
    --   Focus bookmarks
    --   Show all windows
    --   Name Window
    --   Open in PWA window
    --   Move Tab to New Window
    --   Mute site
    --   Pin tab
    --   Group tab
    --   Open Guest Profile
    --   Toggle Focus Mode
    --   Focus toolbar
    --   Focus menu bar
    --   Inspect Devices
    --   Show performance settings
    --   Task Manager
    --   Open all bookmarks
    --   Open Bookmarks Manager
    --   Bookmark bar add to bookmarks bar
    --   Bookmark bar remove from bookmarks bar
    --   Toggle JavaScript
    --   Move group to new window
    --   Toggle vertical tabs expanded
    {
        category = 'Page',
        bindings = {
            { key = ']', desc = 'Forward', action = wk.send_keys({'cmd'}, ']')                  },
            { key = '[', desc = 'Back',    action = wk.send_keys({'cmd'}, '[')                  },

            -- { key = 'e', desc = 'Up',      action = wk.send_keys({}, 'pageup')                  },
            -- { key = 'd', desc = 'Down',    action = wk.send_keys({}, 'pagedown')                },
            -- { key = 'E', desc = 'Top',     action = wk.send_keys({}, 'home')                    },
            -- { key = 'D', desc = 'Bottom',  action = wk.send_keys({}, 'end')                     },
            -- { key = 'R', desc = 'Reload',  action = wk.send_keys({'cmd'}, 'r')                  },
            -- { key = '/', desc = 'Search',  action = { wk.send_keys({'cmd'}, 'f'), wk.insert() } },
        },
    },
    {
        category = 'Tabs',
        bindings = {
            { key = 'h', desc = 'Left',            action = wk.send_keys({'ctrl'}, 'pageup')                     },
            { key = ';', desc = 'Right',           action = wk.send_keys({'ctrl'}, 'pagedown')                   },
            { key = 'H', desc = 'Swap with left',  action = wk.send_keys({'ctrl', 'shift'}, 'pageup')            },
            { key = ':', desc = 'Swap with right', action = wk.send_keys({'ctrl', 'shift'}, 'pagedown')          },
            { key = 'M', desc = 'Re-open closed',  action = wk.send_keys({'cmd', 'shift'}, 't')                  },
            { key = '/', desc = 'Search tabs',     action = { wk.send_keys({'cmd', 'shift'}, 'a'), wk.insert() } },

            -- { key = 'h', desc = 'Left',            action = wk.send_keys({'ctrl'}, 'end')                        },
            -- { key = ';', desc = 'Right',           action = wk.send_keys({'ctrl'}, 'home')                       },
            -- { key = 'm', desc = 'Open',            action = wk.send_keys({'cmd'}, 't')                           },
        },
    },
    {
        category = 'Misc',
        bindings = {
            { key = 'b',      desc = 'Add bookmark', action = wk.send_keys({'cmd'}, 'd') },
            { key = 'P',      desc = 'Open history', action = wk.send_keys({'cmd'}, 'h') },
            { key = 'return', desc = 'Confirm',      action = wk.send_keys({}, 'return') },
        },
    },
}


-- Kitty bindings.
--------------------------------------------------------------------------------
M.apps.kitty = {
    {
        category = 'Scrollback',
        bindings = {
            { key = 'e', desc = 'Page up',   action = wk.send_keys({'shift'}, 'pageup')   },
            { key = 'd', desc = 'Page down', action = wk.send_keys({'shift'}, 'pagedown') },
        },
    },
    {
        category = 'Splits',
        bindings = {
            { key = 'i', desc = 'Up',           action = wk.send_keys({'ctrl', 'alt'}, 'up')             },
            { key = 'k', desc = 'Down',         action = wk.send_keys({'ctrl', 'alt'}, 'down')           },
            { key = 'l', desc = 'Right',        action = wk.send_keys({'ctrl', 'alt'}, 'right')          },
            { key = 't', desc = 'Left',         action = wk.send_keys({'ctrl', 'alt'}, 'left')           },
            { key = 'I', desc = 'Resize up',    action = wk.send_keys({'ctrl', 'alt', 'shift'}, 'up')    },
            { key = 'K', desc = 'Resize down',  action = wk.send_keys({'ctrl', 'alt', 'shift'}, 'down')  },
            { key = 'L', desc = 'Resize right', action = wk.send_keys({'ctrl', 'alt', 'shift'}, 'right') },
            { key = 'T', desc = 'Resize left',  action = wk.send_keys({'ctrl', 'alt', 'shift'}, 'left')  },
            { key = 'm', desc = 'New split',    action = wk.send_keys({'cmd', 'ctrl', 'alt'}, 'm')       },
            { key = 'W', desc = 'Close',        action = wk.send_keys({'cmd', 'shift'}, 'd')             },

            -- { key = 'M', desc = 'New window', action = wk.send_keys({'cmd', 'ctrl', 'alt', 'shift'}, 'm') },
            -- { key = 'D', desc = 'Detach split', action = { wk.send_keys({'cmd', 'ctrl', 'alt', 'shift'}, 'w'), wk.refresh() } },

        },
    },
    {
        category = 'Tabs',
        bindings = {
            { key = ';', desc = 'Next',     action = wk.send_keys({'ctrl'}, 'pageup')   },
            { key = 'h', desc = 'Previous', action = wk.send_keys({'ctrl'}, 'pagedown') },

            -- { key = ';', desc = 'Next',     action = wk.send_keys({'ctrl'}, 'pageup')   },
            -- { key = 'h', desc = 'Previous', action = wk.send_keys({'ctrl'}, 'pagedown') },
        },
    },
    {
        category = 'Layout',
        bindings = {
            { key = 'R', desc = 'Rotate splits', action = wk.send_keys({'cmd', 'ctrl', 'alt'}, 'p')          },
            { key = 'r', desc = 'Next layout',   action = wk.send_keys({'cmd', 'ctrl', 'alt', 'shift'}, 'p') },
        },
    },
}

return M

