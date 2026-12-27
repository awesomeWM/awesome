local gmath = require("gears.math")

describe("gears.math", function()
    describe("clamp", function()
        it("keeps a value inside of the range", function()
            assert.is.equal(5, gmath.clamp(5, 1, 10))
            assert.is.equal(-5, gmath.clamp(-5, -10, 10))
        end)

        it("keeps the limits", function()
            assert.is.equal(1, gmath.clamp(1, 1, 10))
            assert.is.equal(10, gmath.clamp(10, 1, 10))
        end)

        it("limits a value outside of the range", function()
            assert.is.equal(1, gmath.clamp(0, 1, 10))
            assert.is.equal(10, gmath.clamp(11, 1, 10))
        end)

        it("ignores a missing value", function()
            assert.is_nil(gmath.clamp(nil, 1, 10))
        end)
    end)
end)

-- vim: filetype=lua:expandtab:shiftwidth=4:tabstop=8:softtabstop=4:textwidth=80
