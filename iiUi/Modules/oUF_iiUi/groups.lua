local _, modules = ...
modules.Register("unitframes", function(...)
    local _, ns = ...
    local oUF = ns.oUF

    local texture = [[Interface\AddOns\iiUi\Media\oUF_iiUi\Smoothv2]]
    local raidPowerSize, partyPowerSize = 3, 5
    -- Все ранги одного заклинания занимают один слот.
    local trackedBuffRanks = {
        PRIEST = {
            { 17, 592, 600, 3747, 6065, 6066, 10898, 10899, 10900, 10901 }, -- Слово силы: Щит
            { 139, 6074, 6075, 6076, 6077, 6078, 10927, 10928, 10929, 25315 }, -- Обновление
        },
        DRUID = {
            { 774, 1058, 1430, 2090, 2091, 3627, 8910, 9839, 9840, 9841, 25299 }, -- Омоложение
            { 8936, 8938, 8939, 8940, 8941, 9750, 9856, 9857, 9858 }, -- Восстановление
        },
    }
    local _, class = UnitClass("player")
    local trackedBuffs = {}
    for index, ranks in ipairs(trackedBuffRanks[class] or {}) do
        local spellIDs = {}
        for _, spellID in ipairs(ranks) do
            spellIDs[spellID] = true
        end
        trackedBuffs[index] = spellIDs
    end

    local function createBar(frame)
        local bar = CreateFrame("StatusBar", nil, frame)
        bar:SetStatusBarTexture(texture)
        local background = bar:CreateTexture(nil, "BACKGROUND")
        background:SetAllPoints(bar)
        background:SetColorTexture(0.1, 0.1, 0.1, 0.9)
        return bar
    end

    local function predictionBar(health, anchor, reverse, red, green, blue)
        local bar = CreateFrame("StatusBar", nil, health)
        bar:SetStatusBarTexture(texture)
        bar:SetStatusBarColor(red, green, blue, 0.85)
        bar:SetPoint("TOP")
        bar:SetPoint("BOTTOM")
        bar:SetPoint(reverse and "RIGHT" or "LEFT", anchor, "RIGHT")
        bar:SetReverseFill(reverse)
        return bar
    end

    local function indicator(frame, size, point, x, y)
        local icon = frame.Health:CreateTexture(nil, "OVERLAY")
        icon:SetSize(size, size)
        icon:SetPoint(point, frame, point, x, y)
        return icon
    end

    local function addDispelOutline(button, health)
        -- Текстуры наследуют видимость кнопки ауры.
        local function edge(first, second, vertical)
            local texture = button:CreateTexture(nil, "OVERLAY")
            texture:SetColorTexture(0.78, 0.38, 1, 0.95)
            texture:SetPoint(first, health, first)
            texture:SetPoint(second, health, second)
            if vertical then
                texture:SetWidth(1)
            else
                texture:SetHeight(1)
            end
        end

        edge("TOPLEFT", "TOPRIGHT", false)
        edge("BOTTOMLEFT", "BOTTOMRIGHT", false)
        edge("TOPLEFT", "BOTTOMLEFT", true)
        edge("TOPRIGHT", "BOTTOMRIGHT", true)
    end

    local function groupStyle(isRaid)
        return function(frame, unit, standalone)
            frame:SetScript("OnEnter", modules.ShowUnitTooltip)
            frame:SetScript("OnLeave", modules.HideUnitTooltip)

            if standalone then
                frame:RegisterForClicks("LeftButtonUp", "RightButtonUp")
            end

            if unit and unit:match("^party%dtarget$") then
                local health = createBar(frame)
                health:SetAllPoints()
                health.colorReaction = true
                health.colorClass = true
                frame.Health = health

                local name = health:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
                name:SetWordWrap(false)
                name:SetMaxLines(1)
                name:SetPoint("LEFT", health, "LEFT", 2, 0)
                name:SetPoint("RIGHT", health, "RIGHT", -2, 0)
                frame:Tag(name, "[name]")
                return
            end

            local health = createBar(frame)
            health:SetPoint("TOPLEFT")
            health:SetStatusBarColor(0.25, 0.35, 0.35)
            health.colorClass = not isRaid
            frame.Health = health

            local power = createBar(frame)
            power:SetPoint("BOTTOMRIGHT")
            power.colorPower = true
            frame.Power = power

            if isRaid then
                -- В рейде ресурс отображается вертикальной полосой справа.
                power:SetPoint("TOPRIGHT")
                power:SetWidth(raidPowerSize)
                power:SetOrientation("VERTICAL")
                health:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -raidPowerSize - 1, 0)
            else
                power:SetPoint("BOTTOMLEFT")
                power:SetHeight(partyPowerSize)
                health:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", 0, partyPowerSize + 1)
            end

            -- oUF берёт прогноз из клиента и сам обновляет ширину и значение полосы.
            local fill = health:GetStatusBarTexture()
            health.HealingAll = predictionBar(health, fill, false, 0.25, 0.9, 0.45)
            health.DamageAbsorb = predictionBar(health, health.HealingAll:GetStatusBarTexture(), false, 0.35, 0.75, 1)
            health.HealAbsorb = predictionBar(health, fill, true, 0.75, 0.2, 0.48)
            health:SetClipsChildren(true)
            health.incomingHealClampMode = Enum.UnitIncomingHealClampMode.MissingHealth
            health.incomingHealOverflow = 1

            -- HARMFUL|RAID оставляет эффекты, которые может снять сам персонаж.
            local dispelSize = isRaid and 12 or 16
            local auras = frame:CreateAurasElement({ layoutLimit = dispelSize, growthX = "LEFT", initialAnchor = "TOPRIGHT" })
            if isRaid then
                auras:SetPoint("RIGHT", health, "RIGHT", -1, 0)
            else
                auras:SetPoint("TOPRIGHT", health, "TOPRIGHT", -3, -2)
            end
            local dispelOptions = {
                maxFrameCount = 1,
                size = dispelSize,
                showDebuffBorder = true,
                disableMouse = true,
                disableCooldown = true,
            }
            auras.PostCreateButton = function(_, button, options)
                if options == dispelOptions then addDispelOutline(button, health) end
            end
            auras:AddGroup("HARMFUL|RAID", dispelOptions)

            for index, spellIDs in ipairs(trackedBuffs) do
                local key = auras:AddSlot("HELPFUL|PLAYER", {
                    size = isRaid and 7 or 14,
                    disableMouse = true,
                    disableCooldown = isRaid,
                    candidateFilters = { includeSpellIDs = spellIDs },
                })
                local slot = auras:GetAuraSlotFrame(key)
                slot:ClearAllPoints()
                if isRaid then
                    -- Два значка помещаются между лидером и ролью.
                    slot:SetPoint("BOTTOMLEFT", health, "BOTTOMLEFT", 11 + (index - 1) * 8, 1)
                else
                    slot:SetPoint("BOTTOMRIGHT", health, "BOTTOMRIGHT", -4 - (index - 1) * 17, 2)
                end
            end

            local name = health:CreateFontString(nil, "OVERLAY", isRaid and "GameFontNormalSmall" or "GameFontHighlight")
            name:SetWordWrap(false)
            name:SetMaxLines(1)
            name:SetPoint("LEFT", health, "LEFT", isRaid and 2 or 6, 0)
            name:SetPoint("RIGHT", health, "RIGHT", isRaid and -14 or -90, 0)
            frame:Tag(name, "[status<$ ][name]")

            if not isRaid then
                name:SetJustifyH("LEFT")
                local percent = health:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
                percent:SetPoint("RIGHT", health, "RIGHT", -42, 0)
                frame:Tag(percent, "[perhp<$%]")
            end

            -- У каждой иконки свой угол, чтобы метка и проверка готовности не перекрывались.
            local marker = health:CreateTexture(nil, "OVERLAY")
            marker:SetSize(15, 15)
            marker:SetPoint(isRaid and "TOPRIGHT" or "TOP", frame, isRaid and "TOPRIGHT" or "TOP", 0, 0)
            frame.RaidTargetIndicator = marker

            local ready = health:CreateTexture(nil, "OVERLAY")
            ready:SetSize(16, 16)
            ready:SetPoint("TOPLEFT", frame, "TOPLEFT", 0, 0)
            ready.fadeTime = 2
            frame.ReadyCheckIndicator = ready

            local leader = health:CreateTexture(nil, "OVERLAY")
            leader:SetSize(10, 10)
            leader:SetPoint("BOTTOMLEFT", frame, "BOTTOMLEFT", 0, 0)
            frame.LeaderIndicator = leader

            if isRaid then
                frame.GroupRoleIndicator = indicator(frame, 10, "BOTTOMRIGHT", -4, 0)
            else
                frame.GroupRoleIndicator = indicator(frame, 11, "BOTTOMLEFT", 16, partyPowerSize + 2)
            end
            frame.ResurrectIndicator = indicator(frame, 12, "CENTER", 0, 0)
            frame.SummonIndicator = indicator(frame, 12, "CENTER", 0, -10)

            -- Проверку дистанции и прозрачность обновляет встроенный элемент oUF.
            frame.Range = { insideAlpha = 1, outsideAlpha = 0.5 }
        end
    end

    local category = Settings.RegisterVerticalLayoutSubcategory(ns.SettingsCategory, "Рамки группы")
    local showTargets = Settings.RegisterProxySetting(category, "iiUi_PARTY_TARGETS",
        Settings.VarType.Boolean, "Показывать цели участников слева", false,
        function() return iiUiDB.showPartyTargets == true end,
        function(value) iiUiDB.showPartyTargets = value end)
    Settings.CreateCheckbox(category, showTargets, "Изменение вступит в силу после /reload.")

    oUF:RegisterStyle("iiUi Party", groupStyle(false))
    oUF:SetActiveStyle("iiUi Party")
    local showPartyTargets = iiUiDB.showPartyTargets == true
    local memberWidth, memberHeight, targetWidth, gap, count = 224, 48, 96, 6, 4
    local width = memberWidth + (showPartyTargets and targetWidth + gap or 0)
    local height = count * memberHeight + (count - 1) * gap
    local party = CreateFrame("Frame", "oUF_iiUiParty", UIParent, "SecureFrameTemplate")
    party:SetSize(width, height)
    ns.RegisterMover("party", "Группа", party, width, height, "LEFT", 27, 0)

    -- Create the four unit buttons at load time. oUF registers each with the secure unit watch.
    for index = 1, count do
        local unit = "party" .. index
        local frame = oUF:Spawn(unit, "oUF_iiUiPartyUnitButton" .. index)
        frame:SetParent(party)
        frame:SetSize(memberWidth, memberHeight)
        frame:SetPoint("TOPRIGHT", party, "TOPRIGHT", 0, -(index - 1) * (memberHeight + gap))
        frame:RegisterEvent("GROUP_ROSTER_UPDATE", frame.UpdateAllElements, true)

        if showPartyTargets then
            local target = oUF:Spawn(unit .. "target", "oUF_iiUiPartyUnitButton" .. index .. "Target")
            target:SetParent(party)
            target:SetSize(targetWidth, memberHeight)
            target:SetPoint("RIGHT", frame, "LEFT", -gap, 0)
        end
    end
    RegisterAttributeDriver(party, "state-visibility", "[group:raid] hide; [@party1,exists] show; hide")

    oUF:RegisterStyle("iiUi Raid", groupStyle(true))
    oUF:SetActiveStyle("iiUi Raid")
    local raid = oUF:SpawnHeader("oUF_iiUiRaid", nil, {
        template = "iiUiGroupUnitButtonTemplate",
        showRaid = true,
        groupBy = "GROUP",
        groupingOrder = "1,2,3,4,5,6,7,8",
        point = "BOTTOMRIGHT",
        yOffset = 5,
        unitsPerColumn = 5,
        maxColumns = 8,
        columnAnchorPoint = "RIGHT",
        columnSpacing = 5,
        ["oUF-initialConfigFunction"] = [[self:SetWidth(40); self:SetHeight(33)]],
    })
    ns.RegisterMover("raid", "Рейд", raid, 355, 185, "BOTTOMRIGHT", -27, 27)
    raid:SetVisibility("raid")
    if CompactRaidFrameContainer then
        -- Штатный менеджер может показать контейнер снова при смене состава рейда.
        local hiddenParent = CreateFrame("Frame", nil, UIParent)
        hiddenParent:Hide()
        CompactRaidFrameContainer:SetParent(hiddenParent)
    end
    oUF:SetActiveStyle("iiUi Forever")
    ns.OpenPartySettings = function() Settings.OpenToCategory(category:GetID()) end

end)
