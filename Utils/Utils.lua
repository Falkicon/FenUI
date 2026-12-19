--------------------------------------------------------------------------------
-- FenUI.Utils
-- Main namespace and loader for modular utilities.
--------------------------------------------------------------------------------

if FenUI.skipLoad then
	return -- A copy at least this new is loaded (Core/FenUI.lua)
end

FenUI.Utils = FenUI.Utils or {}
local Utils = FenUI.Utils

-- Simple version tracking for the utils library
Utils.VERSION = "1.0.0"

--- Returns the utils module
---@return table
function FenUI:GetUtils()
	return self.Utils
end

return Utils
