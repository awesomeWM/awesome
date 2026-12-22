--- Tests for _NET_FRAME_EXTENTS

local runner = require("_runner")
local test_client = require("_client")
local titlebar = require("awful.titlebar")
local beautiful = require("beautiful")

local c

local function set_titlebars(sizes)
    for _, position in ipairs { "left", "right", "top", "bottom" } do
        titlebar(c, { position = position, size = sizes[position] })
    end
end

-- The property lists the left, right, top and bottom sizes, in this order.
local function wait_for_frame_extents(left, right, top, bottom)
    local expected = string.format("%d, %d, %d, %d", left, right, top, bottom)

    return function()
        local file = io.popen("xprop -notype -id " .. c.window .. " _NET_FRAME_EXTENTS")
        local result = file:read("*all")
        file:close()

        local value = result:match("= ([%d, ]+)")

        if value == expected then
            return true
        end
        print(string.format("Got _NET_FRAME_EXTENTS = '%s', expected '%s'", value, expected))
    end
end

local steps = {
    function(count)
        if count == 1 then
            test_client()
        end

        c = client.get()[1]

        if c then
            c.border_width = 2
            set_titlebars { left = 3, right = 4, top = 20, bottom = 5 }
            return true
        end
    end,
    wait_for_frame_extents(5, 6, 22, 7),

    -- The titlebars (and, by default, the border) are hidden in fullscreen.
    function()
        c.fullscreen = true
        assert(c.border_width == 0)
        return true
    end,
    wait_for_frame_extents(0, 0, 0, 0),

    -- Changing a titlebar in fullscreen does not make it visible.
    function()
        titlebar(c, { position = "top", size = 30 })
        return true
    end,
    wait_for_frame_extents(0, 0, 0, 0),

    -- The titlebars are back when leaving fullscreen.
    function()
        c.fullscreen = false
        assert(c.border_width == 2)
        return true
    end,
    wait_for_frame_extents(5, 6, 32, 7),

    -- The border is still there in fullscreen when the theme asks for it.
    function()
        beautiful.fullscreen_hide_border = false
        c.fullscreen = true
        assert(c.border_width == 2)
        return true
    end,
    wait_for_frame_extents(2, 2, 2, 2),
}

runner.run_steps(steps)

-- vim: filetype=lua:expandtab:shiftwidth=4:tabstop=8:softtabstop=4:textwidth=80
