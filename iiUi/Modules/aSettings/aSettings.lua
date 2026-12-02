local _, modules = ...
local enabled = false
local events = CreateFrame("Frame")

local function applyScale()
    if not iiUiDB then return end
    local previous = iiUiDB.previousUIScale
    local useAutoScale = enabled and iiUiDB.UIScale == true
    if not useAutoScale and not previous then return end

    -- Во время боя ждём события выхода из боя.
    if InCombatLockdown() then
        events:RegisterEvent("PLAYER_REGEN_ENABLED")
        return
    end

    if not useAutoScale then
        C_CVar.SetCVar("uiScale", previous.scale)
        C_CVar.SetCVar("useUiScale", previous.enabled)
        if C_CVar.GetCVar("uiScale") == previous.scale and C_CVar.GetCVar("useUiScale") == previous.enabled then
            iiUiDB.previousUIScale = nil
        end
        return
    end

    local _, height = GetPhysicalScreenSize()
    if not height or height <= 0 then return end

    -- Старая таблица использовала отношение 768 к высоте экрана.
    -- Ограничиваем результат диапазоном 0,64–1.
    local scale = math.max(0.64, math.min(1, 768 / height))
    local currentScale = C_CVar.GetCVar("uiScale")
    local currentEnabled = C_CVar.GetCVar("useUiScale")
    if not currentScale or not currentEnabled then return end
    if not previous then
        iiUiDB.previousUIScale = { scale = currentScale, enabled = currentEnabled }
    end
    if tonumber(currentScale) ~= scale then
        C_CVar.SetCVar("uiScale", scale)
    end
    if currentEnabled ~= "1" then
        C_CVar.SetCVar("useUiScale", "1")
    end
    local applied = tonumber(C_CVar.GetCVar("uiScale"))
    return C_CVar.GetCVar("useUiScale") == "1" and applied and math.abs(applied - scale) < 0.001
end

events:RegisterEvent("PLAYER_LOGIN")
events:RegisterEvent("DISPLAY_SIZE_CHANGED")
events:SetScript("OnEvent", function(self, event)
    if event == "PLAYER_REGEN_ENABLED" then
        self:UnregisterEvent(event)
    end

    applyScale()
end)

modules.Register("automation", function()
    enabled = true
    modules.applyScale = applyScale
    SLASH_IIUISCALE1 = "/iiuiscale"
    SlashCmdList.IIUISCALE = function(command)
        if command == "on" or command == "off" then
            iiUiDB.UIScale = command == "on"
            applyScale()
        end

        print("iiUi UI scale: " .. (iiUiDB.UIScale and "on" or "off") ..
            " (/iiuiscale on | off)")
    end

end)
