--- Test that FocusIn events which were already superseded by a newer focus
-- request do not make client.focus and the X11 input focus disagree.
-- See https://github.com/awesomeWM/awesome/issues/4135.

local runner = require("_runner")
local awful = require("awful")
local gtimer = require("gears.timer")

-- These are races, so try more than once.
local ROUNDS = 10

-- Run the helper and return the window which has the X11 input focus. This
-- intentionally blocks awesome, so that it cannot handle any events meanwhile.
local function x11_focus(steal_for)
    local pipe = assert(io.popen("./test-focus-stale " .. (steal_for or "")))
    local window = tonumber(pipe:read("*a"))
    pipe:close()
    return assert(window, "test-focus-stale failed")
end

local function find_by_window(window)
    for _, c in ipairs(client.get()) do
        if c.window == window then
            return c
        end
    end
end

local function assert_in_sync()
    local expected = find_by_window(x11_focus())
    assert(client.focus == expected, string.format(
        "client.focus is %s, but the X11 input focus is on %s",
        tostring(client.focus), tostring(expected)))
end

local c1, c2, c3

local steps = {
    function(count)
        if count == 1 then
            for _ = 1, 3 do
                awful.spawn("xterm")
            end
        elseif #client.get() == 3 then
            local clients = client.get()
            c1, c2, c3 = clients[1], clients[2], clients[3]
            return true
        end
    end,
}

for _ = 1, ROUNDS do
    -- Focus a client and unfocus it again before its FocusIn event is handled.
    -- The event must not bring back client.focus.
    table.insert(steps, function(count)
        if count == 1 then
            client.focus = nil
        elseif count == 2 then
            client.focus = c1
            gtimer.start_new(0, function()
                client.focus = nil
                return false
            end)
        elseif count == 4 then
            assert_in_sync()
            assert(client.focus == nil)
            return true
        end
    end)

    -- A client takes the focus and awesome sends a focus request before it
    -- learns about this. The server ignores that request, because its timestamp
    -- is too old. Thus, the FocusIn event must not be ignored.
    table.insert(steps, function(count)
        if count == 1 then
            client.focus = c3
        elseif count == 2 then
            assert(x11_focus(c2.window) == c2.window)
            client.focus = c1
        elseif count == 4 then
            assert_in_sync()
            return true
        end
    end)
end

runner.run_steps(steps)

-- vim: filetype=lua:expandtab:shiftwidth=4:tabstop=8:softtabstop=4:textwidth=80
