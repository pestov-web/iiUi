local function noop() end
local frame
CreateFrame = function()
    frame = { RegisterEvent = noop, UnregisterEvent = noop, SetScript = function(self, _, handler) self.event = handler end }
    return frame
end
InCombatLockdown = function() return false end
GetPhysicalScreenSize = function() return 1920, 1080 end

local cvars = { uiScale = "0.9", useUiScale = "0" }
C_CVar = {
    GetCVar = function(key) return cvars[key] end,
    SetCVar = function(key, value) cvars[key] = tostring(value) end,
}
iiUiDB, iiUiCharacterDB, SlashCmdList = {}, {}, {}
local ns = {}
ns.Register = function(_, init) init("iiUi", ns) end
assert(loadfile("iiUi/Modules/aSettings/aSettings.lua"))("iiUi", ns)

SlashCmdList.IIUISCALE("on")
assert(iiUiDB.UIScale and cvars.useUiScale == "1")
assert(iiUiDB.previousUIScale.scale == "0.9")

iiUiCharacterDB = {}
assert(ns.applyScale())
assert(cvars.useUiScale == "1" and iiUiDB.previousUIScale.scale == "0.9")

SlashCmdList.IIUISCALE("off")
assert(cvars.uiScale == "0.9" and cvars.useUiScale == "0")
assert(iiUiDB.UIScale == false and iiUiDB.previousUIScale == nil)

SlashCmdList.IIUISCALE("on")
SlashCmdList = {}
ns.Register = noop
assert(loadfile("iiUi/Modules/aSettings/aSettings.lua"))("iiUi", ns)
frame:event("PLAYER_LOGIN")
assert(SlashCmdList.IIUISCALE == nil)
assert(cvars.uiScale == "0.9" and cvars.useUiScale == "0")
assert(iiUiDB.UIScale == true and iiUiDB.previousUIScale == nil)
