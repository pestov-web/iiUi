local initialize
local ns = { Register = function(id, callback)
    assert(id == "filter")
    initialize = callback
end }
UIParent = {}
UnitClass = function() return "Druid", "DRUID" end
assert(loadfile("iiUi/Modules/iiFilter/iiFilter.lua"))("iiUi", ns)
initialize()

local function check(unit, expectedFilter, spellID, expectedY)
    local slots = {}
    local auras = {}
    function auras:AddSlot(filter, options)
        assert(filter == expectedFilter)
        slots[#slots + 1] = {
            spells = options.candidateFilters.includeSpellIDs,
            ClearAllPoints = function() end,
            SetPoint = function(self, point, parent, relativePoint, x, y)
                assert(point == "CENTER" and parent == UIParent and relativePoint == "CENTER")
                assert(y == expectedY)
                self.x = x
            end,
        }
        return #slots
    end
    function auras:GetAuraSlotFrame(key) return slots[key] end
    local frame = { CreateAurasElement = function() return auras end }
    assert(ns.AddFilterAuras(frame, unit, unit == "target" and auras or nil) == auras)
    assert(#slots == 2 and slots[1].spells[spellID])
    assert(slots[1].x < 0 and slots[1].x == -slots[2].x)
end

check("player", "HELPFUL", 16870, 38)
check("target", "HARMFUL|PLAYER", 8921, -12)
assert(ns.AddFilterAuras({}, "focus") == nil)
