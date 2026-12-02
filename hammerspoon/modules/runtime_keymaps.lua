local M = {}

local wk      = require('wk')
local mouse   = require('mouse')
local grid    = require('grid')
local screens = require('screens')
local win     = require('windows')
local wifi    = require('wifi')

M.apps = {}


-- Mouse control bindings.
--------------------------------------------------------------------------------
M.apps.mouse = {
    {
        category = 'Move',
        bindings = {
            { key = 'i', action = mouse.move('up'),    desc = 'Up'    },
            { key = 'k', action = mouse.move('down'),  desc = 'Down'  },
            { key = 't', action = mouse.move('left'),  desc = 'Left'  },
            { key = 'l', action = mouse.move('right'), desc = 'Right' },
        },
    },
    {
        category = 'Grid',
        bindings = {
            {
                key     = ';',
                on_down = { action = grid.show(), desc = 'Show' },
                on_up   = { action = grid.hide(), desc = 'hide' },
            },
        },
    },
    {
        category = 'Scroll',
        bindings = {
            { key = 'up',   action = mouse.scroll('up'),   desc = 'Up'   },
            { key = 'down', action = mouse.scroll('down'), desc = 'Down' },
        },
    },
    {
        category = 'Misc',
        bindings = {
            { key = 'escape', action = mouse.quit(), desc = 'Cancel' },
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
            -- { key = ':', action = win.cycle_open('next'),                       desc = 'Next window' },
            -- { key = 'H', action = win.cycle_open('prev'),                       desc = 'Prev window' },
            { key = 'n', action = { wk.send_keys({'cmd'}, 'n'), wk.refresh() }, desc = 'Open window' },
            { key = 'm', action = { wk.send_keys({'cmd'}, 't'), wk.refresh() }, desc = 'Open tab'    },
            { key = 'W', action = { wk.send_keys({'cmd'}, 'w'), wk.refresh() }, desc = 'Close tab'   },
        },
    },
    {
        category = 'Layout',
        bindings = {
            { key = 'l', action = win.traverse_slots('next'), desc = 'Next slot'      },
            { key = 't', action = win.traverse_slots('prev'), desc = 'Prev slot'      },
            { key = 'L', action = win.move_to_slot('right'),  desc = 'To right slot'  },
            { key = 'T', action = win.move_to_slot('left'),   desc = 'To left slot'   },
            { key = 'f', action = win.resize('right'),        desc = 'Resize right'   },
            { key = 's', action = win.resize('left'),         desc = 'Resize left'    },
            { key = 'g', action = win.maximize(),             desc = 'Maximize'       },
            { key = 'G', action = win.swap(),                 desc = 'Swap positions' },
        },
    },
    {
        category = 'Popups',
        bindings = {
            { key = 'R', action = wk.cycle_corner_pos(), desc = 'Cycle positions' },
            { key = 'A', action = wk.cycle_stacking(),   desc = 'Cycle stacking'  },
            { key = 'V', action = wk.opacity('up'),      desc = 'Opacity up'      },
            { key = 'Y', action = wk.opacity('down'),    desc = 'Opacity down'    },
        },
    },
    -- {
    --     category = 'Clipboard',
    --     bindings = {
    --         { key = 'c', action = wk.send_keys({'cmd'}, 'c'), desc = 'Copy'  },
    --         { key = 'x', action = wk.send_keys({'cmd'}, 'x'), desc = 'Cut'   },
    --         { key = 'v', action = wk.send_keys({'cmd'}, 'v'), desc = 'Paste' },
    --     },
    -- },
    {
        category = 'Brightness',
        bindings = {
            { key = 'z', action = screens.brightness('up'),   desc = 'Up'    },
            { key = 'j', action = screens.brightness('down'), desc = 'Down'  },
            { key = 'P', action = screens.print_brightness(), desc = 'Print' },
        },
    },
    {
        category = 'Misc',
        bindings = {
            { key = 'Z',      action = wk.send_keys({'cmd'}, '='), desc = 'Zoom in'     },
            { key = 'J',      action = wk.send_keys({'cmd'}, '-'), desc = 'Zoom out'    },
            { key = 'X',      action = wifi.toggle_wifi(),         desc = 'Toggle wifi' },
            { key = 'escape', action = wk.quit(),                  desc = 'Cancel'      },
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
            { key = ']', action = wk.send_keys({'cmd'}, ']'),                  desc = 'Forward' },
            { key = '[', action = wk.send_keys({'cmd'}, '['),                  desc = 'Back'    },

            -- { key = 'e', action = wk.send_keys({}, 'pageup'),                  desc = 'Up'      },
            -- { key = 'd', action = wk.send_keys({}, 'pagedown'),                desc = 'Down'    },
            -- { key = 'E', action = wk.send_keys({}, 'home'),                    desc = 'Top'     },
            -- { key = 'D', action = wk.send_keys({}, 'end'),                     desc = 'Bottom'  },
            -- { key = 'R', action = wk.send_keys({'cmd'}, 'r'),                  desc = 'Reload'  },
            -- { key = '/', action = { wk.send_keys({'cmd'}, 'f'), wk.insert() }, desc = 'Search'  },

        },
    },
    {
        category = 'Tabs',
        bindings = {
            -- { key = 'h', action = wk.send_keys({'ctrl'}, 'end'),  desc = 'Left'  },
            -- { key = ';', action = wk.send_keys({'ctrl'}, 'home'), desc = 'Right' },
            -- { key = 'm', action = wk.send_keys({'cmd'}, 't'),     desc = 'Open'  },

            { key = 'h', action = wk.send_keys({'ctrl'}, 'pageup'),                     desc = 'Left'            },
            { key = ';', action = wk.send_keys({'ctrl'}, 'pagedown'),                   desc = 'Right'           },
            { key = 'H', action = wk.send_keys({'ctrl', 'shift'}, 'pageup'),            desc = 'Swap with left'  },
            { key = ':', action = wk.send_keys({'ctrl', 'shift'}, 'pagedown'),          desc = 'Swap with right' },
            { key = 'M', action = wk.send_keys({'cmd', 'shift'}, 't'),                  desc = 'Re-open closed'  },
            { key = '/', action = { wk.send_keys({'cmd', 'shift'}, 'a'), wk.insert() }, desc = 'Search tabs'     },
        },
    },
    {
        category = 'Misc',
        bindings = {
            { key = 'b',      action = wk.send_keys({'cmd'}, 'd'), desc = 'Add bookmark' },
            { key = 'P',      action = wk.send_keys({'cmd'}, 'h'), desc = 'Open history' },
            { key = 'return', action = wk.send_keys({}, 'return'), desc = 'Confirm'      },
        },
    },
}


