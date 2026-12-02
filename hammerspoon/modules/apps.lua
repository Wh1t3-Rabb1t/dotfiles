local M = {}

local state = require('state')
local conf  = require('config')


-- Sort list of running apps.
--
-- Returns:
--   running_apps (table):  Sorted array containing all running apps
--------------------------------------------------------------------------------
local function sort_apps()
    local running_apps = hs.application.runningApplications()

    table.sort(running_apps, function(a, b)
        return a:name() < b:name()
    end)

    return running_apps
end


-- Get all open windows of each running app.
--
-- Parameters:
--   app (table):  hs.application
--
-- Returns:
--   app_wins (table):  Array containing all open windows
--   false    (bool):   No windows are open
--------------------------------------------------------------------------------
local function get_app_wins(app)
    if not app or conf.disallowed_apps[app:name()] then
        return false
    end

    local app_wins = {}

    for _, win in ipairs(app:allWindows()) do
        if win:isStandard() and win:isVisible() then
            app_wins[#app_wins+1] = win
        end
    end

    if #app_wins > 0 then
        return app_wins
    else
        return false
    end
end


--------------------------------------------------------------------------------
-- Init module.
--
-- Calls:
--   sort_apps()
--   get_app_wins()
--
-- State changes:
--   state.apps
--------------------------------------------------------------------------------
function M.init()
    local apps = {
        list = {}
    }

    local sorted_apps = sort_apps()

    for _, app in ipairs(sorted_apps) do
        local app_wins = get_app_wins(app)

        if app_wins then
            apps.list[#apps.list+1] = app

            apps[app:name()] = {
                idx     = 1,
                wins    = app_wins,
                -- watcher = create_watcher(app),
            }

            -- -- Init/start watchers
            -- if util.tbl(state.apps[app:name()]) then
            --     state.apps[app:name()].watcher:start({
            --         hs.uielement.watcher.focusedWindowChanged,
            --     })
            -- end

        end
    end

    if #apps.list > 0 then
        state.apps = apps
    end
end

return M


-- --------------------------------------------------------------------------------
-- local function create_watcher(app)
--     local watcher = app:newWatcher(function(element, event)
--         if event == 'AXFocusedWindowChanged' then
--             -- hs.timer.usleep(1000)
--
--             local apps  = hs.application.runningApplications()
--             local count = 0
--
--             for _, running_app in ipairs(apps) do
--                 for _, win in ipairs(running_app:allWindows()) do
--                     if win:isStandard() and win:isVisible() then
--                         count = count + 1
--                     end
--                 end
--             end
--
--             if count ~= #state.windows.wins then
--                 -- Signal to the eventtap that state needs to be re-built
--                 state.menu.initialized = false
--
--                 print('state invalid')
--             end
--
--         end
--     end)
--
--     watcher:start({
--         hs.uielement.watcher.focusedWindowChanged,
--     })
--
--     return watcher
-- end
