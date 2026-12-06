local readable = {}
local calls = {}

package.loaded["gears.table"] = {}
package.loaded["gears.string"] = {}
package.loaded["gears.geometry"] = { rectangle = {} }
package.loaded["gears.color"] = {}
package.loaded["gears.math"] = {}
package.loaded["gears.debug"] = { deprecate = function() end }
package.loaded["gears.filesystem"] = {
    file_readable = function(path)
        table.insert(calls, path)
        return readable[path] == true
    end,
}

_G.awesome = {}

local util = require("awful.util")

local function reset()
    readable = {}
    calls = {}
end

describe("awful.util.geticonpath", function()
    it("checks sized category icons before the directory root", function()
        reset()
        local sized = "/icons/22x22/apps/my-icon.svg"
        local root = "/icons/my-icon.svg"
        readable[sized] = true
        readable[root] = true

        local result = util.geticonpath(
            "my-icon", { "svg" }, { "/icons/" }, "22"
        )

        assert(result == sized, "expected the sized category icon")
        assert(calls[1] == "/icons/22x22/my-icon.svg",
            "expected the direct sized path first")
        assert(calls[2] == sized, "expected the apps category path second")
        for _, path in ipairs(calls) do
            assert(path ~= root, "root icon was checked before the sized match")
        end
    end)

    it("prefers the direct sized path over category subdirectories", function()
        reset()
        local direct = "/icons/22x22/my-icon.svg"
        readable[direct] = true
        readable["/icons/22x22/apps/my-icon.svg"] = true

        local result = util.geticonpath(
            "my-icon", { "svg" }, { "/icons/" }, "22"
        )

        assert(result == direct, "expected the direct sized icon")
        assert(#calls == 1, "expected lookup to stop at the direct sized icon")
    end)

    it("preserves extension order when no size is supplied", function()
        reset()
        local png = "/icons/my-icon.png"
        readable[png] = true

        local result = util.geticonpath(
            "my-icon", { "svg", "png" }, { "/icons/" }
        )

        assert(result == png, "expected the PNG icon")
        assert(calls[1] == "/icons/my-icon.svg",
            "expected SVG to be checked first")
        assert(calls[2] == png, "expected PNG to be checked second")
    end)

    it("returns nil when no icon is readable", function()
        reset()

        local result = util.geticonpath(
            "missing", { "svg" }, { "/icons/" }
        )

        assert(result == nil, "expected no icon path")
        assert(#calls == 1, "expected only the root path without a size")
    end)
end)

-- vim: filetype=lua:expandtab:shiftwidth=4:tabstop=8:softtabstop=4:textwidth=80
