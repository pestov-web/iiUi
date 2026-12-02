local noop = function() end
local width, height = 1000, 800
local combat, events, preview, buttons
local function widget()
    local f = {
        SetFrameStrata=noop, SetSize=noop, SetText=noop, SetAllPoints=noop,
        SetClampedToScreen=noop, EnableMouse=noop, RegisterForDrag=noop,
        SetColorTexture=noop, SetUserPlaced=noop, SetWidth=noop, SetTexture=noop, SetVertexColor=noop, SetShown=noop,
    }
    function f:SetScript(event, script) self[event] = script end
    f.HookScript = f.SetScript
    function f:RegisterEvent() events = self end
    function f:SetMovable() preview = self end
    function f:SetPoint(...) self.point = {...} end
    function f:ClearAllPoints() assert(not self.secure or not combat); self.point = nil end
    function f:GetRight() return 700 end
    function f:GetLeft() return 520 end
    function f:GetBottom() return 180 end
    function f:GetCenter() return 610, 180 end
    function f:GetTop() return 340 end
    function f:StartMoving() self.moving = true end
    function f:StopMovingOrSizing() self.moving = false end
    function f:Show() self.shown = true end
    function f:IsShown() return self.shown end
    function f:Hide()
        self.shown = false
        if self.OnHide then self:OnHide() end
    end
    return f
end

local ns
UIParent = widget()
UIParent.GetSize = function() return width, height end
UIParent.GetLeft = function() return 0 end
UIParent.GetBottom = function() return 0 end
UISpecialFrames, iiUiCharacterDB = {}, {}
InCombatLockdown = function() return combat end
local function loadEditor()
    buttons = {}
    function CreateFrame(kind, name)
        local f = widget()
        if name then f.TitleText = widget() end
        if kind == "Button" then
            function f:SetText(label) buttons[label] = self end
        end
        f.CreateFontString, f.CreateTexture = widget, widget
        return f
    end
    ns = {}
    assert(loadfile("iiUi/Core/Movers.lua"))("iiUi", ns)
end
loadEditor()
local party = widget()
party.secure = true
ns.RegisterMover("party", "Группа", party, 100, 79, "LEFT", 27, 0)
ns.OpenMovers()
assert(preview.point[1] == "LEFT" and buttons["Рейд"] == nil)
buttons["Группа"]:OnClick()
preview:OnDragStart()
preview:OnDragStop()
assert(party.point[4] == 520 and party.point[5] == 180)
assert(not preview.moving)

-- Бой прерывает перенос и откладывает смену размера защищённого заголовка.
preview:OnDragStart()
combat = true
events:OnEvent("PLAYER_REGEN_DISABLED")
assert(not preview.moving and not preview.shown)
width, height = 600, 400
UIParent:OnSizeChanged()
assert(party.point[4] == 520)
combat = false
events:OnEvent("PLAYER_REGEN_ENABLED")
assert(party.point[4] == 312 and party.point[5] == 90)
loadEditor()
ns.RegisterMover("party", "Группа", party, 100, 79, "LEFT", 27, 0)
assert(party.point[4] == 312)
ns.OpenMovers()
buttons["Сбросить"]:OnClick()
assert(iiUiCharacterDB.positions.party == nil and party.point[4] == 27 and party.point[5] == 0)
buttons["Готово"]:OnClick()
assert(not preview.shown)

loadEditor()
local player = widget()
player.secure = true
ns.RegisterMover("player", "Игрок", player, 243, 16, "TOPRIGHT", -85, 300, UIParent, "BOTTOM", { top = 70 })
assert(player.point[3] == "BOTTOM" and player.point[4] == -85)
ns.OpenMovers()
assert(buttons["Игрок"] and preview.point[3] == "BOTTOM")
preview:OnDragStart()
preview:OnDragStop()
assert(player.point[3] == "BOTTOMLEFT" and player.point[4] == 600 and player.point[5] == 330)
buttons["Сбросить"]:OnClick()
assert(player.point[3] == "BOTTOM" and not iiUiCharacterDB.positions.player)
