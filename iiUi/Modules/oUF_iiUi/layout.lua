local _, modules = ...

function modules.ShowUnitTooltip(frame)
    local unit = frame.__unit
    if type(unit) ~= "string" or not UnitExists(unit) then
        return
    end

    GameTooltip_SetDefaultAnchor(GameTooltip, frame)
    if GameTooltip:SetUnit(unit, frame.hideStatusOnTooltip) then
        GameTooltip:Show()
    end
end

function modules.HideUnitTooltip(frame)
    if GameTooltip:IsOwned(frame) then
        GameTooltip:FadeOut()
    end
end

modules.Register("unitframes", function(...)
    local _, ns = ...
    local oUF = ns.oUF

    local texture = [[Interface\AddOns\iiUi\Media\oUF_iiUi\Smoothv2]]
    local width, height = 243, 16
    local compact = {
        targettarget = { height = 6, power = false },
        focus = { height = 10, power = true },
        focustarget = { height = 10, power = true },
        pet = { height = 6, power = false },
    }

    local function createBar(frame, height, anchor)
        local bar = CreateFrame("StatusBar", nil, frame)
        bar:SetPoint(anchor .. "LEFT")
        bar:SetPoint(anchor .. "RIGHT")
        bar:SetHeight(height)
        bar:SetStatusBarTexture(texture)

        local background = bar:CreateTexture(nil, "BACKGROUND")
        background:SetAllPoints(bar)
        background:SetColorTexture(0.1, 0.1, 0.1, 0.9)
        return bar
    end

    local function createCastbar(frame)
        local bar = CreateFrame("StatusBar", nil, frame)
        bar:SetPoint("BOTTOMLEFT", frame, "TOPLEFT", 0, 18)
        bar:SetPoint("BOTTOMRIGHT", frame, "TOPRIGHT", 0, 18)
        bar:SetHeight(14)
        bar:SetStatusBarTexture(texture)
        bar:SetStatusBarColor(0.75, 0.55, 0.25)
        bar:Hide()

        local background = bar:CreateTexture(nil, "BACKGROUND")
        background:SetAllPoints()
        background:SetColorTexture(0.1, 0.1, 0.1, 0.9)

        bar.Icon = bar:CreateTexture(nil, "OVERLAY")
        bar.Icon:SetSize(14, 14)
        bar.Icon:SetPoint("LEFT")
        bar.Text = bar:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
        bar.Text:SetPoint("LEFT", bar.Icon, "RIGHT", 2, 0)
        bar.Text:SetJustifyH("LEFT")
        bar.Time = bar:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
        bar.Time:SetPoint("RIGHT", -2, 0)
        if frame:GetWidth() >= width then
            bar.Text:SetPoint("RIGHT", bar.Time, "LEFT", -3, 0)
        else
            bar.Time:Hide()
            bar.Time = nil
            bar.Text:SetPoint("RIGHT", -2, 0)
        end
        bar.Shield = bar:CreateTexture(nil, "OVERLAY")
        bar.Shield:SetSize(17, 17)
        bar.Shield:SetPoint("CENTER", bar.Icon)
        return bar
    end

    local auraCountdownFormatter = C_StringUtil.CreateSecondsFormatter()
    auraCountdownFormatter:SetDefaultAbbreviation(Enum.SecondsFormatterAbbreviation.OneLetter)
    auraCountdownFormatter:SetDesiredUnitCount(1)
    auraCountdownFormatter:SetStripIntervalWhitespace(Enum.SecondsFormatterIntervalWhitespace.StripIgnoreLocale)
    auraCountdownFormatter:SetRounding(Enum.SecondsFormatterRounding.Truncate)
    auraCountdownFormatter:SetCanRoundUpLastUnit(true)

    -- oUF вызывает обработчик через двоеточие: сначала контейнер, затем кнопка ауры.
    local function styleAuraCountdown(_, button)
        local cooldown = button.Cooldown
        if cooldown then
            -- Направление сектора совпадает со штатными аурами цели в Forever.
            cooldown:SetReverse(true)
            cooldown:SetHideCountdownNumbers(true)
            cooldown:SetDrawEdge(false)
            cooldown:SetDrawBling(false)
        end
        local time = button.Time
        if time then
            local font = GameFontNormal:GetFont()
            time:SetFont(font, 10, "OUTLINE")
            time:ClearAllPoints()
            time:SetPoint("LEFT", button, "LEFT", 1, 0)
            time:SetPoint("RIGHT", button, "RIGHT", -1, 0)
            time:SetJustifyH("CENTER")
        end
    end

    -- Стартовый список по ID заклинаний из исходников Blizzard.
    -- Совпадение с ID наложенной ауры проверяем в клиенте Forever.
    local trackedDebuffByClass = {
        DRUID = 8921,       -- Лунный огонь
        SHAMAN = 188389,    -- Огненный шок
        WARLOCK = 172,      -- Порча
    }

    local function createTargetAuras(frame)
        -- Дебаффы идут первыми под рамкой цели, баффы начинаются с отдельного ряда.
        local auras = frame:CreateAurasElement({
            layoutLimit = width + 15,
            growthY = "DOWN",
        })
        auras:SetPoint("TOPLEFT", frame, "BOTTOMLEFT", -2, -3)
        auras.size = 30
        auras.showCount = true
        auras.showDuration = true
        auras.durationFormatter = auraCountdownFormatter
        auras.PostCreateButton = styleAuraCountdown
        auras.elementSpacing = 1
        auras.lineSpacing = 1
        auras:AddGroup("HARMFUL", {
            maxFrameCount = 16,
            showDebuffBorder = true,
        })
        auras:AddGroup("HELPFUL", {
            maxFrameCount = 16,
            layout = { forceNewLine = true },
        })
        local _, playerClass = UnitClass("player")
        local spellID = trackedDebuffByClass[playerClass]
        if spellID then
            local key = auras:AddSlot("HARMFUL|PLAYER", {
                size = 36,
                showDebuffBorder = true,
                candidateFilters = { includeSpellIDs = { [spellID] = true } },
            })
            local slot = auras:GetAuraSlotFrame(key)
            slot:ClearAllPoints()
            slot:SetPoint("LEFT", frame, "RIGHT", 24, 0)
        end
        return auras
    end

    oUF:RegisterStyle("iiUi Forever", function(frame, unit)
        local spec = compact[unit]
        local frameHeight = spec and spec.height or height
        local hasPower = not spec or spec.power
        frame:SetSize(spec and 100 or width, frameHeight)
        frame:RegisterForClicks("LeftButtonUp", "RightButtonUp")
        frame:SetScript("OnEnter", modules.ShowUnitTooltip)
        frame:SetScript("OnLeave", modules.HideUnitTooltip)

        frame.Health = createBar(frame, hasPower and frameHeight - 4 or frameHeight, "TOP")
        frame.Health.colorClass = true
        frame.Health.colorReaction = true

        if hasPower then
            frame.Power = createBar(frame, 3, "BOTTOM")
            frame.Power.colorPower = true
        end

        local name = frame.Health:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
        if unit == "player" then
            name:SetPoint("BOTTOMRIGHT", frame, "TOPRIGHT", 0, 3)
        elseif spec then
            name:SetPoint("BOTTOM", frame, "TOP", 0, 3)
            name:SetPoint("LEFT", frame, "LEFT")
            name:SetPoint("RIGHT", frame, "RIGHT")
            name:SetJustifyH("CENTER")
        else
            name:SetPoint("BOTTOMLEFT", frame, "TOPLEFT", 0, 3)
        end
        frame:Tag(name, "[name]")

        if unit == "player" or unit == "target" then
            local healthPercent = frame.Health:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
            healthPercent:SetPoint("RIGHT", frame.Health, "RIGHT", -3, 0)
            frame:Tag(healthPercent, "[perhp<$%]")

            local marker = frame.Health:CreateTexture(nil, "OVERLAY")
            marker:SetSize(16, 16)
            marker:SetPoint("CENTER")
            frame.RaidTargetIndicator = marker
            local pvp = frame.Health:CreateTexture(nil, "OVERLAY")
            pvp:SetSize(16, 16)
            pvp:SetPoint("LEFT", frame, "RIGHT", 3, 0)
            frame.PvPIndicator = pvp
        end

        if unit == "player" or unit == "target" or unit == "focus" then
            frame.Castbar = createCastbar(frame)
        end

        if unit == "player" then
            -- Статусы игрока располагаются слева от полосы здоровья.
            local combat = frame.Health:CreateTexture(nil, "OVERLAY")
            combat:SetSize(16, 16)
            combat:SetPoint("RIGHT", frame.Health, "LEFT", -3, 0)
            frame.CombatIndicator = combat

            local resting = frame.Health:CreateTexture(nil, "OVERLAY")
            resting:SetSize(16, 16)
            resting:SetPoint("RIGHT", combat, "LEFT", -2, 0)
            frame.RestingIndicator = resting
        end

        if unit == "target" then
            frame.Auras = createTargetAuras(frame)
        elseif unit == "focus" then
            local auras = frame:CreateAurasElement({ layoutLimit = 104, growthY = "DOWN" })
            auras:SetPoint("TOPLEFT", frame, "BOTTOMLEFT", 0, -3)
            auras.size = 20
            auras.showCount = true
            auras.showDuration = true
            auras.durationFormatter = auraCountdownFormatter
            auras.PostCreateButton = styleAuraCountdown
            auras.elementSpacing = 1
            auras:AddGroup("HARMFUL", { maxFrameCount = 5, showDebuffBorder = true })
            frame.Auras = auras
        end
    end)

    oUF:SetActiveStyle("iiUi Forever")
    oUF:Spawn("player", "oUF_iiUiPlayer"):SetPoint("TOPRIGHT", UIParent, "BOTTOM", -85, 300)
    oUF:Spawn("target", "oUF_iiUiTarget"):SetPoint("TOPLEFT", UIParent, "BOTTOM", 85, 300)
    oUF:Spawn("targettarget", "oUF_iiUiTargetTarget"):SetPoint("TOP", UIParent, "BOTTOM", 0, 300)
    local focus = oUF:Spawn("focus", "oUF_iiUiFocus")
    focus:SetPoint("TOPLEFT", UIParent, "BOTTOMLEFT", 32, 300)
    oUF:Spawn("focustarget", "oUF_iiUiFocusTarget"):SetPoint("LEFT", focus, "RIGHT", 5, 0)
    oUF:Spawn("pet", "oUF_iiUiPet"):SetPoint("TOP", UIParent, "BOTTOM", 0, 325)

end)
