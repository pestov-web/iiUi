local _, ns = ...

SLASH_IIUI1 = "/iiui"
SlashCmdList.IIUI = function(message)
    local command, argument = strtrim(message):lower():match("^(%S*)%s*(.*)$")
    if command == "" or command == "modules" then
        ns.OpenModules()
    elseif command == "move" then
        ns.OpenMovers()
    elseif command == "settings" and SlashCmdList.IIUI_SETTINGS then
        SlashCmdList.IIUI_SETTINGS()
    elseif command == "minimap" and SlashCmdList.IIUI_MINIMAP then
        SlashCmdList.IIUI_MINIMAP()
    elseif command == "clock" and SlashCmdList.IIUI_LYNSTATS_CLOCK then
        SlashCmdList.IIUI_LYNSTATS_CLOCK(argument)
    elseif command == "coords" and SlashCmdList.IIUI_LYNSTATS_COORDS then
        SlashCmdList.IIUI_LYNSTATS_COORDS(argument)
    elseif command == "settings" or command == "minimap" or command == "clock" or command == "coords" then
        print("iiUi: включи нужный модуль через /iiui и выполни /reload.")
    else
        print("iiUi: /iiui modules, /iiui move, /iiui settings, /iiui minimap, /iiui clock, /iiui coords")
    end
end
