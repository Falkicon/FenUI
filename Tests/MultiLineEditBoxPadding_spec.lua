-- luacheck: globals describe it setup assert FenUI UIParent
describe("FenUI MultiLineEditBox padding", function()
    setup(function()
        require("Core.FenUI")
        require("Utils.Utils")
        require("Utils.UI")
        require("Core.Tokens")
        require("Core.BlizzardBridge")
        require("Core.ThemeManager")
        require("Widgets.ScrollBar")
        require("Widgets.Layout")
        require("Widgets.Containers")
        require("Widgets.MultiLineEditBox")
    end)

    local function inset(box)
        local _, _, _, x, y = box.scrollFrame:GetPoint(1)
        return x, -y
    end

    it("insets its text by spacingInset", function()
        local x, y = inset(FenUI:CreateMultiLineEditBox(UIParent))
        assert.is_equal(FenUI:GetSpacing("spacingInset"), x)
        assert.is_equal(8, y)
    end)

    it("takes a padding in pixels or as a token", function()
        assert.is_equal(12, (inset(FenUI:CreateMultiLineEditBox(UIParent, { padding = 12 }))))
        assert.is_equal(4, (inset(FenUI:CreateMultiLineEditBox(UIParent, { padding = "spacingTight" }))))
    end)
end)
