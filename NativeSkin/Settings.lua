local addon, ns = ...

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
        "Only participating addons use this choice. Changes during combat apply after combat. Disable NativeSkin and reload to use local preferences.")

    local function ListParticipants()
        local names = ns.Participants()
        if #names == 0 then
            print("NativeSkin | No addons have registered. Your choice is saved.")
        else
            print("NativeSkin | Registered addons: "..table.concat(names, ", "))
        end
    end
    local function Status()
        local count = #ns.Participants()
        return count == 0 and "None registered" or "List in chat ("..count..")"
    end
    layout:AddInitializer(CreateSettingsButtonInitializer("Participating addons",
        Status, ListParticipants, "Show addons registered for appearance changes this session.", false))
    layout:AddInitializer(CreateSettingsListSectionHeaderInitializer("This build leaves Blizzard artwork unchanged."))
end

function ns.RegisterSettings()
    local page = ns.RegisterSuitePage(addon, Build)
    SLASH_NATIVESKIN1 = "/nskin"
    SlashCmdList.NATIVESKIN = function()
        if InCombatLockdown() then
            print("NativeSkin | Open settings after combat.")
            return
        end
        Settings.OpenToCategory(page:GetID())
    end
end
