local controls = {}
local function noop() end
local function widget()
    local control = {
        SetPoint = noop, SetFrameStrata = noop, SetClampedToScreen = noop,
        SetSize = noop, RegisterEvent = noop,
    }
    function control:SetText(text) controls[text] = self end
    function control:SetScript(event, handler) self[event] = handler end
    function control:SetChecked(value) self.checked = value end
    function control:GetChecked() return self.checked end
    function control:SetEnabled(value) self.enabled = value end
    function control:Hide() self.shown = false end
    function control:Show()
        self.shown = true
        self:OnShow()
    end
    control.CreateFontString = widget
    return control
end

local frame
function CreateFrame(kind, name)
    local control = widget()
    if kind == "CheckButton" then
        control.CreateFontString = function()
            return { SetPoint = noop, SetText = function(_, text) controls[text] = control end }
        end
    end
    if name then
        frame = control
        control.TitleText = widget()
        control.GetName = function() return name end
    end
    return control
end

UISpecialFrames = {}
InCombatLockdown = function() return false end
C_CVar = { GetCVarBool = function() return true end }
ReloadUI = noop
iiUiStatsDB = {}
SlashCmdList = {}
function SlashCmdList.IIUI_LYNSTATS_COORDS(command)
    iiUiStatsDB.showCoords = command == "on"
    if command == "default" then iiUiStatsDB.showCoords = nil end
end
local setting = { value = true }
function setting:GetValue() return self.value end
function setting:SetValue(value, immediate)
    assert(immediate == true)
    self.value = value
end
local moved, macroOwner
local ns = {
    ModuleSettings = { { label = "Test module", setting = setting } },
    OpenPartySettings = noop,
    OpenMovers = function() moved = true; return true end,
    OpenHealingMacros = function(owner) macroOwner = owner end,
}
assert(loadfile("iiUi/Core/Window.lua"))("iiUi", ns)
iiUi_OpenSettings()
assert(frame.shown and controls["Test module"].checked)
controls["Макросы лечения"]:OnClick()
assert(macroOwner == controls["Макросы лечения"])
controls["Test module"]:SetChecked(false)
controls["Test module"]:OnClick()
assert(setting:GetValue() == false)
controls["Координаты"]:SetChecked(false)
controls["Координаты"]:OnClick()
assert(iiUiStatsDB.showCoords == false)
controls["Как в клиенте"]:OnClick()
assert(iiUiStatsDB.showCoords == nil and controls["Координаты"].checked)
controls["Переместить рамки"]:OnClick()
assert(moved and not frame.shown)
