--- Tests for the client's keep_mapped property

local runner = require("_runner")
local test_client = require("_client")
local ruled = require("ruled")

local tags = screen[1].tags
local c
local signal_count = 0

local function xwininfo(window)
    local file = io.popen("xwininfo -tree -stats -id " .. window)
    local result = file:read("*all")
    file:close()
    return result
end

-- Ask the X server about the client, because awesome always reports the
-- position that the client has while it is visible.
local function get_x11_state()
    local result = xwininfo(c.window)
    local frame = xwininfo(result:match("Parent window id: (0x%x+)"))

    if frame:match("Map State: IsUnMapped") then
        return "unmapped"
    elseif not result:match("Map State: IsViewable") then
        return "mapped without its content"
    end

    local x = tonumber(result:match("Absolute upper%-left X:%s*(%-?%d+)"))
    local y = tonumber(result:match("Absolute upper%-left Y:%s*(%-?%d+)"))
    local width = tonumber(result:match("Width:%s*(%d+)"))
    local height = tonumber(result:match("Height:%s*(%d+)"))

    if x + width <= 0 and y + height <= 0 then
        return "parked"
    end

    -- Titlebars are not visible in fullscreen
    local titlebar_size = c.fullscreen and 0 or select(2, c:titlebar_top())
    local bw = c.border_width
    if x == c.x + bw and y == c.y + bw + titlebar_size then
        return "visible"
    end

    return string.format("unexpected position %d,%d", x, y)
end

local steps = {}

local function add_step(step)
    table.insert(steps, step)
end

-- Run some action and wait for the client to end up in the given state.
local function add_check(name, expected, action)
    add_step(function()
        action()
        return true
    end)

    add_step(function(count)
        local state = get_x11_state()
        if state == expected then
            return true
        end
        if count > 10 then
            error(string.format("%s: client is '%s' instead of '%s'",
                name, state, expected))
        end
    end)
end

-- Spawn a client and wait for it to be managed.
local function add_spawn(class)
    add_step(function(count)
        if count == 1 then
            tags[1]:view_only()
            test_client(class)
        end

        c = client.get()[1]
        return c and c.class == class or nil
    end)
end

local function add_kill()
    add_step(function(count)
        c = nil
        return runner.step_kill_clients(count)
    end)
end

local function show() tags[2]:view_only() end
local function hide() tags[1]:view_only() end

ruled.client.append_rules {
    {
        rule = { class = "hidden_tag" },
        properties = { tag = tags[2], floating = true },
    },
    {
        rule = { class = "hidden_tag_keep_mapped" },
        properties = { tag = tags[2], floating = true, keep_mapped = true },
    },
}

-- Clients are unmapped by default
add_spawn("hidden_tag")
add_check("default, opened on a hidden tag", "unmapped", function()
    assert(c.keep_mapped == false)
    assert(c.first_tag == tags[2])
    assert(not c:isvisible())
end)
add_check("default, shown", "visible", show)
add_check("default, hidden", "unmapped", hide)

-- Change the property while the client is banned
add_check("enabled while banned", "parked", function()
    c:connect_signal("property::keep_mapped", function()
        signal_count = signal_count + 1
    end)
    c.keep_mapped = true
    assert(c.keep_mapped == true)
    assert(signal_count == 1)

    -- Nothing changes, so there should be no signal
    c.keep_mapped = true
    assert(signal_count == 1)
end)
add_check("disabled while parked", "unmapped", function()
    c.keep_mapped = false
    assert(c.keep_mapped == false)
    assert(signal_count == 2)
end)
add_check("shown after being disabled while parked", "visible", show)

-- Change the property while the client is visible
add_check("enabled while visible", "visible", function()
    c.keep_mapped = true
end)
add_check("disabled while visible", "visible", function()
    c.keep_mapped = false
end)
add_kill()

-- The property is also applied if the client was never visible
add_spawn("hidden_tag_keep_mapped")
add_check("opened on a hidden tag", "parked", function()
    assert(c.keep_mapped == true)
    assert(c.first_tag == tags[2])
    assert(not c:isvisible())
end)
add_check("shown for the first time", "visible", show)

-- Parking a client takes away its focus, but doesn't affect its geometry
local geometry
add_check("focused", "visible", function()
    client.focus = c
    assert(client.focus == c)
    geometry = c:geometry()
end)
add_check("hidden", "parked", function()
    hide()
    assert(client.focus ~= c)
end)
add_step(function()
    for k, v in pairs(geometry) do
        assert(c:geometry()[k] == v, k)
    end
    return true
end)

-- It stays parked when its geometry changes
add_check("moved and resized while parked", "parked", function()
    c:geometry { x = 200, y = 150, width = 300, height = 250 }
end)
add_check("border changed while parked", "parked", function()
    c.border_width = 10
end)
add_check("shown after the geometry was changed", "visible", function()
    show()
    assert(c.x == 200)
    assert(c.y == 150)
end)
add_check("fullscreen", "visible", function()
    c.fullscreen = true
end)
add_check("fullscreen while parked", "parked", hide)
add_check("no longer fullscreen while parked", "parked", function()
    c.fullscreen = false
end)

-- Minimized and hidden clients are unmapped
for _, prop in ipairs { "minimized", "hidden" } do
    add_check(prop .. " while parked", "unmapped", function()
        c[prop] = true
    end)
    add_check("not " .. prop .. " on a hidden tag", "parked", function()
        c[prop] = false
    end)
    add_check("shown after being " .. prop, "visible", show)
    add_check(prop .. " while visible", "unmapped", function()
        c[prop] = true
    end)
    add_check(prop .. " and on a hidden tag", "unmapped", hide)
    add_check(prop .. " and on a visible tag", "unmapped", show)
    add_check("not " .. prop .. " on a visible tag", "visible", function()
        c[prop] = false
    end)
    add_check("hidden after being " .. prop, "parked", hide)
end

-- Other ways to get (un)banned
add_check("moved to the selected tag", "visible", function()
    c:move_to_tag(tags[1])
end)
add_check("moved to a hidden tag", "parked", function()
    c:move_to_tag(tags[2])
end)
add_check("sticky", "visible", function()
    c.sticky = true
end)
add_check("no longer sticky", "parked", function()
    c.sticky = false
end)

-- Parked clients can be closed
add_kill()

runner.run_steps(steps)

-- vim: filetype=lua:expandtab:shiftwidth=4:tabstop=8:softtabstop=4:textwidth=80
