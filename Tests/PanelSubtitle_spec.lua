-- luacheck: globals describe it setup assert FenUI UIParent
describe("FenUI Panel subtitle", function()
    setup(function()
        require("Core.FenUI")
        require("Utils.Utils")
        require("Utils.UI")
        require("Core.Tokens")
        require("Core.BlizzardBridge")
        require("Core.ThemeManager")
        require("Widgets.Layout")
        require("Widgets.Panel")
    end)

    local function safeZoneTop(panel)
        local _, _, _, _, y = panel:GetSafeZone():GetPoint(1)
        return -y
    end

    it("starts the safe zone below the subtitle", function()
        local plain = FenUI:CreatePanel(UIParent, { title = "T" })
        local panel = FenUI:CreatePanel(UIParent, { title = "T", subtitle = "S" })
        assert.is_equal("S", panel:GetSubtitle())
        assert.is_equal(safeZoneTop(plain) + FenUI:GetLayout("subtitleHeight"), safeZoneTop(panel))

        local _, relativeTo, _, _, y = panel.subtitleText:GetPoint(1)
        assert.is_equal(panel, relativeTo)
        assert.is_true(-y + 11 < safeZoneTop(panel)) -- fontSmall is 11px
    end)

    it("gives the space back when the subtitle is cleared", function()
        local panel = FenUI:CreatePanel(UIParent, { title = "T" })
        local before = safeZoneTop(panel)
        panel:SetSubtitle("S")
        assert.is_true(safeZoneTop(panel) > before)
        panel:SetSubtitle("")
        assert.is_equal(before, safeZoneTop(panel))
        assert.is_equal(2, panel:GetSafeZone():GetNumPoints())
    end)
end)
