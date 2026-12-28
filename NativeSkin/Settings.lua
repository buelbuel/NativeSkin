local _, ns = ...

local function Options()
    local options = Settings.CreateControlTextContainer()
    options:Add("native", "Native", "Use original Blizzard artwork.")
    options:Add("minimal", "Minimal", "Reduce borders and decoration.")
    options:Add("modern", "Modern", "Use charcoal surfaces and thin edges.")
    return options:GetData()
end

local function Build(page, layout)
    local setting = Settings.RegisterProxySetting(page, "NativeSkin_Theme",
        Settings.VarType.String, "Global appearance", "native",
        function() return NativeSkinDB.theme end, ns.SetTheme)
    Settings.CreateDropdown(page, setting, Options,
        "Styles the Micro Menu, Bag Bar, bags, bank and participating addons. Changes during combat apply after combat. Disable NativeSkin and reload to use local preferences.")

    layout:AddInitializer(CreateSettingsButtonInitializer("Participating addons",
        "List in chat", ns.Report, "Show applied, failed and pending appearances.", false))
    layout:AddInitializer(CreateSettingsButtonInitializer("Failed appearances", "Retry", function()
        ns.SetTheme(NativeSkinDB.theme)
    end, "Reapply window art and retry pending or failed addons. Successful addons keep their appearance.", false))
end

function ns.RegisterSettings()
    local page = ns.RegisterSuitePage(Build)
    SLASH_NATIVESKIN1 = "/nskin"
    SlashCmdList.NATIVESKIN = function()
        if InCombatLockdown() then
            print("NativeSkin | Open settings after combat.")
            return
        end
        Settings.OpenToCategory(page:GetID())
    end
end
