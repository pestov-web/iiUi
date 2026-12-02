local _, ns = ...
local elements = {}
local order = { "player", "target", "targettarget", "focus", "focustarget", "pet", "party", "raid" }
local anchors = {
    TOPLEFT = { 0, 1 },
    TOP = { 0.5, 1 },
    TOPRIGHT = { 1, 1 },
    LEFT = { 0, 0.5 },
    BOTTOMRIGHT = { 1, 0 },
}
local editor, preview, selected
local dragging, pendingResize = false, false

local function place(frame, item)
    frame:ClearAllPoints()
    local position = iiUiCharacterDB.positions[item.id]
    if type(position) ~= "table" or type(position.x) ~= "number" or type(position.y) ~= "number" then
        frame:SetPoint(item.point, item.relativeTo, item.relativePoint, item.x, item.y)
        return
    end

    -- Сохраняем точку привязки как долю экрана. Весь образец должен оставаться видимым.
    local width, height = UIParent:GetSize()
    local anchor = anchors[item.point]
    local offsetX, offsetY = item.width * anchor[1], item.height * anchor[2]
    local padding = item.padding
    local minX = offsetX + (padding.left or 0)
    local minY = offsetY + (padding.bottom or 0)
    local maxX = width - item.width + offsetX - (padding.right or 0)
    local maxY = height - item.height + offsetY - (padding.top or 0)
    if minX > maxX then minX, maxX = offsetX, width - item.width + offsetX end
    if minY > maxY then minY, maxY = offsetY, height - item.height + offsetY end
    local x = math.max(minX, math.min(maxX, position.x * width))
    local y = math.max(minY, math.min(maxY, position.y * height))
    frame:SetPoint(item.point, UIParent, "BOTTOMLEFT", x, y)
end

function ns.RegisterMover(id, label, frame, width, height, point, x, y, relativeTo, relativePoint, padding)
    if type(iiUiCharacterDB.positions) ~= "table" then iiUiCharacterDB.positions = {} end
    local item = {
        id = id, label = label, frame = frame, width = width, height = height,
        point = point, x = x, y = y, relativeTo = relativeTo or UIParent, relativePoint = relativePoint or point,
        padding = padding or {},
    }
    elements[id] = item
    if InCombatLockdown() then
        pendingResize = true
    else
        place(frame, item)
    end
end

local function stopDrag(save)
    if not dragging then return end
    dragging = false
    preview:StopMovingOrSizing()
    preview:SetUserPlaced(false)
    if save and not InCombatLockdown() then
        local anchor = anchors[selected.point]
        local centerX, centerY = preview:GetCenter()
        local x = anchor[1] == 0 and preview:GetLeft() or (anchor[1] == 1 and preview:GetRight() or centerX)
        local y = anchor[2] == 0 and preview:GetBottom() or (anchor[2] == 1 and preview:GetTop() or centerY)
        local width, height = UIParent:GetSize()
        if x and y and width > 0 and height > 0 then
            iiUiCharacterDB.positions[selected.id] = {
                x = (x - UIParent:GetLeft()) / width, y = (y - UIParent:GetBottom()) / height,
            }
            place(selected.frame, selected)
            place(preview, selected)
        end
    end
end

local function selectItem(item)
    stopDrag(false)
    selected = item
    preview:SetSize(item.width, item.height)
    preview.label:SetText(item.label)
    place(preview, item)
    preview:Show()
end

local function createEditor()
    editor = CreateFrame("Frame", "iiUiMoveWindow", UIParent, "BasicFrameTemplateWithInset")
    editor:SetPoint("TOP", UIParent, "TOP", 0, -34)
    editor:SetFrameStrata("DIALOG")
    editor.TitleText:SetText("Расположение элементов iiUi")
    table.insert(UISpecialFrames, "iiUiMoveWindow")

    local hint = editor:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
    hint:SetPoint("TOP", 0, -30)
    hint:SetText("Выбери элемент и перетащи его образец мышью.")
    local function button(text, x, y, action)
        local control = CreateFrame("Button", nil, editor, "UIPanelButtonTemplate")
        control:SetSize(106, 23)
        control:SetPoint("TOPLEFT", x, y)
        control:SetText(text)
        control:SetScript("OnClick", action)
    end
    local index = 0
    for _, id in ipairs(order) do
        local item = elements[id]
        if item then
            button(item.label, 14 + (index % 3) * 114, -50 - math.floor(index / 3) * 27, function() selectItem(item) end)
            index = index + 1
        end
    end
    local footer = 57 + math.ceil(index / 3) * 27
    editor:SetSize(364, footer + 38)
    button("Сбросить", 70, -footer, function()
        if InCombatLockdown() then return end
        stopDrag(false)
        iiUiCharacterDB.positions[selected.id] = nil
        place(selected.frame, selected)
        selectItem(selected)
    end)
    button("Готово", 186, -footer, function() editor:Hide() end)

    -- Образец независим от защищённых заголовков и виден даже вне группы.
    preview = CreateFrame("Frame", nil, UIParent)
    preview:SetFrameStrata("HIGH")
    preview:SetClampedToScreen(true)
    preview:SetMovable(true)
    preview:EnableMouse(true)
    preview:RegisterForDrag("LeftButton")
    local bg = preview:CreateTexture(nil, "BACKGROUND")
    bg:SetAllPoints()
    bg:SetColorTexture(0.25, 0.51, 0.62, 0.85)
    preview.label = preview:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    preview.label:SetPoint("CENTER")
    preview:SetScript("OnDragStart", function()
        if InCombatLockdown() then return end
        dragging = true
        preview:StartMoving()
    end)
    preview:SetScript("OnDragStop", function() stopDrag(true) end)
    editor:SetScript("OnHide", function()
        stopDrag(false)
        preview:Hide()
    end)
end

function ns.OpenMovers()
    if InCombatLockdown() then
        print("iiUi: расположение элементов можно изменить после боя.")
        return
    end
    local first = selected
    for _, id in ipairs(order) do
        if first then break end
        first = elements[id]
    end
    if not first then
        print("iiUi: для перемещения включи рамки персонажей.")
        return
    end
    if not editor then createEditor() end
    editor:Show()
    selectItem(first)
    return true
end

local events = CreateFrame("Frame")
events:RegisterEvent("PLAYER_REGEN_DISABLED")
events:RegisterEvent("PLAYER_REGEN_ENABLED")
events:SetScript("OnEvent", function(_, event)
    if event == "PLAYER_REGEN_DISABLED" then
        if editor then editor:Hide() end
    elseif pendingResize then
        pendingResize = false
        for _, item in pairs(elements) do place(item.frame, item) end
    end
end)
UIParent:HookScript("OnSizeChanged", function()
    if InCombatLockdown() then
        pendingResize = true
        return
    end
    for _, item in pairs(elements) do
        if iiUiCharacterDB.positions[item.id] then place(item.frame, item) end
    end
    if editor and editor:IsShown() then selectItem(selected) end
end)
