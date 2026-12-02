local _, modules = ...
modules.Register("automation", function(...)
    local _, addon = ...
    local events = CreateFrame("Frame")
    local handlers = {}

    local notice, noticeText, hideTimer
    local function notify(message)
        if not notice then
            notice = CreateFrame("Frame", nil, UIParent)
            notice:SetPoint("CENTER", UIParent, "CENTER", 0, 0)
            notice:SetSize(1, 1)
            notice:SetFrameStrata("DIALOG")
            noticeText = notice:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
            noticeText:SetPoint("CENTER")
            noticeText:SetTextColor(0.41, 0.8, 0.94)
        end

        -- Новое уведомление заменяет предыдущее и запускает отсчёт заново.
        if hideTimer then hideTimer:Cancel() end
        noticeText:SetText(message)
        notice:Show()
        hideTimer = C_Timer.NewTimer(3, function()
            notice:Hide()
            hideTimer = nil
        end)
    end

    local function repair()
        if not iiUiCharacterDB.AutoRepair or not CanMerchantRepair() then return end
        local cost, needed = GetRepairAllCost()
        if not needed or not cost or cost <= 0 then return end

        -- Лимит -1 означает, что лимита на снятие средств нет.
        if iiUiCharacterDB.UseGuildBank and IsInGuild() and CanGuildBankRepair() then
            local limit = GetGuildBankWithdrawMoney()
            if (limit == -1 or limit >= cost) and GetGuildBankMoney() >= cost then
                RepairAllItems(true)
                notify("Запрошен ремонт за счёт гильдии: " .. C_CurrencyInfo.GetCoinTextureString(cost))
                return
            end
        end
        if GetMoney() >= cost then
            RepairAllItems(false)
            notify("Запрошен ремонт: " .. C_CurrencyInfo.GetCoinTextureString(cost))
        end
    end

    local function sellPoorItems()
        if not iiUiCharacterDB.SellGreyCrap then return end
        for bag = BACKPACK_CONTAINER, NUM_BAG_SLOTS do
            for slot = 1, C_Container.GetContainerNumSlots(bag) do
                local item = C_Container.GetContainerItemInfo(bag, slot)
                if item and item.quality == Enum.ItemQuality.Poor
                    and item.hasNoValue == false and not item.isLocked then
                    C_Container.UseContainerItem(bag, slot)
                end
            end
        end
    end

    function handlers.MERCHANT_SHOW()
        repair()
        -- Продажа работает и тогда, когда ремонт не нужен.
        sellPoorItems()
    end

    function handlers.START_LOOT_ROLL(rollID)
        if not iiUiCharacterDB.AutoGreedOnGreen or not rollID then return end
        local _, _, _, quality, _, _, canGreed = GetLootRollItemInfo(rollID)
        if quality == Enum.ItemQuality.Uncommon and canGreed then
            RollOnLoot(rollID, 2)
        end
    end

    function handlers.DUEL_REQUESTED()
        if iiUiCharacterDB.DeclineDuels then
            CancelDuel()
            notify("Дуэль отклонена")
        end
    end

    function handlers.PLAYER_DEAD()
        if not iiUiCharacterDB.AutoRez then return end
        local inInstance, instanceType = IsInInstance()
        if inInstance and instanceType == "pvp" then RepopMe() end
    end

    -- Сравниваем имя вместе с сервером, чтобы различать тёзок.
    local function qualifiedName(name)
        if type(name) ~= "string" or name == "" then return end
        return name:find("-", 1, true) and name or (name .. "-" .. GetNormalizedRealmName())
    end

    local function isTrusted(name)
        name = qualifiedName(name)
        if not name then return false end
        for index = 1, C_FriendList.GetNumFriends() do
            local friend = C_FriendList.GetFriendInfoByIndex(index)
            if friend and qualifiedName(friend.name) == name then return true end
        end
        if IsInGuild() then
            for index = 1, GetNumGuildMembers() do
                if qualifiedName(GetGuildRosterInfo(index)) == name then return true end
            end
        end
        return false
    end

    function handlers.PARTY_INVITE_REQUEST(name)
        if iiUiCharacterDB.AcceptInvites and isTrusted(name) then
            AcceptGroup()
            StaticPopup_Hide("PARTY_INVITE")
            notify("Приглашение в группу принято")
        end
    end

    local errorsHiddenByAddon
    function addon.updateErrors()
        if not UIErrorsFrame then return end
        if iiUiCharacterDB.NoErrors and not errorsHiddenByAddon and UIErrorsFrame:IsShown() then
            UIErrorsFrame:Hide()
            errorsHiddenByAddon = true
        elseif not iiUiCharacterDB.NoErrors and errorsHiddenByAddon then
            UIErrorsFrame:Show()
            errorsHiddenByAddon = nil
        end
    end

    handlers.PLAYER_LOGIN = addon.updateErrors

    for event in pairs(handlers) do events:RegisterEvent(event) end
    events:SetScript("OnEvent", function(_, event, ...)
        if type(iiUiCharacterDB) == "table" then handlers[event](...) end
    end)

end)
