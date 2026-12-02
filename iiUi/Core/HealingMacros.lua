local _, ns = ...

local templates = {
    PRIEST = { { 139, "Renew" }, { 2061, "FlashHeal" }, { 17, "Shield" }, { 2060, "Heal" } },
    DRUID = { { 774, "Rejuv" }, { 8936, "Regrowth" }, { 5185, "HealingTouch" }, { 18562, "Swiftmend" } },
    PALADIN = { { 19750, "FlashLight" }, { 635, "HolyLight" }, { 20473, "HolyShock" } },
    SHAMAN = { { 331, "HealingWave" }, { 8004, "HealingSurge" }, { 1064, "ChainHeal" }, { 61295, "Riptide" } },
}

local function knownSpellNames()
    local names = {}
    local playerBank = Enum.SpellBookSpellBank.Player
    for index = 1, C_SpellBook.GetNumSpellBookSkillLines() do
        local line = C_SpellBook.GetSpellBookSkillLineInfo(index)
        if line and not line.shouldHide and not line.offSpecID then
            for slot = line.itemIndexOffset + 1, line.itemIndexOffset + line.numSpellBookItems do
                local spell = C_SpellBook.GetSpellBookItemInfo(slot, playerBank)
                if spell and spell.name and spell.itemType == Enum.SpellBookItemType.Spell then
                    names[spell.name] = true
                end
            end
        end
    end
    return names
end

local function createForCharacter(name, spellName)
    if InCombatLockdown() then
        print("iiUi: добавь макрос после выхода из боя.")
        return
    end

    local accountCount, characterCount = GetNumMacros()
    local limits = Constants.MacroConsts
    for index = 1, accountCount do
        if GetMacroInfo(index) == name then
            print("iiUi: макрос «" .. name .. "» уже есть на аккаунте.")
            return
        end
    end
    for index = limits.MAX_ACCOUNT_MACROS + 1, limits.MAX_ACCOUNT_MACROS + characterCount do
        if GetMacroInfo(index) == name then
            print("iiUi: макрос «" .. name .. "» уже есть у персонажа.")
            return
        end
    end
    if characterCount >= limits.MAX_CHARACTER_MACROS then
        print("iiUi: освободи место во вкладке макросов персонажа.")
        return
    end

    local body = "#showtooltip\n/cast [@mouseover,help,nodead][help,nodead][@player] " .. spellName
    local ok, index = pcall(CreateMacro, name, 134400, body, true)
    if ok and type(index) == "number" and index > limits.MAX_ACCOUNT_MACROS then
        print("iiUi: макрос «" .. name .. "» добавлен во вкладку персонажа в /macro.")
    else
        print("iiUi: клиент не создал макрос «" .. name .. "».")
    end
end

function ns.OpenHealingMacros(owner)
    local _, class = UnitClass("player")
    MenuUtil.CreateContextMenu(owner, function(_, root)
        local classTemplates = templates[class]
        if not classTemplates then
            root:CreateTitle("Для этого класса нет шаблонов лечения")
            return
        end
        local known = knownSpellNames()
        local count = 0
        for _, template in ipairs(classTemplates) do
            local spellName = C_Spell.GetSpellName(template[1])
            if known[spellName] then
                local name = "ii " .. template[2]
                root:CreateButton(spellName, function() createForCharacter(name, spellName) end)
                count = count + 1
            end
        end
        if count == 0 then
            root:CreateTitle("Нет изученных заклинаний для этих шаблонов")
        end
    end)
end
