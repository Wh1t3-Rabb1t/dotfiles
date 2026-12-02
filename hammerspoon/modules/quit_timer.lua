local M = {}

local _cmd_q_delay = 0.75
local _cmd_q_timer = nil
local _cmd_q_alert = nil


-- Cleanup.
--
-- State changes:
--   _cmd_q_timer
--   _cmd_q_alert
--------------------------------------------------------------------------------
local function cmd_q_cleanup()
    hs.alert.closeSpecific(_cmd_q_alert)

    _cmd_q_timer = nil
    _cmd_q_alert = nil
end


--------------------------------------------------------------------------------
-- Stop quit timer.
--
-- Calls:
--   cmd_q_cleanup()
--
-- State changes:
--   _cmd_q_timer
--------------------------------------------------------------------------------
function M.stop_cmd_q()
    if _cmd_q_timer then
        _cmd_q_timer:stop()

        cmd_q_cleanup()

        hs.alert('Cancelled', 0.5)
    end
end


--------------------------------------------------------------------------------
-- Start quit timer.
--
-- Calls:
--   cmd_q_cleanup()
--
-- State changes:
--   _cmd_q_timer
--   _cmd_q_delay
--   _cmd_q_alert
--------------------------------------------------------------------------------
function M.start_cmd_q()
    local app = hs.application.frontmostApplication()

    _cmd_q_timer = hs.timer.doAfter(
        _cmd_q_delay,
        function()
            app:kill()
            cmd_q_cleanup()
        end
    )
    _cmd_q_alert = hs.alert('Hold to Quit: ' .. app:name(), true)
end

return M
