local _, ns = ...

-- Each entry is one fixed slot. Multiple aura IDs in an entry share that slot.
local playerProcs = {
    DRUID = { { 16870 }, { 69369 } }, -- Clearcasting, Predatory Swiftness
    HUNTER = { { 56453 } }, -- Lock and Load
    MAGE = { { 48108 }, { 44544 }, { 57761, 190446 } }, -- Hot Streak, Fingers of Frost, Brain Freeze
    SHAMAN = { { 16246 }, { 53817 } }, -- Clearcasting, Maelstrom Weapon
    WARLOCK = { { 17941 }, { 34936 } }, -- Nightfall, Backlash
}

local targetDots = {
    DEATHKNIGHT = { { 55095 }, { 55078 } }, -- Frost Fever, Blood Plague
    DRUID = { { 8921, 164812 }, { 1079 } }, -- Moonfire, Rip
    PRIEST = { { 589 }, { 34914 }, { 2944 } }, -- Shadow Word: Pain, Vampiric Touch, Devouring Plague
    ROGUE = { { 703 }, { 1943 } }, -- Garrote, Rupture
    SHAMAN = { { 188389 } }, -- Flame Shock
    WARLOCK = { { 172, 146739 }, { 980 }, { 348 } }, -- Corruption, Agony, Immolate
}

ns.Register("filter", function()
    local _, class = UnitClass("player")
    local rows = {
        player = { spells = playerProcs[class], filter = "HELPFUL", size = 40, y = 38 },
        target = { spells = targetDots[class], filter = "HARMFUL|PLAYER", size = 32, y = -12 },
    }

    function ns.AddFilterAuras(frame, unit, auras)
        local row = rows[unit]
        if not row or not row.spells then return auras end
        auras = auras or frame:CreateAurasElement()
        for index, spellIDs in ipairs(row.spells) do
            local includeSpellIDs = {}
            for _, spellID in ipairs(spellIDs) do includeSpellIDs[spellID] = true end
            local key = auras:AddSlot(row.filter, {
                candidateFilters = { includeSpellIDs = includeSpellIDs },
                size = row.size,
                showCount = true,
                showDuration = true,
            })
            local slot = auras:GetAuraSlotFrame(key)
            local x = (index - (#row.spells + 1) / 2) * (row.size + 5)
            slot:ClearAllPoints()
            slot:SetPoint("CENTER", UIParent, "CENTER", x, row.y)
        end
        return auras
    end
end)
