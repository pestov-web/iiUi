local ns, entries = {}, {}
UnitClass = function() return "Priest", "PRIEST" end
C_Spell = { GetSpellName = function(id) if id == 139 then return "Обновление" end end }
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
