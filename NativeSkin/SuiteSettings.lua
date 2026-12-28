local name, ns = ...

-- Each participating product can ship this helper. Share only session handles.
function ns.RegisterSuitePage(build)
    local suite = NativeSuiteSettingsV1
    if not suite then
        local root, layout = Settings.RegisterVerticalLayoutCategory("NativeSuite")
        root:SetShouldSortAlphabetically(true)
        suite = { root = root, layout = layout, pages = {} }
        NativeSuiteSettingsV1 = suite
    end

    if suite.pages[name] then return suite.pages[name] end
    local page, layout = Settings.RegisterVerticalLayoutSubcategory(suite.root, name)
    suite.pages[name] = page
    xpcall(function() build(page, layout) end, geterrorhandler())

    local function Open()
        if InCombatLockdown() then
            print("NativeSuite | Open settings after combat.")
            return
        end
        Settings.OpenToCategory(page:GetID())
    end
    suite.layout:AddInitializer(CreateSettingsButtonInitializer(name, "Open", Open,
        "Open "..name.." settings.", false))

    -- For a parented category Forever refreshes the list without adding a root.
    if suite.registered then
        Settings.RegisterAddOnCategory(page)
    else
        Settings.RegisterAddOnCategory(suite.root)
        suite.registered = true
    end
    return page
end
