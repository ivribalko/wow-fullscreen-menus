local _, NS = ...
local Layout = NS.Layout

-- Previews focused quest rewards and merchant items on the conversation model.
local driver = CreateFrame("Frame")
local owner, button, hint, hintLegend
local tooltipHint, tooltipsHidden
local TOOLTIP_CLICK = "CLICK FullscreenMenusQuestRewardPreview:RightButton"
local KEY = "PAD4"
local CLICK = "CLICK FullscreenMenusQuestRewardPreview:LeftButton"

local function GetFooter()
    if MerchantFrame and MerchantFrame:IsVisible() then return MerchantFrame.gamepadFooter end
    return QuestFrame and QuestFrame:IsVisible() and QuestFrame.gamepadFooter
end

local function RewardsHaveFocus(footer)
    local accepting = QuestFrameDetailPanel and QuestFrameDetailPanel:IsVisible()
    local claiming = QuestFrameRewardPanel and QuestFrameRewardPanel:IsVisible()
    if not UIParent:IsVisible() or not (accepting or claiming)
        or not QuestInfoFrame or QuestInfoFrame.questLog
        or not footer or not footer.isShown or not footer.inputLegend
        or not footer.inputLegend:IsVisible() or GetCurrentKeyBoardFocus() then return false end
    local manager = GamepadMode and GamepadMode.FrameControlsManager
    if not manager or not manager.isUIFocused or manager.focusedFrame ~= QuestFrame then return false end
    local bindings = GamepadSharedUtility and GamepadSharedUtility.InputBindingManager
    local stack = bindings and bindings.bindingSetStack
    local top = stack and stack[#stack]
    return top and footer.bindings and top.name == footer.bindings.name
        and not GamepadSharedUtility.IsSuspendFooterShown()
end

local function GetMerchantPreviewLink(footer)
    local manager = GamepadMode and GamepadMode.FrameControlsManager
    if MerchantFrame.selectedTab ~= 1 or not manager or not manager.isUIFocused
        or manager.focusedFrame ~= MerchantFrame or GetCurrentKeyBoardFocus()
        or not SmartNavigation or GamepadSharedUtility.IsSuspendFooterShown() then return end
    if footer and footer.bindings then
        local stack = GamepadSharedUtility.InputBindingManager.bindingSetStack
        local top = stack and stack[#stack]
        if not top or top.name ~= footer.bindings.name then return end
    end
    local focused = SmartNavigation:GetCurrentButton()
    if not focused or not focused:IsVisible() then return end
    for slot = 1, MERCHANT_ITEMS_PER_PAGE do
        local row = _G["MerchantItem" .. slot]
        local item = _G["MerchantItem" .. slot .. "ItemButton"]
        if item and (focused == item or focused == row) and item.hasItem and item:IsVisible() then
            local link = GetMerchantItemLink(item:GetID())
            if link and C_Item.IsDressableItemByID(link) and NS.ConversationModels:CanPreviewReward() then
                return link
            end
            return
        end
    end
end

local function GetRewardActions(footer)
    if MerchantFrame and MerchantFrame:IsVisible() then return GetMerchantPreviewLink(footer) end
    if not RewardsHaveFocus(footer) or not SmartNavigation then return end
    local focused = SmartNavigation:GetCurrentButton()
    if not focused or not focused:IsVisible() or focused.objectType ~= "item"
        or (focused.type ~= "choice" and focused.type ~= "reward") then return end
    local rewards = QuestInfoFrame.rewardsFrame
    if not rewards or not rewards.RewardButtons then return end
    -- Verify membership instead of trusting a stale navigation button or item choice.
    for _, reward in ipairs(rewards.RewardButtons) do
        if reward == focused then
            local link = GetQuestItemLink(reward.type, reward:GetID())
            local preview = link and C_Item.IsDressableItemByID(link)
                and NS.ConversationModels:CanPreviewReward() and link
            return preview, reward
        end
    end
end

-- Merchant footers can attach their legend directly to a shop subpanel.
local function FindVisibleLegend(panel)
    for _, child in ipairs({ panel:GetChildren() }) do
        if not child:IsForbidden() and child:IsVisible() then
            if child.promptContainerFrame and child.promptFramesAddOrder then return child end
            local nested = FindVisibleLegend(child)
            if nested then return nested end
        end
    end
end

local merchantLegend
local function RefreshHint(legend, link, showTooltipHint, enabled)
    local container = legend.promptContainerFrame
    if not container then return end
    if not hint then
        hint = CreateFrame("Frame", nil, container, "InputPromptOneIconWithTextTemplate")
        hint.ignoreInLayout = true
        hint:SetPromptInputIconKey(1, GAMEPAD_FACE_TOP)
    end
    if hint:GetParent() ~= container then hint:SetParent(container) end
    if showTooltipHint and not tooltipHint then
        tooltipHint = CreateFrame("Frame", nil, container, "InputPromptOneIconWithTextTemplate")
        tooltipHint.ignoreInLayout = true
        tooltipHint:SetPromptInputIconKey(1, GAMEPAD_STICK_RIGHT_PRESS)
        tooltipHint:SetPromptText("Tooltips")
    end
    if showTooltipHint and tooltipHint:GetParent() ~= container then tooltipHint:SetParent(container) end
    hintLegend = legend

    -- Read native prompt bounds afresh; never register in native layout tables
    -- or hook their methods, which run in protected controller focus paths.
    local last, right, bottom = nil, Layout.promptPadding, Layout.promptIconSize + Layout.promptPadding
    for _, key in ipairs(legend.promptFramesAddOrder) do
        local prompt = legend.promptFrames[key]
        if prompt:IsShown() then
            local _, _, _, x, y = prompt:GetPoint(1)
            right = math.max(right, x + prompt:GetWidth() + Layout.promptPadding)
            bottom = math.max(bottom, -y + Layout.promptIconSize + Layout.promptPadding)
            last = prompt
        end
    end
    local width = legend.wrapAroundRowWidth and container:GetWidth() or right
    local height = bottom
    local function PlacePrompt(prompt)
        local x, y = Layout.promptPadding, -Layout.promptPadding
        if last then
            local _, _, _, lastX, lastY = last:GetPoint(1)
            x, y = lastX + last:GetWidth() + Layout.promptGap, lastY
        end
        if legend.wrapAroundRowWidth and x + prompt:GetWidth() + Layout.promptPadding > width then
            x, y = Layout.promptPadding, y - Layout.promptIconSize - Layout.promptRowGap
        end
        if not legend.wrapAroundRowWidth then width = x + prompt:GetWidth() + Layout.promptPadding end
        height = math.max(height, -y + Layout.promptIconSize + Layout.promptPadding)
        local point, relative, relativePoint, oldX, oldY = prompt:GetPoint(1)
        if point ~= "TOPLEFT" or relative ~= container or relativePoint ~= "TOPLEFT"
            or oldX ~= x or oldY ~= y then
            prompt:ClearAllPoints()
            prompt:SetPoint("TOPLEFT", container, "TOPLEFT", x, y)
        end
        last = prompt
        prompt:SetAlpha(enabled and 1 or 0.4)
    end
    if link then
        local label = NS.ConversationModels:GetPreviewSlot(link) and "Reset" or "Try On"
        if hint.previewLabel ~= label then
            hint:SetPromptText(label)
            hint.previewLabel = label
        end
        PlacePrompt(hint)
    end
    if showTooltipHint then PlacePrompt(tooltipHint) end
    if tooltipHint then tooltipHint:SetShown(showTooltipHint and true or false) end
    if container:GetWidth() ~= width or container:GetHeight() ~= height then
        container:SetSize(width, height)
    end
    if legend:GetHeight() ~= height then legend:SetHeight(height) end
    if not legend.wrapAroundRowWidth then
        local legendWidth = width + (legend.modifierFrame and legend.modifierFrame:GetWidth() or 0)
        if legend:GetWidth() ~= legendWidth then legend:SetWidth(legendWidth) end
    end
    if legend.modifierFrame and legend.modifierFrame:GetHeight() ~= height then
        legend.modifierFrame:SetHeight(height)
    end
    hint:SetShown(link and true or false)
end

-- Keep the native reward tooltip beside the quest page as focus moves.
local function PositionRewardTooltip()
    if not ((QuestFrameRewardPanel and QuestFrameRewardPanel:IsVisible())
        or (QuestFrameDetailPanel and QuestFrameDetailPanel:IsVisible()))
        or not QuestInfoFrame or QuestInfoFrame.questLog or not GameTooltip:IsShown() then return end
    local rewards = QuestInfoFrame.rewardsFrame
    local tooltipOwner = GameTooltip:GetOwner()
    if not rewards or not tooltipOwner or tooltipOwner:IsForbidden() then return end
    while tooltipOwner ~= rewards do
        tooltipOwner = tooltipOwner:GetParent()
        if not tooltipOwner or tooltipOwner:IsForbidden() then return end
    end
    local point, relative, relativePoint, x, y = GameTooltip:GetPoint(1)
    if point == "TOPLEFT" and relative == QuestFrame and relativePoint == "TOPRIGHT"
        and x == Layout.edgeMargin and y == 0 then return end
    GameTooltip:SetAnchorType("ANCHOR_NONE")
    GameTooltip:ClearAllPoints()
    GameTooltip:SetPoint("TOPLEFT", QuestFrame, "TOPRIGHT", Layout.edgeMargin, 0)
end

-- Preserve native tooltip content and focus while the reward is concealed.
local savedAlpha = {}
local function ConcealTooltip(frame)
    if not frame:IsShown() then return end
    local alpha = frame:GetAlpha()
    if alpha ~= 0 then
        savedAlpha[frame] = alpha
        frame:SetAlpha(0)
    end
end

local function RefreshRewardTooltip(reward)
    PositionRewardTooltip()
    if tooltipsHidden and reward and GameTooltip:IsShown() and GameTooltip:GetOwner() == reward then
        ConcealTooltip(GameTooltip)
        if GameTooltip.shoppingTooltips then
            for _, tooltip in ipairs(GameTooltip.shoppingTooltips) do
                ConcealTooltip(tooltip)
            end
        end
    elseif next(savedAlpha) then
        -- These frames are shared with other menus and mouse hover.
        for frame, alpha in pairs(savedAlpha) do
            if frame:GetAlpha() == 0 then frame:SetAlpha(alpha) end
            savedAlpha[frame] = nil
        end
    end
end

local function Refresh(_, event)
    if event == "QUEST_FINISHED" or not QuestFrame or not QuestFrame:IsShown() then
        tooltipsHidden = false
    end
    if not owner and not InCombatLockdown() then
        owner = CreateFrame("Frame", nil, UIParent, "SecureHandlerStateTemplate")
        owner:SetAttribute("_onstate-combat", [[
            if newstate == "combat" then self:ClearBindings() end
        ]])
        RegisterStateDriver(owner, "combat", "[combat] combat; peace")
        button = CreateFrame("Button", "FullscreenMenusQuestRewardPreview", UIParent)
        button:EnableMouse(false)
        button:RegisterForClicks("AnyDown")
        button:SetScript("OnClick", function(_, click)
            if InCombatLockdown() then return end
            local link, reward = GetRewardActions(GetFooter())
            if click == "RightButton" then
                if reward then
                    tooltipsHidden = not tooltipsHidden
                    RefreshRewardTooltip(reward)
                end
            elseif link then NS.ConversationModels:PreviewReward(link) end
        end)
    end
    local footer = GetFooter()
    local link, reward = GetRewardActions(footer)
    RefreshRewardTooltip(reward)
    local showTooltipHint = reward ~= nil
    local enabled = not InCombatLockdown()
    local legend = footer and footer.inputLegend
    if link and MerchantFrame and MerchantFrame:IsVisible() and not (legend and legend:IsVisible()) then
        if not merchantLegend or not merchantLegend:IsVisible() then
            merchantLegend = FindVisibleLegend(MerchantFrame)
        end
        legend = merchantLegend
    end
    if hintLegend and hintLegend ~= legend then
        RefreshHint(hintLegend, false, false, false)
        hintLegend = nil
    end
    if legend and (link or showTooltipHint or hintLegend) then RefreshHint(legend, link, showTooltipHint, enabled) end
    if not owner or not enabled then return end
    local previewBound = GetBindingAction(KEY, true) == CLICK
    local tooltipBound = GetBindingAction("PADRSTICK", true) == TOOLTIP_CLICK
    if previewBound == (not not link) and tooltipBound == (not not showTooltipHint) then return end
    owner:Execute([[self:ClearBindings()]])
    if link then
        owner:Execute([[self:SetBindingClick(true, "PAD4", "FullscreenMenusQuestRewardPreview", "LeftButton")]])
    end
    if reward then
        owner:Execute([[self:SetBindingClick(true, "PADRSTICK", "FullscreenMenusQuestRewardPreview", "RightButton")]])
    end
end

driver:RegisterEvent("QUEST_FINISHED")
driver:RegisterEvent("PLAYER_LOGIN")
driver:RegisterEvent("PLAYER_REGEN_ENABLED")
driver:RegisterEvent("PLAYER_REGEN_DISABLED")
driver:SetScript("OnEvent", Refresh)
-- Observe selection and footer rebuilds without registering native callbacks.
driver:SetScript("OnUpdate", function()
    if IsLoggedIn() then Refresh() end
end)
