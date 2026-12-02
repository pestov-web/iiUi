local function noop() end
CreateFrame = function() return { RegisterEvent = noop, SetScript = noop } end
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
