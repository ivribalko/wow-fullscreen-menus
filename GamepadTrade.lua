-- Keep trade controls separate from native panel layout and navigation.
local _, addon = ...
local driver = CreateFrame("Frame")
local owner, hint, bound
local click = "CLICK FullscreenMenusTrade:LeftButton"

local function Active()
    if not TradeFrame or not TradeFrame:IsVisible()
        or not addon.HasSquareHint(TradeFrame) or not TradeFrameTradeButton:IsVisible()
        or not InputUtil.IsGamepadUIEnabled() or InCombatLockdown()
        or GetCurrentKeyBoardFocus() or GetCursorInfo() or SpellIsTargeting()
        or GamepadSharedUtility.IsSuspendFooterShown() then return false end

    for i = 1, STATICPOPUP_NUMDIALOGS or 4 do
        local popup = _G["StaticPopup" .. i]
        if popup and popup:IsVisible() then return false end
    end

    -- Trade opens the combined bags. Only their normal footer may share focus.
    local bags = ContainerFrameCombinedBags
    local footer = bags and bags.gamepadFooter
    local manager = GamepadSharedUtility.InputBindingManager
    local stack = manager and manager.bindingSetStack
    local top = stack and stack[#stack]
    if footer and footer.isShown and footer.inputLegend and footer.inputLegend:IsVisible() then
        return top and footer.bindings and top.name == footer.bindings.name
    end
    local focus = GamepadMode and GamepadMode.FrameControlsManager
    return focus and focus.isUIFocused and focus.focusedFrame == TradeFrame
end

local function CanAccept()
    return TradeFrame.acceptState ~= 1 and TradeFrameTradeButton:IsEnabled()
end

local function Initialize()
    owner = CreateFrame("Frame", nil, UIParent, "SecureHandlerStateTemplate")
    owner:SetAttribute("_onstate-combat", [[
        if newstate == "combat" then self:ClearBindings() end
    ]])
    RegisterStateDriver(owner, "combat", "[combat] combat; peace")
    local action = CreateFrame("Button", "FullscreenMenusTrade", UIParent)
    action:EnableMouse(false)
    action:RegisterForClicks("LeftButtonDown")
    action:SetScript("OnClick", function()
        if bound and Active() and CanAccept() then
            TradeFrameTradeButton:Click("LeftButton")
        end
    end)

    hint = addon.CreateSquareHint(TradeFrame, TRADE)
end

local function Refresh()
    local active = Active()
    if active and not owner then Initialize() end
    if active and CanAccept() then
        if GetBindingAction("PAD3", true) ~= click then
            owner:Execute([[self:SetBindingClick(true, "PAD3", "FullscreenMenusTrade", "LeftButton")]])
        end
        bound = GetBindingAction("PAD3", true) == click
    elseif bound then
        if not InCombatLockdown() then owner:Execute([[self:ClearBindings()]]) end
        bound = false
    end
    if active then
        hint:Refresh(bound)
    elseif hint then
        hint:Hide()
    end
end

driver:SetScript("OnUpdate", Refresh)
