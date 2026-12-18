-- Independent cleanup and bank transfer controls for the inventory footer.
local _, addon = ...
local transferOwner, transferButton, transferBound
local driver = CreateFrame("Frame")
local owner, button, hint
local KEY = "PADRSTICK"
local CLICK = "CLICK FullscreenMenusBagCleanup:LeftButton"

local function IsInventoryButton(button)
    if not button or not button.GetBagID or not button.GetID then return false end
    local parent = button:GetParent()
    while parent do
        if parent == ContainerFrameCombinedBags then return true end
        parent = parent:GetParent()
    end
    return false
end

local function GetFooter()
    local bags = ContainerFrameCombinedBags
    return bags and bags:IsShown() and bags.gamepadFooter
end

local function InventoryHasFocus(footer)
    if not footer or not footer.isShown or not footer.inputLegend
        or not footer.inputLegend:IsVisible() then return false end
    if addon.Integration:IsPresentationSuspended() or addon.Integration:IsActionBarEditing() then return false end
    local manager = GamepadSharedUtility and GamepadSharedUtility.InputBindingManager
    local stack = manager and manager.bindingSetStack
    local top = stack and stack[#stack]
    -- A popup, item menu, or Bind picker takes priority over bag cleanup.
    return top and footer.bindings and top.name == footer.bindings.name
        and not GetCurrentKeyBoardFocus()
        and not GamepadSharedUtility.IsSuspendFooterShown()
end

local function CanCleanUp(footer)
    return not InCombatLockdown() and InventoryHasFocus(footer) and not GetCursorInfo()
end

local function DepositTarget(footer)
    if not CanCleanUp(footer) or SpellIsTargeting() or not BankFrame or not BankFrame:IsVisible() then return end
    local bank = BankFrame:GetActiveBankType()
    if not bank or not C_Bank.CanUseBank(bank) then return end
    local item = SmartNavigation and SmartNavigation:GetCurrentButton()
    if not IsInventoryButton(item) or not item:IsVisible() then return end
    local bag, slot = item:GetBagID(), item:GetID()
    if not bag or bag < 0 or bag > (NUM_TOTAL_EQUIPPED_BAG_SLOTS or NUM_BAG_SLOTS) or slot < 1 then return end
    local info = C_Container.GetContainerItemInfo(bag, slot)
    if not info or info.isLocked then return end
    local location = ItemLocation:CreateFromBagAndSlot(bag, slot)
    if C_Bank.IsItemAllowedInBankType(bank, location) then return bank, location end
end

local function Deposit()
    local bank, location = DepositTarget(GetFooter())
    if not bank then return end
    if BankUtil_IsAccountBankDepositRefundable(location) then
        StaticPopup_Show("ACCOUNT_BANK_DEPOSIT_NO_REFUND_CONFIRM", nil, nil, {
            itemToDeposit = Item:CreateFromItemGUID(C_Item.GetItemGUID(location)),
        })
        return
    end
    local bag, slot = location:GetBagAndSlot()
    C_Container.UseContainerItem(bag, slot, nil, bank, false)
end

local function RefreshHint(legend, visible, enabled, deposit)
    local container = legend and legend.promptContainerFrame
    if not UIParent:IsVisible() or not visible or not container or not container:IsVisible() then
        if hint then hint:Hide() end
        return
    end
    if not hint then
        -- Fullscreen menus fade unrelated UIParent children. Keep the visual
        -- independent and follow the inventory footer's own scale and alpha.
        hint = CreateFrame("Frame")
        hint:SetFrameStrata("TOOLTIP")
        hint:SetClampedToScreen(true)
        hint.Background = hint:CreateTexture(nil, "BACKGROUND")
        hint.Background:SetAtlas("gamepad-footer-slot-bg")
        hint.Background:SetPoint("TOPLEFT", -10, 10)
        hint.Background:SetPoint("BOTTOMRIGHT", 10, -10)
        hint.Border = hint:CreateTexture(nil, "BORDER")
        hint.Border:SetAtlas("gamepad-footer-slot-frameneutral")
        hint.Border:SetAllPoints(hint.Background)
        hint:EnableMouse(false)
        hint:SetHeight(24)
        hint.Icon = hint:CreateTexture(nil, "ARTWORK")
        hint.Icon:SetSize(24, 24)
        hint.Icon:SetPoint("LEFT")
        local label = hint:CreateFontString(nil, "OVERLAY", "GameFontNormal")
        label:SetPoint("LEFT", hint.Icon, "RIGHT", 5, 0)
        label:SetText(BAG_CLEANUP_BAGS or "Clean Up Bags")
        hint.cleanupWidth = label:GetStringWidth() + 29
        hint.Square = hint:CreateTexture(nil, "ARTWORK")
        hint.Square:SetSize(24, 24)
        hint.Square:SetPoint("LEFT", label, "RIGHT", 15, 0)
        hint.Move = hint:CreateFontString(nil, "OVERLAY", "GameFontNormal")
        hint.Move:SetPoint("LEFT", hint.Square, "RIGHT", 5, 0)
        hint.Move:SetText("Move to Bank")
    end
    hint.Move:SetShown(deposit)
    hint.Square:SetShown(deposit)
    hint:SetWidth(hint.cleanupWidth + (deposit and hint.Move:GetStringWidth() + 44 or 0))
    if deposit then
        local square = InputIconTextureSetUtility.GetNormalActiveInputIconButtonTexture(GAMEPAD_FACE_LEFT)
        if square then hint.Square:SetAtlas(square) end
    end
    -- Copy coordinates only. Parenting to the prompt container or resizing
    -- its legend can run native layout callbacks from addon code.
    local left, bottom, width, height = container:GetRect()
    if not left or not bottom then hint:Hide(); return end
    local x, y = 10, -10
    for _, key in ipairs(legend.promptFramesAddOrder) do
        local prompt = legend.promptFrames[key]
        if prompt:IsShown() then
            local _, _, _, px, py = prompt:GetPoint(1)
            x, y = px + prompt:GetWidth() + 15, py
        end
    end
    if x + hint:GetWidth() + 10 > width then
        x, y = 10, y - 35
    end
    local top = bottom + height + y
    local overflow = top - hint:GetHeight() < bottom
    hint.Background:SetShown(overflow)
    hint.Border:SetShown(overflow)
    if overflow then
        local scale = container:GetEffectiveScale() / UIParent:GetEffectiveScale()
        -- Include both 10-unit backdrop insets and a gap beside the legend.
        if (left + width + 4 + hint:GetWidth() + 20) * scale <= UIParent:GetWidth() then
            x = width + 4 + 10
            top = bottom + height - 10
        else
            top = bottom + height + hint:GetHeight() + 10
            x = 10
        end
    end
    hint:SetScale(container:GetEffectiveScale())
    hint:SetFrameLevel(math.max(10000, container:GetFrameLevel() + 5))
    hint:ClearAllPoints()
    hint:SetPoint("TOPLEFT", UIParent, "BOTTOMLEFT", left + x, top)
    local atlas = InputIconTextureSetUtility.GetNormalActiveInputIconButtonTexture(GAMEPAD_STICK_RIGHT_PRESS)
    if atlas then hint.Icon:SetAtlas(atlas) end
    hint:SetAlpha(container:GetEffectiveAlpha() * (enabled and 1 or 0.4))
    hint:Show()
end

local function Refresh()
    if not owner and not InCombatLockdown() then
        owner = CreateFrame("Frame", nil, UIParent, "SecureHandlerStateTemplate")
        owner:SetAttribute("_onstate-combat", [[
            if newstate == "combat" then self:ClearBindings() end
        ]])
        RegisterStateDriver(owner, "combat", "[combat] combat; peace")
        transferOwner = CreateFrame("Frame", nil, UIParent, "SecureHandlerStateTemplate")
        transferOwner:SetAttribute("_onstate-combat", owner:GetAttribute("_onstate-combat"))
        RegisterStateDriver(transferOwner, "combat", "[combat] combat; peace")
        transferButton = CreateFrame("Button", "FullscreenMenusMoveToBank", UIParent)
        transferButton:EnableMouse(false)
        transferButton:RegisterForClicks("AnyDown")
        transferButton:SetScript("OnClick", Deposit)
        button = CreateFrame("Button", "FullscreenMenusBagCleanup", UIParent)
        button:EnableMouse(false)
        button:RegisterForClicks("AnyDown")
        button:SetScript("OnClick", function()
            if CanCleanUp(GetFooter()) then C_Container.SortBags() end
        end)
    end
    -- Older Forever Tweaks releases still bind both buttons. Yield to their
    -- driver so the two addons never compete for overrides or show two hints.
    local footer = not _G.ForeverTweaksBagCleanup and GetFooter()
    local focused = InventoryHasFocus(footer)
    local enabled = CanCleanUp(footer)
    local legend = footer and footer.inputLegend
    local deposit = DepositTarget(footer) ~= nil
    RefreshHint(legend, focused, enabled, deposit)
    if not owner or InCombatLockdown() then transferBound = nil; return end
    if deposit then
        if GetBindingAction("PAD3", true) ~= "CLICK FullscreenMenusMoveToBank:LeftButton" then
            transferOwner:Execute([[self:SetBindingClick(true, "PAD3", "FullscreenMenusMoveToBank", "LeftButton")]])
        end
        transferBound = true
    elseif transferBound then
        transferOwner:Execute([[self:ClearBindings()]])
        transferBound = nil
    end
    if enabled then
        if GetBindingAction(KEY, true) ~= CLICK then
            owner:Execute([[self:SetBindingClick(true, "PADRSTICK", "FullscreenMenusBagCleanup", "LeftButton")]])
        end
    else
        owner:Execute([[self:ClearBindings()]])
    end
end

driver:RegisterEvent("PLAYER_LOGIN")
driver:RegisterEvent("PLAYER_REGEN_ENABLED")
driver:RegisterEvent("PLAYER_REGEN_DISABLED")
driver:SetScript("OnEvent", Refresh)
-- Reconcile native footer rebuilds before rendering instead of displaying a
-- partial panel until a timer expires. Keep native focus/layout callbacks untouched.
driver:SetScript("OnUpdate", function()
    if IsLoggedIn() then Refresh() end
end)
