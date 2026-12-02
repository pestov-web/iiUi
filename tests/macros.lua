local ns, entries = {}, {}
UnitClass = function() return "Priest", "PRIEST" end
C_Spell = { GetSpellName = function(id)
    if id == 139 then return "Обновление" end
    if id == 2061 then return "Быстрое исцеление" end
end }
Enum = { SpellBookSpellBank = { Player = 0 }, SpellBookItemType = { Spell = 1, FutureSpell = 2 } }
C_SpellBook = {
    GetNumSpellBookSkillLines = function() return 1 end,
    GetSpellBookSkillLineInfo = function() return { itemIndexOffset = 0, numSpellBookItems = 2 } end,
    GetSpellBookItemInfo = function(slot)
        if slot == 1 then return { name = "Обновление", itemType = 1, spellID = 6074 } end
        return { name = "Быстрое исцеление", itemType = 2, spellID = 2061 }
    end,
}
Constants = { MacroConsts = { MAX_ACCOUNT_MACROS = 120, MAX_CHARACTER_MACROS = 30 } }
local combat, characterCount, existing
InCombatLockdown = function() return combat end
GetNumMacros = function() return 0, characterCount end
GetMacroInfo = function(index)
    if index == 121 then return existing end
end
local created = 0
function CreateMacro(name, icon, body, perCharacter)
    assert(name == "ii Renew" and icon == 134400 and perCharacter == true)
    assert(body == "#showtooltip\n/cast [@mouseover,help,nodead][help,nodead][@player] Обновление")
    created = created + 1
    characterCount, existing = 1, name
    return 121
end
MenuUtil = { CreateContextMenu = function(owner, generate)
    generate(owner, { CreateButton = function(_, label, callback) entries[label] = callback end })
end }
print = function() end
assert(loadfile("iiUi/Core/HealingMacros.lua"))("iiUi", ns)

characterCount = 0
ns.OpenHealingMacros({})
local create = assert(entries["Обновление"])
assert(entries["Быстрое исцеление"] == nil)
combat = true
create()
assert(created == 0)
combat = false
characterCount = 30
create()
assert(created == 0)
characterCount = 0
create()
create()
assert(created == 1)
