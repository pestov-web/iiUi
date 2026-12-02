local _, modules = ...
modules.Register("stats", function(...)
    local panel = CreateFrame("Frame", nil, Minimap)
    panel:SetPoint("TOP", Minimap, "BOTTOM", 0, -2)
    panel:SetHeight(16)
    panel:EnableMouse(true)

    local text = panel:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    text:SetPoint("CENTER")
    local _, class = UnitClass("player")
    local color = RAID_CLASS_COLORS[class]
    if color then text:SetTextColor(color.r, color.g, color.b) end

    -- Используем настройку клиента по умолчанию и убираем дублирующую строку.
    local nativeCoords = MinimapCluster.MinimapContainer.PlayerCoords
    if nativeCoords then nativeCoords:Hide() end

    local function coordinates()
        local enabled = iiUiStatsDB.showCoords
        if enabled == nil then enabled = C_CVar.GetCVarBool("minimapShowPlayerCoords") end
        if not enabled then return end

        local mapID = C_Map.GetBestMapForUnit("player")
        if issecretvalue(mapID) or not mapID then return end
        local position = C_Map.GetPlayerMapPosition(mapID, "player")
        if issecretvalue(position) or not position then return end
        local x, y = position:GetXY()
        if issecretvalue(x) or issecretvalue(y) or type(x) ~= "number" or type(y) ~= "number" then return end

        local format = C_CVar.GetCVarBool("coordsByTenths") and "%.1f, %.1f" or "%.0f, %.0f"
        return string.format(format, x * 100, y * 100)
    end

    local function update()
        local _, _, home = GetNetStats()
        local line = string.format("%dms", home)
        if iiUiStatsDB.showClock == true then
            line = line .. "  " .. date("%H:%M")
        end
        line = line .. string.format("  %.0ffps", GetFramerate())
        local coords = coordinates()
        if coords then line = line .. "  " .. coords end
        text:SetText(line)
        panel:SetWidth(math.max(1, text:GetStringWidth()))
    end

    local elapsed = 0
    panel:SetScript("OnUpdate", function(_, delta)
        elapsed = elapsed + delta
        if elapsed >= 0.5 then
            elapsed = 0
            update()
        end
    end)

    update()

    SLASH_IIUI_LYNSTATS_CLOCK1 = "/lynclock"
    SlashCmdList.IIUI_LYNSTATS_CLOCK = function(command)
        if command == "on" or command == "off" then
            iiUiStatsDB.showClock = command == "on"
            update()
        else
            print("LynStats: /lynclock on|off")
        end
    end

    SlashCmdList.IIUI_LYNSTATS_COORDS = function(command)
        if command == "on" or command == "off" then
            iiUiStatsDB.showCoords = command == "on"
        elseif command == "default" then
            iiUiStatsDB.showCoords = nil
        else
            print("iiUi: /iiui coords on|off|default")
            return
        end
        update()
    end

    local function formatMemory(kib)
        if kib >= 1024 then return ("%.2f МиБ"):format(kib / 1024) end
        return ("%.0f КиБ"):format(kib)
    end

    local pendingItemID
    local function lowestDurability()
        local lowest, lowestSlot
        for slot = INVSLOT_FIRST_EQUIPPED, INVSLOT_LAST_EQUIPPED do
            local current, maximum = GetInventoryItemDurability(slot)
            if not issecretvalue(current) and not issecretvalue(maximum)
                and type(current) == "number" and type(maximum) == "number" and maximum > 0 then
                local fraction = current / maximum
                if not lowest or fraction < lowest then
                    lowest, lowestSlot = fraction, slot
                end
            end
        end
        if not lowestSlot then
            pendingItemID = nil
            return
        end
        local link = GetInventoryItemLink("player", lowestSlot)
        local percent = ("%.0f%%"):format(lowest * 100)
        if not issecretvalue(link) and type(link) == "string" then
            pendingItemID = nil
            return link .. "  " .. percent
        end
        local id = GetInventoryItemID("player", lowestSlot)
        if not issecretvalue(link) and not issecretvalue(id) and type(id) == "number" and id ~= pendingItemID then
            pendingItemID = id
            C_Item.RequestLoadItemDataByID(id)
        end
        return percent
    end

    local entries, total
    local function drawTooltip()
        GameTooltip:ClearLines()
        local _, _, home, world = GetNetStats()
        GameTooltip:AddDoubleLine("Задержка", ("%d / %d мс"):format(home, world))
        local durability = lowestDurability()
        if durability then GameTooltip:AddDoubleLine("Мин. прочность", durability) end
        GameTooltip:AddDoubleLine("Память аддонов", formatMemory(total))
        for _, entry in ipairs(entries) do
            GameTooltip:AddDoubleLine(entry.label, formatMemory(entry.kib))
        end
        GameTooltip:Show()
    end

    panel:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_BOTTOM")

        -- Обновляем снимок памяти только при наведении.
        UpdateAddOnMemoryUsage()
        entries, total = {}, 0
        for index = 1, C_AddOns.GetNumAddOns() do
            local name, title = C_AddOns.GetAddOnInfo(index)
            local kib = GetAddOnMemoryUsage(index)
            if name and kib and kib > 0 then
                entries[#entries + 1] = { label = title or name, kib = kib }
                total = total + kib
            end
        end
        table.sort(entries, function(a, b) return a.kib > b.kib end)
        drawTooltip()
    end)

    panel:RegisterEvent("UPDATE_INVENTORY_DURABILITY")
    panel:RegisterEvent("PLAYER_EQUIPMENT_CHANGED")
    panel:RegisterEvent("ITEM_DATA_LOAD_RESULT")
    panel:SetScript("OnEvent", function(self, event, id, success)
        if event == "ITEM_DATA_LOAD_RESULT" then
            if issecretvalue(id) or issecretvalue(success) or id ~= pendingItemID then return end
            if not success then
                pendingItemID = nil
                return
            end
        end
        if GameTooltip:IsShown() and GameTooltip:IsOwned(self) then drawTooltip() end
    end)

    panel:SetScript("OnLeave", function(self)
        pendingItemID = nil
        if GameTooltip:IsOwned(self) then GameTooltip:Hide() end
    end)

end)
