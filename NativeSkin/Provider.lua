local addon, ns = ...
local events = CreateFrame("Frame")
local consumers = {}
local themes = { native = true, minimal = true, modern = true }
local activeTheme
local sizeEvents = { "UI_SCALE_CHANGED", "DISPLAY_SIZE_CHANGED", "EDIT_MODE_LAYOUTS_UPDATED" }

-- Publish before ADDON_LOADED so earlier listeners can register regardless of
-- dispatch order. Never deliver a default before saved variables are ready.
local provider = { apiVersion = 1 }
NativeSkin = provider

function provider:GetTheme()
    return activeTheme
end

local function Deliver(consumer)
    if consumer.delivered == activeTheme then return end
    consumer.delivered = activeTheme
    xpcall(function() consumer.apply(activeTheme) end, geterrorhandler())
end

local function Deferred()
    if InCombatLockdown() then
        events:RegisterEvent("PLAYER_REGEN_ENABLED")
        return true
    end
    return false
end

local function Refresh()
    if Deferred() then return end
    events:UnregisterEvent("PLAYER_REGEN_ENABLED")
    if activeTheme ~= NativeSkinDB.theme then
        activeTheme = NativeSkinDB.theme
        for _, event in ipairs(sizeEvents) do
            if activeTheme == "modern" then events:RegisterEvent(event)
            else events:UnregisterEvent(event) end
        end
        xpcall(function() ns.ApplySkins(activeTheme) end, geterrorhandler())
    elseif activeTheme == "modern" then
        xpcall(ns.ResizeEdges, geterrorhandler())
    end
    -- A renderer can load another module while handling this notification.
    for _, id in ipairs(ns.Participants()) do
        Deliver(consumers[id])
    end
end

function provider:RegisterConsumer(addonID, applyAppearance)
    if type(addonID) ~= "string" or addonID == "" or type(applyAppearance) ~= "function" then
        return false
    end
    local previous = consumers[addonID]
    if previous and previous.apply == applyAppearance then return true end

    local consumer = { apply = applyAppearance }
    consumers[addonID] = consumer
    if activeTheme and not Deferred() then Deliver(consumer) end
    return true
end

function ns.Participants()
    local names = {}
    for id in pairs(consumers) do names[#names + 1] = id end
    table.sort(names)
    return names
end

function ns.SetTheme(theme)
    if not themes[theme] or theme == NativeSkinDB.theme then return end
    NativeSkinDB.theme = theme
    Refresh()
end

events:RegisterEvent("ADDON_LOADED")
events:SetScript("OnEvent", function(self, event, name)
    if event == "ADDON_LOADED" then
        if name ~= addon then return end
        self:UnregisterEvent(event)
        if type(NativeSkinDB) ~= "table" then NativeSkinDB = {} end
        if not themes[NativeSkinDB.theme] then NativeSkinDB.theme = "native" end
        if not IsLoggedIn() then
            self:RegisterEvent("PLAYER_LOGIN")
            return
        end
    elseif event == "PLAYER_LOGIN" then
        self:UnregisterEvent(event)
    elseif event ~= "PLAYER_REGEN_ENABLED" then
        if not Deferred() then ns.ResizeEdges() end
        return
    end
    local firstActivation = not activeTheme
    Refresh()
    if firstActivation and activeTheme then ns.RegisterSettings() end
end)
