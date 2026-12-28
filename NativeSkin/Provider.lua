local addon, ns = ...
local events = CreateFrame("Frame")
local consumers = {}
local themes = { native = true, minimal = true, modern = true }
local activeTheme, skinStatus

-- Earlier ADDON_LOADED listeners can register before saved variables are ready.
local provider = { apiVersion = 1 }
NativeSkin = provider

function provider:GetTheme()
    return activeTheme
end

local function Deferred()
    if InCombatLockdown() then
        events:RegisterEvent("PLAYER_REGEN_ENABLED")
        return true
    end
end

local function Deliver(consumer)
    if consumer.running or consumer.applied == activeTheme then return end
    local theme = activeTheme
    consumer.running = true
    local ok, result = xpcall(function() return consumer.apply(theme) end, geterrorhandler())
    consumer.running = nil
    -- A partial failure also invalidates the previous theme.
    if ok and result ~= false then
        consumer.applied, consumer.failed = theme, nil
    else
        consumer.applied, consumer.failed = nil, theme
    end
end

function provider:RegisterConsumer(addonID, applyAppearance)
    if type(addonID) ~= "string" or addonID == "" or type(applyAppearance) ~= "function" then
        return false
    end
    local consumer = consumers[addonID]
    if not consumer or consumer.apply ~= applyAppearance then
        consumer = { apply = applyAppearance }
        consumers[addonID] = consumer
    end
    if activeTheme and consumer.applied ~= activeTheme and not Deferred() then Deliver(consumer) end
    return true
end

function ns.Participants()
    local names = {}
    for id in pairs(consumers) do names[#names + 1] = id end
    table.sort(names)
    return names
end

function ns.Report()
    print("NativeSkin | Window artwork", skinStatus or "pending")
    if not next(consumers) then print("NativeSkin | None registered") end
    for _, id in ipairs(ns.Participants()) do
        local c = consumers[id]
        print(id, c.applied and ("applied "..c.applied) or c.failed and ("failed "..c.failed) or "registered")
    end
end

local function Paint(inventoryOnly)
    local ok = xpcall(function() ns.ApplySkins(activeTheme, inventoryOnly) end, geterrorhandler())
    if not inventoryOnly or not ok then
        skinStatus = (ok and "applied " or "failed ")..activeTheme
    end
end

local function Refresh()
    if Deferred() then return end
    events:UnregisterEvent("PLAYER_REGEN_ENABLED")
    activeTheme = NativeSkinDB.theme
    Paint()
    -- A renderer can register another product during this notification.
    for _, id in ipairs(ns.Participants()) do Deliver(consumers[id]) end
end

function ns.SetTheme(theme)
    if not themes[theme] then return end
    NativeSkinDB.theme = theme
    Refresh()
end

-- Several separate bags can open together. Revisit only known shells, after
-- Blizzard's layout pass, without notifying unrelated product renderers.
local queued, fullLayout
local function LayoutChanged(inventoryOnly)
    if not activeTheme or activeTheme == "native" then return end
    if inventoryOnly ~= true then fullLayout = true end
    if queued then return end
    queued = true
    C_Timer.After(0, function()
        local bagsOnly = not fullLayout
        queued, fullLayout = nil, nil
        if activeTheme ~= "native" and not Deferred() then Paint(bagsOnly) end
    end)
end

local function Start()
    Refresh()
    for _, event in ipairs({"PLAYER_ENTERING_WORLD", "UI_SCALE_CHANGED", "DISPLAY_SIZE_CHANGED",
        "EDIT_MODE_LAYOUTS_UPDATED", "BANKFRAME_OPENED"}) do events:RegisterEvent(event) end
    EventRegistry:RegisterCallback("ContainerFrame.OpenBag", function() LayoutChanged(true) end, events)
    for _, id in ipairs({"Blizzard_MicroMenu", "Blizzard_MainMenuBarBagButtons", "Blizzard_UIPanels_Game"}) do
        if C_AddOns.DoesAddOnExist(id) and not C_AddOns.IsAddOnLoaded(id) then
            EventUtil.ContinueOnAddOnLoaded(id, LayoutChanged)
        end
    end
    ns.RegisterSettings()
end

events:RegisterEvent("ADDON_LOADED")
events:SetScript("OnEvent", function(self, event, name)
    if event == "ADDON_LOADED" then
        if name ~= addon then return end
        self:UnregisterEvent(event)
        if type(NativeSkinDB) ~= "table" then NativeSkinDB = {} end
        if not themes[NativeSkinDB.theme] then NativeSkinDB.theme = "native" end
        EventUtil.ContinueOnPlayerLogin(Start)
    elseif event == "PLAYER_REGEN_ENABLED" then
        Refresh()
    else
        LayoutChanged(event == "BANKFRAME_OPENED")
    end
end)
