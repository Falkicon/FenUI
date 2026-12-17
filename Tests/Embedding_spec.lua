-- Several addons embed FenUI: each copy's files run in turn against one global.
-- luacheck: globals describe it before_each after_each assert FenUI UIParent debugstack
describe("FenUI embedded copies", function()
    local originalDebugstack

    local function files()
        local list = {}
        for line in io.lines("FenUI.xml") do
            local file = line:match('<Script file="([^"]+)"')
            if file then
                list[#list + 1] = (file:gsub("\\", "/"))
            end
        end
        return list
    end

    -- Load a whole copy, as the client does for one addon
    local function load(addon, version)
        _G.debugstack = function()
            return "Interface/AddOns/" .. addon .. "/Libs/FenUI/Core/FenUI.lua:1: in main chunk"
        end
        for _, file in ipairs(files()) do
            local handle = assert(io.open(file, "r"))
            local source = handle:read("*a")
            handle:close()
            if file == "Core/FenUI.lua" then
                local count
                source, count = source:gsub('local VERSION = "[%d%.]+"', 'local VERSION = "' .. version .. '"')
                assert(count == 1, "VERSION line not found")
            end
            assert(loadstring(source, "@" .. file))()
        end
    end

    local function path(addon)
        return "Interface\\AddOns\\" .. addon .. "\\Libs\\FenUI"
    end

    before_each(function()
        originalDebugstack = _G.debugstack
        _G.FenUI = nil
        load("First", "3.1.0")
        FenUI:RegisterTheme("Mine", { tokens = { surfacePanel = "myColor" } })
        FenUI.Tokens.colors.myColor = { 0.1, 0.2, 0.3, 1 }
    end)

    after_each(function()
        _G.debugstack = originalDebugstack
    end)

    for _, version in ipairs({ "3.1.0", "3.0.9", "2.10.0" }) do
        it("ignores a later copy at " .. version, function()
            local tokens, themes, createPanel, mixin = FenUI.Tokens, FenUI.Themes, FenUI.CreatePanel, FenUI.PanelMixin
            load("Second", version)
            assert.is_equal("3.1.0", FenUI.VERSION)
            assert.is_equal(path("First"), FenUI.ADDON_PATH)
            assert.is_equal(tokens, FenUI.Tokens)
            assert.is_equal(themes, FenUI.Themes)
            assert.is_equal(createPanel, FenUI.CreatePanel)
            assert.is_equal(mixin, FenUI.PanelMixin)
        end)
    end

    it("lets a newer copy take over and keeps the shared state", function()
        local panel = FenUI:CreatePanel(UIParent, { title = "T" })
        local calls = 0
        FenUI:OnThemeChanged(function()
            calls = calls + 1
        end)
        FenUI:SetGlobalTheme("Mine")
        local createPanel = FenUI.CreatePanel

        load("Second", "3.10.0") -- Newer than 3.1.0 only when compared as numbers

        assert.is_equal("3.10.0", FenUI.VERSION)
        assert.is_equal(path("Second"), FenUI.ADDON_PATH)
        assert.is_true(createPanel ~= FenUI.CreatePanel)
        assert.is_true(FenUI.ThemeManager:Exists("Mine"))
        assert.is_equal("Mine", FenUI:GetGlobalTheme())
        assert.is_equal(0.1, (FenUI:GetColor("surfacePanel")))
        assert.is_true(FenUI:IsThemedFrame(panel))
        assert.is_equal(panel, FenUI.registeredFrames[panel.fenUIFrameId].frame)

        FenUI:SetGlobalTheme("Default")
        assert.is_equal(2, calls)
        assert.is_equal("Default", panel.fenUITheme)
    end)

    it("registers its own theme callbacks once, however many copies load", function()
        local function count()
            local n = 0
            for _ in pairs(FenUI.themeChangeCallbacks) do
                n = n + 1
            end
            return n
        end
        local before = count()
        load("Second", "3.2.0")
        assert.is_equal(before, count())
    end)

    it("checks skipLoad in every file", function()
        for _, file in ipairs(files()) do
            local handle = assert(io.open(file, "r"))
            local source = handle:read("*a")
            handle:close()
            assert.is_truthy(source:find("if FenUI.skipLoad then\n", 1, true), file .. " has no skipLoad check")
        end
    end)
end)
