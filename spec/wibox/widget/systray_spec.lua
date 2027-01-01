---------------------------------------------------------------------------
-- @author Uli Schlachter
-- @copyright 2020 Uli Schlachter
---------------------------------------------------------------------------

local unpack = unpack or table.unpack -- luacheck: globals unpack (compatibility with Lua 5.1)

local systray_widget = nil
local drawable_mock = {
    _set_systray_widget = function(widget)
        assert(systray_widget == nil)
        assert(widget ~= nil)
        systray_widget = widget
    end
}
local beautiful_mock = {}
package.loaded["wibox.drawable"] = drawable_mock
package.loaded.beautiful = beautiful_mock

local num_systray_icons
local systray_arguments
_G.awesome = {
    connect_signal = function() end,
    systray = function(first_arg, ...)
        if first_arg then
            assert(systray_arguments == nil) -- May only be called once
            systray_arguments = { first_arg, ... }
        end
        return num_systray_icons
    end
}
_G.screen = {
    connect_signal = function() end
}

local systray = require("wibox.widget.systray")

require("wibox.test_utils") -- For assert.widget_fit
require("wibox.widget.base").rect_to_device_geometry = function() return 0, 0, 0, 0 end

describe("wibox.widget.systray", function()
    local widget = nil
    before_each(function()
        widget = systray()
        assert(widget == systray_widget)
    end)

    local context = { wibox = { drawin = true } }
    local cr = { user_to_device_distance = function() return 1, 0 end }

    local function test_systray(available_size, expected_size, expected_base, expected_rows)
        systray_arguments = nil
        local spacing = beautiful_mock.systray_icon_spacing or 0

        assert.widget_fit(widget, available_size, expected_size)
        widget:draw(context, cr, unpack(available_size))
        assert.is.near(systray_arguments[4], expected_base, 0.000001)
        assert.is.same(systray_arguments, {
                           true, 0, 0, systray_arguments[4],
                           true, '#000000', false, spacing,
                           expected_rows or 1
                       })
    end

    describe("no spacing", function()
        it("no icons", function()
            num_systray_icons = 0
            test_systray({ 100, 10 }, { 0, 0 }, 10)
            test_systray({ 100, 100 }, { 0, 0 }, 100)
        end)

        it("one icon", function()
            num_systray_icons = 1
            test_systray({ 100, 10 }, { 10, 10 }, 10)
            test_systray({ 100, 100 }, { 100, 100 }, 100)
        end)

        it("two icons", function()
            num_systray_icons = 2
            test_systray({ 100, 10 }, { 20, 10 }, 10)
            test_systray({ 100, 100 }, { 100, 50 }, 100 / 2)
        end)

        it("three icons", function()
            num_systray_icons = 3
            test_systray({ 100, 10 }, { 30, 10 }, 10)
            test_systray({ 100, 100 }, { 99, 33 }, 100 / 3)
        end)
    end)

    describe("10 spacing", function()
        setup(function()
            beautiful_mock.systray_icon_spacing = 10
        end)
        teardown(function()
            beautiful_mock.systray_icon_spacing = nil
        end)

        it("no icons", function()
            num_systray_icons = 0
            test_systray({ 100, 10 }, { 0, 0 }, 10)
            test_systray({ 100, 100 }, { 0, 0 }, 100)
        end)

        it("one icon", function()
            num_systray_icons = 1
            test_systray({ 100, 10 }, { 10, 10 }, 10)
            test_systray({ 100, 100 }, { 100, 100 }, 100)
        end)

        it("two icons", function()
            num_systray_icons = 2
            test_systray({ 100, 10 }, { 30, 10 }, 10)
            -- Okay, so we want to place to icons next to each other in a square
            -- of size 100x100. Between them, there should be 10 pixels of
            -- space. So, we got 90 pixels for the icons, so 45 px per icon.
            test_systray({ 100, 100 }, { 100, 45 }, (100 - 10) / 2)
        end)

        it("three icons", function()
            num_systray_icons = 3
            test_systray({ 100, 10 }, { 50, 10 }, 10)
            test_systray({ 100, 100 }, { 98, 26 }, (100 - 2 * 10) / 3)
        end)
    end)

    describe("max two rows", function()
        setup(function()
            beautiful_mock.systray_max_rows = 2
        end)
        teardown(function()
            beautiful_mock.systray_max_rows = nil
        end)

        describe("no spacing", function()
            it("no icons", function()
                num_systray_icons = 0
                test_systray({ 100, 10 }, { 0, 0 }, 10, 1)
                test_systray({ 100, 100 }, { 0, 0 }, 100, 1)
            end)

            it("one icon", function()
                num_systray_icons = 1
                -- +---+
                -- | 1 |
                -- +---+
                test_systray({ 100, 10 }, { 10, 10 }, 10, 1)
                test_systray({ 100, 100 }, { 100, 100 }, 100, 1)
            end)

            it("two icons", function()
                num_systray_icons = 2
                -- +---+
                -- | 1 |
                -- | 2 |
                -- +---+
                test_systray({ 100, 10 }, { 5, 10 }, 5, 2)
                test_systray({ 100, 100 }, { 50, 100 }, 50, 2)
            end)

            it("three icons", function()
                num_systray_icons = 3
                -- +------+
                -- | 1  3 |
                -- | 2    |
                -- +------+
                test_systray({ 100, 10 }, { 10, 10 }, 5, 2)
                test_systray({ 100, 100 }, { 100, 100 }, 50, 2)
            end)
        end)

        describe("10 spacing", function()
            setup(function()
                beautiful_mock.systray_icon_spacing = 10
            end)
            teardown(function()
                beautiful_mock.systray_icon_spacing = nil
            end)

            it("no icons", function()
                num_systray_icons = 0
                test_systray({ 100, 20 }, { 0, 0 }, 20, 1)
                test_systray({ 100, 100 }, { 0, 0 }, 100, 1)
            end)

            it("one icon", function()
                num_systray_icons = 1
                test_systray({ 100, 20 }, { 20, 20 }, 20, 1)
                test_systray({ 100, 100 }, { 100, 100 }, 100, 1)
            end)

            it("two icons", function()
                num_systray_icons = 2
                test_systray({ 100, 20 }, { 5, 20 }, 5, 2)
                test_systray({ 100, 100 }, { 45, 100 }, 45, 2)
            end)

            it("three icons", function()
                num_systray_icons = 3
                test_systray({ 100, 20 }, { 20, 20 }, 5, 2)
                test_systray({ 100, 100 }, { 100, 100 }, 45, 2)
            end)
        end)
    end)

    describe("addon_area", function()
        local utils = require("wibox.test_utils")
        local matrix = require("gears.matrix")

        local function placed(widget_, x, y, width, height)
            return {
                _widget = widget_,
                _matrix = matrix.create_translate(x, y),
                _width  = width,
                _height = height,
            }
        end

        after_each(function()
            widget.addon_area = nil
            beautiful_mock.systray_icon_spacing = nil
        end)

        it("is not displayed when empty", function()
            num_systray_icons = 2
            assert.is.equal(0, #widget.addon_area:get_children())
            assert.widget_fit(widget, { 100, 10 }, { 20, 10 })
            -- It is placed anyway, so that adding widgets updates the layout.
            assert.widget_layout(widget, { 20, 10 }, {
                placed(widget.addon_area, 20, 0, 0, 10)
            })
        end)

        it("is displayed after the icons", function()
            num_systray_icons = 2
            local w = utils.widget_stub(15, 10)
            widget.addon_area:add(w)
            assert.widget_fit(widget, { 100, 10 }, { 35, 10 })
            assert.widget_layout(widget, { 35, 10 }, {
                placed(widget.addon_area, 20, 0, 15, 10)
            })

            -- The icons only use their own space.
            systray_arguments = nil
            widget:draw(context, cr, 35, 10)
            assert.is.near(systray_arguments[4], 10, 0.000001)
        end)

        it("is displayed without icons", function()
            num_systray_icons = 0
            widget.addon_area:add(utils.widget_stub(15, 10))
            assert.widget_fit(widget, { 100, 10 }, { 15, 10 })
            assert.widget_layout(widget, { 15, 10 }, {
                placed(widget.addon_area, 0, 0, 15, 10)
            })
        end)

        it("uses the icon spacing", function()
            beautiful_mock.systray_icon_spacing = 10
            num_systray_icons = 2
            widget.addon_area:add(utils.widget_stub(15, 10))
            widget.addon_area:add(utils.widget_stub(15, 10))
            assert.widget_fit(widget, { 100, 10 }, { 80, 10 })
            assert.widget_layout(widget, { 80, 10 }, {
                placed(widget.addon_area, 40, 0, 40, 10)
            })
        end)

        it("can be replaced", function()
            num_systray_icons = 1
            local w = utils.widget_stub(15, 10)
            widget.addon_area = w
            assert.is.equal(w, widget.addon_area)
            assert.widget_fit(widget, { 100, 10 }, { 25, 10 })
            assert.widget_layout(widget, { 25, 10 }, {
                placed(w, 10, 0, 15, 10)
            })
        end)
    end)
end)

-- vim: filetype=lua:expandtab:shiftwidth=4:tabstop=8:softtabstop=4:textwidth=80
