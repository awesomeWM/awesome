---------------------------------------------------------------------------
-- @copyright 2026 Mehmet Yağız Maktav
---------------------------------------------------------------------------

local gobject = require("gears.object")

-- luacheck: globals button
_G.button = setmetatable({
    set_index_miss_handler = function() end,
    set_newindex_miss_handler = function() end
}, {
    __call = function()
        local ret = gobject()
        ret._private = {}
        return ret
    end
})

local abutton = require("awful.widget.button")
local cairo = require("lgi").cairo

local svg = [[<?xml version="1.0" encoding="UTF-8" standalone="no"?>]]
    .. [[<svg xmlns="http://www.w3.org/2000/svg" width="32" height="16">]]
    .. [[<rect width="32" height="16" fill="#ff0000"/></svg>]]

describe("awful.widget.button", function()
    it("accepts a cairo surface", function()
        local img = cairo.ImageSurface(cairo.Format.ARGB32, 20, 10)
        local w = abutton { image = img }
        assert.is.equal(img, w._private.image)
        assert.is.equal(20, w._private.default.width)
        assert.is.equal(10, w._private.default.height)
    end)

    it("accepts SVG data as a string", function()
        local w = abutton { image = svg }
        local img = w._private.image
        assert.is_not_nil(img)
        assert.is.equal(32, img.width)
        assert.is.equal(16, img.height)
        assert.is.equal(32, w._private.default.width)
        assert.is.equal(16, w._private.default.height)
    end)

    it("accepts an rsvg handle", function()
        local Rsvg = require("lgi").Rsvg
        local handle = Rsvg.Handle.new_from_data(svg)
        local w = abutton { image = handle }
        local img = w._private.image
        assert.is_not_nil(img)
        assert.is.equal(32, img.width)
        assert.is.equal(16, img.height)
    end)

    it("updates the image with set_image", function()
        local w = abutton { image = cairo.ImageSurface(cairo.Format.ARGB32, 20, 10) }
        w:set_image(svg)
        assert.is.equal(32, w._private.image.width)
        assert.is.equal(16, w._private.image.height)
    end)
end)

-- vim: filetype=lua:expandtab:shiftwidth=4:tabstop=8:softtabstop=4:textwidth=80
