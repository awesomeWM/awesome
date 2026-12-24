describe("awful.mouse.resize", function()
    local floating = {}

    package.loaded["awful.placement"] = {}
    package.loaded["awful.layout.suit.floating"] = floating
    package.loaded["beautiful"] = {}
    _G.mousegrabber = {}
    _G.client = {
        connect_signal = function() end,
    }

    local resize = require("awful.mouse.resize")

    -- Call the handler and return the geometry it asked for.
    local function request(hints)
        local result
        local c = {
            screen   = { selected_tag = { layout = floating } },
            geometry = function(_, geo) result = geo end,
        }

        resize._resize_handler(c, "mouse.move", hints)

        return result
    end

    it("keeps a valid geometry as is", function()
        local geo = {x=-10, y=20, width=300, height=400}
        assert.is.same(geo, request(geo))
    end)

    -- See issue #4143. The C code raises an error when the geometry doesn't
    -- fit in the X11 types.
    it("limits the position to the X11 range", function()
        assert.is.same(
            {x=32767, y=-32768, width=300, height=400},
            request {x=32795, y=-32795, width=300, height=400}
        )
    end)

    it("limits the size to the X11 range", function()
        assert.is.same(
            {x=10, y=20, width=65535, height=1},
            request {x=10, y=20, width=65536, height=0}
        )
    end)

    it("ignores the missing values", function()
        assert.is.same({x=32767}, request {x=32795})
    end)
end)

-- vim: filetype=lua:expandtab:shiftwidth=4:tabstop=8:softtabstop=4:textwidth=80
