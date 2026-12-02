local M = {}

-- Sanitize screenshot name, leaving only alphanumeric chars.
--
-- Returns:
--   (string):  File path
--------------------------------------------------------------------------------
local function sanitize_name(path)
    return path:gsub("%s+", "-")
end


-- Rename screenshot (move).
--
-- Parameters:
--   file     (string):  Original file name
--   new_file (string):  Sanitized file name
--------------------------------------------------------------------------------
local function rename_screenshot(file, new_file)
    if os.rename(file, new_file) then
        local screenshot_dir = os.getenv('HOME') .. '/Desktop/screenshots/'
        local destination    = screenshot_dir .. new_file:match("([^/]+)$")

        os.rename(new_file, destination)
    end
end


--------------------------------------------------------------------------------
-- Move screenshots to target directory.
--
-- Parameters:
--   files (table):  os directory
--
-- Calls:
--   sanitize_name()
--   rename_screenshot()
--------------------------------------------------------------------------------
function M.move_screenshots(files)
    for _, file in ipairs(files) do
        if file:match('Screenshot') then
            hs.timer.doAfter(0.5, function()
                local new_file = sanitize_name(file)

                rename_screenshot(file, new_file)
            end)
        end
    end
end

return M
