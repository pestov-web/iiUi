local function noop() end
local function widget()
    local methods = { SetSize=noop, SetPoint=noop, SetAllPoints=noop, ClearAllPoints=noop, SetWordWrap=noop, SetMaxLines=noop,
        SetColorTexture=noop, SetStatusBarTexture=noop, SetStatusBarColor=noop, SetReverseFill=noop,
        SetWidth=noop, SetHeight=noop, SetOrientation=noop, SetClipsChildren=noop, SetScript=noop,
        SetFrameStrata=noop, SetClampedToScreen=noop, SetHighlightTexture=noop,
        SetText=noop, SetJustifyH=noop, RegisterEvent=noop, SetVisibility=noop, HookScript=noop, Tag=noop }
    function methods:SetTexture(path) self.texture = path end
    function methods:Hide() self.hidden = true end
    methods.CreateTexture, methods.GetStatusBarTexture, methods.CreateFontString = widget, widget, widget
    return methods
end

CreateFrame = widget
CompactRaidFrameContainer = {}
function CompactRaidFrameContainer:SetParent(parent) self.parent = parent end
Enum = { UnitIncomingHealClampMode = {MissingHealth=1}, TooltipDataType = {Item=1} }
iiUiDB, SlashCmdList, UISpecialFrames = {}, {}, {}
Settings = {
    VarType = { Boolean=1, String=2 }, RegisterVerticalLayoutSubcategory=noop,
    RegisterVerticalLayoutCategory=noop, RegisterProxySetting=noop, RegisterAddOnCategory=noop,
    CreateCheckbox=noop, CreateDropdown=noop,
}
local ns = { RegisterMover = noop }
function ns.Register(_, init) init("iiUi", ns) end
local function loadModule(path)
    assert(loadfile("iiUi/Modules/" .. path))("iiUi", ns)
end

local styles = {}
local partyUnits, partyButtons, partyDriver, partyContainer
function RegisterAttributeDriver(frame, attribute, condition)
    assert(frame == partyContainer and attribute == "state-visibility")
    partyDriver = condition
end
ns.RegisterMover = function(id, _, frame, width, height, point, _, y)
    if id == "party" then
        assert(width == (iiUiDB.showPartyTargets and 326 or 224) and height == 210)
        assert(point == "LEFT" and y == 0)
        partyContainer = frame
    end
end
ns.oUF = {
    RegisterStyle=function(_, name, style) styles[name]=style end,
    SetActiveStyle=noop, SpawnHeader=widget,
    Spawn=function(_, unit)
        partyUnits[#partyUnits + 1] = unit
        local frame = widget()
        frame.SetParent = noop
        frame.SetSize = function(_, width, height)
            assert(width == (unit:match("target$") and 96 or 224) and height == 48)
        end
        frame.SetPoint = function(_, ...) partyButtons[unit] = { ... } end
        return frame
    end,
}
local function checkGroupAuras(class, style, expectedRanks)
    UnitClass = function() return class, class end
    partyUnits = {}
    partyButtons = {}
    partyDriver = nil
    loadModule("oUF_iiUi/groups.lua")
    assert(CompactRaidFrameContainer.parent.hidden)
    local expected = {}
    for index = 1, 4 do
        local unit = "party" .. index
        expected[#expected + 1] = unit
        local anchor = partyButtons[unit]
        assert(anchor[1] == "TOPRIGHT" and anchor[2] == partyContainer and anchor[5] == -(index - 1) * 54)
        if iiUiDB.showPartyTargets then
            expected[#expected + 1] = unit .. "target"
        end
    end
    assert(table.concat(partyUnits, ",") == table.concat(expected, ","))
    assert(partyDriver == "[group:raid] hide; [@party1,exists] show; hide")

    local unit, auras = widget(), widget()
    local slots, groups = {}, {}
    unit.CreateAurasElement = function() return auras end
    function auras:AddGroup(filter, options) groups[filter] = options end
    function auras:AddSlot(filter, options)
        assert(filter == "HELPFUL|PLAYER", "Индикаторы должны учитывать только свои эффекты")
        local key = #slots + 1
        slots[key] = { frame = widget(), options = options }
        return key
    end
    function auras:GetAuraSlotFrame(key) return slots[key].frame end
    styles[style](unit, style == "iiUi Raid" and "raid" or "party")

    local function outlineEdges(options)
        local count = 0
        local button = { CreateTexture=function() count=count+1; return widget() end }
        auras:PostCreateButton(button, options)
        return count
    end
    assert(outlineEdges(assert(groups["HARMFUL|RAID"])) == 4, "У снимаемого дебаффа должны быть четыре стороны рамки")
    assert(#slots == #expectedRanks, "Каждому эффекту нужен отдельный слот")
    for index, ranks in ipairs(expectedRanks) do
        local options = slots[index].options
        assert(outlineEdges(options) == 0, "Лечебный эффект не должен включать рамку диспела")
        for _, id in ipairs(ranks) do
            for otherIndex, slot in ipairs(slots) do
                local matches = slot.options.candidateFilters.includeSpellIDs[id]
                assert((matches == true) == (index == otherIndex), "Ранг попал не в свой слот: " .. id)
            end
        end
    end
end

for _, style in ipairs({"iiUi Party", "iiUi Raid"}) do
    checkGroupAuras("PRIEST", style, {
        {17, 592, 600, 3747, 6065, 6066, 10898, 10899, 10900, 10901},
        {139, 6074, 6075, 6076, 6077, 6078, 10927, 10928, 10929, 25315},
    })
    checkGroupAuras("DRUID", style, {
        {774, 1058, 1430, 2090, 2091, 3627, 8910, 9839, 9840, 9841, 25299},
        {8936, 8938, 8939, 8940, 8941, 9750, 9856, 9857, 9858},
    })
    checkGroupAuras("WARRIOR", style, {})
end

iiUiDB.showPartyTargets = true
checkGroupAuras("WARRIOR", "iiUi Party", {})
