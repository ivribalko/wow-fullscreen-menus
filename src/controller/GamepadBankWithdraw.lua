-- Handle Square withdrawal and R3 cleanup in the shared bank footer.
local _, addon = ...
local driver = CreateFrame("Frame")
local owner, hint
local bag, slot, itemID
local click = "CLICK FullscreenMenusBankWithdraw:LeftButton"

local cleanupClick = "CLICK FullscreenMenusBankCleanup:LeftButton"
local boundBankType

local function ActivePanel()
    if BankCleanUpConfirmationPopup and BankCleanUpConfirmationPopup:IsShown() then return end
    if not BankFrame or not BankFrame:IsVisible()
        or not addon.HasSquareHint(BankFrame) or InCombatLockdown() then return end
    local manager = GamepadMode and GamepadMode.FrameControlsManager
    local panel = BankFrame.BankPanel
    if not panel or not manager or not manager.isUIFocused or not SmartNavigation
        or (manager.focusedFrame ~= BankFrame and manager.focusedFrame ~= panel)
        or GamepadSharedUtility.IsSuspendFooterShown() or GetCurrentKeyBoardFocus()
        or GetCursorInfo() or SpellIsTargeting() then return end

    return panel
end

local function Selection(panel)
    if not panel then return end
    local button = SmartNavigation:GetCurrentButton()
    if not button or button:GetParent() ~= panel or not button:IsVisible()
        or not button.GetBankTabID or not button.GetContainerSlotID then return end
    local bankType = button:GetBankType()
    if bankType ~= BankFrame:GetActiveBankType() or not C_Bank.CanUseBank(bankType) then return end
    local tab, index = button:GetBankTabID(), button:GetContainerSlotID()
    if not tab or not index then return end
    local info = C_Container.GetContainerItemInfo(tab, index)
    if info and info.itemID and not info.isLocked then return tab, index, info.itemID end
end

local function CleanupTarget(panel)
    local sort = panel and panel.AutoSortButton
    if not sort or not panel:IsVisible() or not sort:IsEnabled() then return end
    local bankType = BankFrame:GetActiveBankType()
    if bankType and C_Bank.CanUseBank(bankType) and C_Bank.FetchNumPurchasedBankTabs(bankType) > 0 then
        return bankType, sort
    end
end

local function Initialize()
    owner = CreateFrame("Frame", nil, UIParent, "SecureHandlerStateTemplate")
    owner:SetAttribute("_onstate-combat", [[
        if newstate == "combat" then self:ClearBindings() end
    ]])
    RegisterStateDriver(owner, "combat", "[combat] combat; peace")
    local action = CreateFrame("Button", "FullscreenMenusBankWithdraw", UIParent)
    action:EnableMouse(false)
    action:RegisterForClicks("AnyDown")
    action:SetScript("OnClick", function()
        local tab, index, id = Selection(ActivePanel())
        if tab and tab == bag and index == slot and id == itemID then
            C_Container.UseContainerItem(tab, index)
        end
    end)

    local cleanup = CreateFrame("Button", "FullscreenMenusBankCleanup", UIParent)
    cleanup:EnableMouse(false)
    cleanup:RegisterForClicks("AnyDown")
    cleanup:SetScript("OnClick", function()
        local bankType, sort = CleanupTarget(ActivePanel())
        if bankType and bankType == boundBankType then sort:AutoSortBank() end
    end)

    hint = addon.CreateSquareHint(BankFrame, "Move to Inventory")
end

local function Refresh()
    local panel = ActivePanel()
    if panel and not owner then Initialize() end
    local tab, index, id = Selection(panel)
    local bankType = CleanupTarget(panel)
    if ((bag and not tab) or (boundBankType and not bankType)) and not InCombatLockdown() then
        owner:Execute([[self:ClearBindings()]])
    end
    if bankType and GetBindingAction("PADRSTICK", true) ~= cleanupClick then
        owner:Execute([[self:SetBindingClick(true, "PADRSTICK", "FullscreenMenusBankCleanup", "LeftButton")]])
    end
    boundBankType = bankType
    if tab then
        if GetBindingAction("PAD3", true) ~= click then
            owner:Execute([[self:SetBindingClick(true, "PAD3", "FullscreenMenusBankWithdraw", "LeftButton")]])
        end
    end
    bag, slot, itemID = tab, index, id
    if panel then
        local label = BAG_CLEANUP_BANK or "Clean Up Bank"
        if BankFrame:GetActiveBankType() == Enum.BankType.Account then
            label = BAG_CLEANUP_ACCOUNT_BANK or "Clean Up Account Bank"
        end
        hint:Refresh(tab and GetBindingAction("PAD3", true) == click, label,
            bankType ~= nil and GetBindingAction("PADRSTICK", true) == cleanupClick)
    elseif hint then
        hint:Hide()
    end
end

-- Observe navigation without hooking native focus or changing bank item buttons.
driver:SetScript("OnUpdate", Refresh)