-- Kitty bindings.
--------------------------------------------------------------------------------
M.apps.kitty = {
    {
        category = 'Scrollback',
        bindings = {
            { key = 'e', action = wk.send_keys({'shift'}, 'pageup'),   desc = 'Page up'   },
            { key = 'd', action = wk.send_keys({'shift'}, 'pagedown'), desc = 'Page down' },
        },
    },
    {
        category = 'Splits',
        bindings = {
            { key = 'i', action = wk.send_keys({'ctrl', 'alt'}, 'up'),             desc = 'Up'           },
            { key = 'k', action = wk.send_keys({'ctrl', 'alt'}, 'down'),           desc = 'Down'         },
            { key = 'l', action = wk.send_keys({'ctrl', 'alt'}, 'right'),          desc = 'Right'        },
            { key = 't', action = wk.send_keys({'ctrl', 'alt'}, 'left'),           desc = 'Left'         },
            { key = 'I', action = wk.send_keys({'ctrl', 'alt', 'shift'}, 'up'),    desc = 'Resize up'    },
            { key = 'K', action = wk.send_keys({'ctrl', 'alt', 'shift'}, 'down'),  desc = 'Resize down'  },
            { key = 'L', action = wk.send_keys({'ctrl', 'alt', 'shift'}, 'right'), desc = 'Resize right' },
            { key = 'T', action = wk.send_keys({'ctrl', 'alt', 'shift'}, 'left'),  desc = 'Resize left'  },
            { key = 'm', action = wk.send_keys({'cmd', 'ctrl', 'alt'}, 'm'),       desc = 'New split'    },
            { key = 'W', action = wk.send_keys({'cmd', 'shift'}, 'd'),             desc = 'Close'        },

            -- { key = 'M', action = wk.send_keys({'cmd', 'ctrl', 'alt', 'shift'}, 'm'),                   desc = 'New window'   },
            -- { key = 'D', action = { wk.send_keys({'cmd', 'ctrl', 'alt', 'shift'}, 'w'), wk.refresh() }, desc = 'Detach split' },

        },
    },
    {
        category = 'Tabs',
        bindings = {
            { key = ';', action = wk.send_keys({'ctrl'}, 'pageup'),   desc = 'Next'     },
            { key = 'h', action = wk.send_keys({'ctrl'}, 'pagedown'), desc = 'Previous' },
        },
    },
    {
        category = 'Layout',
        bindings = {
            { key = 'R', action = wk.send_keys({'cmd', 'ctrl', 'alt'}, 'p'),          desc = 'Rotate splits' },
            { key = 'r', action = wk.send_keys({'cmd', 'ctrl', 'alt', 'shift'}, 'p'), desc = 'Next layout'   },
        },
    },
}

return M
