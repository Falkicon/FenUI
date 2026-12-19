-- luacheck: globals describe it setup assert FenUI CreateFrame UIParent
describe("FenUI VirtualList", function()
    setup(function()
        require("Core.FenUI")
        require("Utils.Utils")
        require("Core.Tokens")
        require("Core.BlizzardBridge")
        require("Core.ThemeManager")
        require("Widgets.ScrollBar")
        require("Widgets.VirtualList")
    end)

    local function filledWhileHidden()
        local list = FenUI:CreateVirtualList(UIParent, { itemHeight = 20 })
        list.scrollFrame:SetSize(0, 0)
        list:SetItems({ { key = "a", text = "A" }, { key = "b", text = "B" } })
        list.scrollFrame:SetSize(180, 100)
        return list
    end

    it("sizes its rows when shown after items were set while hidden", function()
        local list = filledWhileHidden()
        list.scrollFrame:GetScript("OnShow")(list.scrollFrame)
        assert.is_equal(2, #list.visibleRows)
        assert.is_equal(180, list.visibleRows[1]:GetWidth())
    end)

    it("sizes its rows when the viewport resizes", function()
        local list = filledWhileHidden()
        list.scrollFrame:GetScript("OnSizeChanged")(list.scrollFrame, 180, 100)
        assert.is_equal(180, list.visibleRows[2]:GetWidth())
    end)
end)
