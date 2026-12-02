local function noop() end
local panel = {}
local font = { SetPoint = noop, SetText = noop, GetStringWidth = function() return 20 end }
function panel:SetScript(event, handler) self[event] = handler end
panel.SetPoint, panel.SetHeight, panel.SetWidth = noop, noop, noop
panel.EnableMouse, panel.RegisterEvent = noop, noop
panel.CreateFontString = function() return font end
CreateFrame = function() return panel end
local nativeCoords = { Hide = function(self) self.hidden = true end }
MinimapCluster = { MinimapContainer = { PlayerCoords = nativeCoords } }
UnitClass = noop
RAID_CLASS_COLORS = {}
iiUiStatsDB, SlashCmdList = { showClock = false, showCoords = false }, {}
GetNetStats = function() return 0, 0, 30, 40 end
GetFramerate = function() return 60 end
GetInventoryItemDurability = function() return 50, 100 end
GetInventoryItemLink = noop
GetInventoryItemID = function() return 42 end
INVSLOT_FIRST_EQUIPPED, INVSLOT_LAST_EQUIPPED = 1, 1
issecretvalue = function() return false end
local requests = 0
C_Item = { RequestLoadItemDataByID = function(id)
    assert(id == 42)
    requests = requests + 1
end }
UpdateAddOnMemoryUsage = noop
C_AddOns = { GetNumAddOns = function() return 0 end }
GameTooltip = { SetOwner = noop, ClearLines = noop, AddDoubleLine = noop, Show = noop }
GameTooltip.IsOwned = function(_, frame) return frame == panel end
GameTooltip.IsShown = function() return true end

local ns = { Register = function(_, initialize) initialize() end }
assert(loadfile("iiUi/Modules/LynStats/LynStats.lua"))("iiUi", ns)
assert(nativeCoords.hidden)
panel:OnEnter()
assert(requests == 1)
panel:OnEvent("ITEM_DATA_LOAD_RESULT", 42, false)
assert(requests == 1)
panel:OnEvent("UPDATE_INVENTORY_DURABILITY")
assert(requests == 2)
