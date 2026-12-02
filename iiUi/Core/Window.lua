local _, ns = ...
local window

local function createWindow()
    local frame = CreateFrame("Frame", "iiUiSettingsWindow", UIParent, "BasicFrameTemplateWithInset")
    frame:SetPoint("CENTER")
    frame:SetFrameStrata("DIALOG")
    frame:SetClampedToScreen(true)
    frame:Hide()
    frame.TitleText:SetText("Immolate Impruved UI")
    table.insert(UISpecialFrames, frame:GetName())

    local function label(text, x, y, font)
        local textRegion = frame:CreateFontString(nil, "ARTWORK", font)
        textRegion:SetPoint("TOPLEFT", x, y)
        textRegion:SetText(text)
    end

    local function button(text, x, y, width, callback)
        local control = CreateFrame("Button", nil, frame, "UIPanelButtonTemplate")
        control:SetPoint("TOPLEFT", x, y)
        control:SetSize(width, 24)
        control:SetText(text)
        control:SetScript("OnClick", callback)
        return control
    end

    local function checkbox(text, x, y, onClick)
        local control = CreateFrame("CheckButton", nil, frame, "UICheckButtonTemplate")
        control:SetPoint("TOPLEFT", x, y)
        local caption = control:CreateFontString(nil, "ARTWORK", "GameFontHighlight")
        caption:SetPoint("LEFT", control, "RIGHT", 3, 0)
        caption:SetText(text)
        control:SetScript("OnClick", function(self) onClick(self:GetChecked() == true) end)
        return control
    end

    label("Модули", 22, -35, "GameFontNormal")
    local moduleControls = {}
    local y = -53
    for _, entry in ipairs(ns.ModuleSettings) do
        local setting = entry.setting
        local control = checkbox(entry.label, 18, y, function(value) setting:SetValue(value, true) end)
        moduleControls[#moduleControls + 1] = { control = control, setting = setting }
        y = y - 28
    end

    label("Переключатели модулей применяются после /reload.", 22, y - 4, "GameFontHighlightSmall")
    local reload = button("Перезагрузить UI", 278, y - 22, 142, ReloadUI)

    y = y - 59
    label("Настройки", 22, y, "GameFontNormal")
    local function openOptions(open)
        frame:Hide()
        open()
    end
    local move = button("Переместить рамки", 22, y - 22, 185, function()
        if ns.OpenMovers() then frame:Hide() end
    end)
    local party = button("Рамки группы", 235, y - 22, 185, function() openOptions(ns.OpenPartySettings) end)
    local minimap = button("Миникарта", 22, y - 54, 185, function() openOptions(SlashCmdList.IIUI_MINIMAP) end)
    local automation = button("Автоматизация и масштаб", 235, y - 54, 185, function() openOptions(SlashCmdList.IIUI_SETTINGS) end)
    button("Макросы лечения", 22, y - 86, 185, ns.OpenHealingMacros)

    y = y - 135
    label("LynStats", 22, y, "GameFontNormal")
    local clock = checkbox("Часы", 18, y - 17, function(value)
        SlashCmdList.IIUI_LYNSTATS_CLOCK(value and "on" or "off")
    end)
    local coords = checkbox("Координаты", 132, y - 17, function(value)
        SlashCmdList.IIUI_LYNSTATS_COORDS(value and "on" or "off")
    end)
    local function refreshCoords()
        local enabled = iiUiStatsDB.showCoords
        if enabled == nil then enabled = C_CVar.GetCVarBool("minimapShowPlayerCoords") end
        coords:SetChecked(enabled)
    end
    local defaultCoords = button("Как в клиенте", 278, y - 21, 142, function()
        SlashCmdList.IIUI_LYNSTATS_COORDS("default")
        refreshCoords()
    end)
    frame:SetSize(442, -y + 61)

    frame:SetScript("OnShow", function()
        for _, entry in ipairs(moduleControls) do
            entry.control:SetChecked(entry.setting:GetValue())
        end
        reload:SetEnabled(not InCombatLockdown())
        move:SetEnabled(ns.OpenPartySettings ~= nil)
        party:SetEnabled(ns.OpenPartySettings ~= nil)
        minimap:SetEnabled(SlashCmdList.IIUI_MINIMAP ~= nil)
        automation:SetEnabled(SlashCmdList.IIUI_SETTINGS ~= nil)
        local statsEnabled = SlashCmdList.IIUI_LYNSTATS_COORDS ~= nil
        clock:SetEnabled(statsEnabled)
        clock:SetChecked(iiUiStatsDB.showClock == true)
        coords:SetEnabled(statsEnabled)
        defaultCoords:SetEnabled(statsEnabled)
        refreshCoords()
    end)
    frame:RegisterEvent("PLAYER_REGEN_DISABLED")
    frame:RegisterEvent("PLAYER_REGEN_ENABLED")
    frame:SetScript("OnEvent", function(_, event)
        reload:SetEnabled(event == "PLAYER_REGEN_ENABLED")
    end)
    return frame
end

function ns.OpenWindow()
    if not ns.ModuleSettings then return end
    window = window or createWindow()
    window:Show()
end

function iiUi_OpenSettings()
    ns.OpenWindow()
end
