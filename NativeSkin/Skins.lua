local _, ns = ...
local original, surfaces, edges, headers = {}, {}, {}, {}

-- Only the alpha of identified decorative regions changes. Blizzard still
-- controls their visibility, state transitions and artwork.
local function Suppress(art)
    if not art or (art.IsForbidden and art:IsForbidden()) then return false end
    if original[art] == nil then
        local alpha = art:GetAlpha()
        if issecretvalue(alpha) then return false end
        original[art] = alpha
    end
    art:SetAlpha(0)
    return true
end

local function Pixel(frame)
    local scale = frame:GetEffectiveScale()
    if issecretvalue(scale) or not scale or scale <= 0 then return 1 end
    local unit = PixelUtil.GetPixelToUIUnitFactor()
    if issecretvalue(unit) or not unit or unit <= 0 then return 1 end
    return unit / scale
end

local function Surface(frame, inset)
    local fill = frame:CreateTexture(nil, "BACKGROUND", nil, -7)
    fill:SetPoint("TOPLEFT", frame, "TOPLEFT", inset, -inset)
    fill:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -inset, inset)
    fill:SetColorTexture(22/255, 23/255, 25/255, 1)
    surfaces[frame] = fill
    return fill
end

local function SizeEdge(frame, lines)
    local pixel = Pixel(frame)
    for i, line in ipairs(lines) do
        if i <= 2 then line:SetHeight(pixel) else line:SetWidth(pixel) end
    end
end

function ns.ResizeEdges()
    for frame, lines in pairs(edges) do
        if not frame:IsForbidden() then SizeEdge(frame, lines) end
    end
end

local function Edge(frame, anchor, modern)
    local lines = edges[frame]
    if not lines then
        if not modern then return end
        lines = {}
        edges[frame] = lines
        for i, side in ipairs({"TOP", "BOTTOM", "LEFT", "RIGHT"}) do
            local line = frame:CreateTexture(nil, "ARTWORK", nil, -7)
            line:SetColorTexture(8/255, 9/255, 11/255, 1)
            if i <= 2 then
                line:SetPoint(side.."LEFT", anchor, side.."LEFT")
                line:SetPoint(side.."RIGHT", anchor, side.."RIGHT")
            else
                line:SetPoint("TOP"..side, anchor, "TOP"..side)
                line:SetPoint("BOTTOM"..side, anchor, "BOTTOM"..side)
            end
            lines[i] = line
        end
    end
    if modern then SizeEdge(frame, lines) end
    for _, line in ipairs(lines) do line:SetShown(modern) end
end

local function MicroButtons(modern)
    if not MicroMenu or MicroMenu:IsForbidden() then return end
    Suppress(MicroMenu.BorderArt)
    Suppress(MicroMenu.BackgroundArt)
    -- Forever overlaps the button bounds by five units. Inset the artwork
    -- without shrinking the click targets or touching the pushed background.
    for _, button in ipairs({MicroMenu:GetChildren()}) do
        if not button:IsForbidden() and button.layoutIndex and button.PushedBackground
            and Suppress(button.Background) then
            local fill = surfaces[button] or Surface(button, 3)
            fill:SetShown(modern)
            Edge(button, fill, modern)
        end
    end
end

local function BagButtons(modern)
    if not BagsBar or BagsBar:IsForbidden() or not MainMenuBarBagManager then return end
    Suppress(BagsBar.BorderArt)
    for _, button in MainMenuBarBagManager:EnumerateBagButtons() do
        -- The normal atlas is the surround. The separate icon, slot highlight,
        -- pushed atlas, fly-in animation and count belong to Blizzard.
        local parent = not button:IsForbidden() and button:GetParent()
        if parent and (parent == BagsBar or parent == BagSlotCluster)
            and button.icon and Suppress(button:GetNormalTexture()) then
            local fill = surfaces[button] or Surface(button, 1)
            fill:SetAlpha(modern and 1 or .42)
            fill:Show()
            Edge(button, button.icon, modern)
        end
    end
end

local function InventoryWindow(frame, modern)
    if not frame or frame:IsForbidden() or not frame.Bg or not frame.NineSlice then return end
    -- Keep portraits and the native dropdown hit targets attached to them.
    -- Bag contents and bank pages can be recycled. Only the shell is stable.
    if not Suppress(frame.Bg) then return end
    Suppress(frame.NineSlice)
    if frame == BankFrame then
        Suppress(frame.Background)
        Suppress(frame.TopTileStreaks)
        if frame.BankPanel then
            Suppress(frame.BankPanel.NineSlice)
            Suppress(frame.BankPanel.EdgeShadows)
        end
    else
        Suppress(frame.Background1Slot)
    end

    local fill = surfaces[frame] or Surface(frame, 0)
    fill:SetAlpha(modern and 1 or .86)
    fill:Show()
    local header = headers[frame]
    if modern and not header then
        header = frame:CreateTexture(nil, "BACKGROUND", nil, -6)
        header:SetPoint("TOPLEFT", 1, -1)
        header:SetPoint("TOPRIGHT", -1, -1)
        header:SetHeight(20)
        header:SetColorTexture(32/255, 34/255, 38/255, 1)
        headers[frame] = header
    end
    if header then header:SetShown(modern) end
    Edge(frame, fill, modern)
end

local function Inventory(modern)
    InventoryWindow(ContainerFrameCombinedBags, modern)
    if ContainerFrameContainer and ContainerFrameContainer.ContainerFrames then
        for _, frame in ipairs(ContainerFrameContainer.ContainerFrames) do
            InventoryWindow(frame, modern)
        end
    end
    InventoryWindow(BankFrame, modern)
end

function ns.ApplySkins(theme)
    if theme == "native" then
        for art, alpha in pairs(original) do
            if not art.IsForbidden or not art:IsForbidden() then
                art:SetAlpha(alpha)
                original[art] = nil
            end
        end
        for _, header in pairs(headers) do header:Hide() end
        for _, fill in pairs(surfaces) do fill:Hide() end
        for _, lines in pairs(edges) do
            for _, line in ipairs(lines) do line:Hide() end
        end
        return
    end

    local modern = theme == "modern"
    MicroButtons(modern)
    BagButtons(modern)
    Inventory(modern)
end
