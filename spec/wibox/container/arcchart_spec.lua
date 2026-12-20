---------------------------------------------------------------------------
-- @author Uli Schlachter
-- @copyright 2017 Uli Schlachter
---------------------------------------------------------------------------

local arcchart = require("wibox.container.arcchart")
local utils = require("wibox.test_utils")
local base = require("wibox.widget.base")

describe("wibox.container.arcchart", function()
    it("common interfaces", function()
        utils.test_container(arcchart())
    end)

    it("applies paddings before a single side", function()
        -- `pairs()` order is random across runs, so this only failed some of
        -- the time before `paddings` was applied first.
        local widget = base.make_widget_declarative {
            top_padding = 30,
            paddings    = 10,
            widget      = arcchart,
        }

        assert.is.equal(30, widget._private.paddings.top)
        assert.is.equal(10, widget._private.paddings.left)
    end)
end)

-- vim: filetype=lua:expandtab:shiftwidth=4:tabstop=8:softtabstop=4:textwidth=80
