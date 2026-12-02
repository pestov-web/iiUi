local _, ns = ...

SLASH_IIUI1 = "/iiui"
SlashCmdList.IIUI = function(message)
    local command = strtrim(message):lower()
    if command == "" or command == "modules" then
        ns.OpenModules()
    elseif command == "move" then
        ns.OpenMovers()
    elseif command == "settings" and SlashCmdList.IIUI_SETTINGS then
        SlashCmdList.IIUI_SETTINGS()
    elseif command == "minimap" and SlashCmdList.IIUI_MINIMAP then
        SlashCmdList.IIUI_MINIMAP()
    elseif command == "settings" or command == "minimap" then
        print("iiUi: включи нужный модуль через /iiui и выполни /reload.")
    else
        print("iiUi: /iiui modules, /iiui move, /iiui settings, /iiui minimap")
    end
end
