-- Controller prompts for interactions and actions on the focused panel.
local _, addon = ...

function addon.HasSquareHint(panel)
    local ui = addon.UI
    local state = ui.nativePanelLayout
    return ui.nativeChrome and ui.nativeChrome:IsVisible() and state and state.applied
        and state.panel == panel and state.promptBottom and ui:GetNativePanel() == panel
        and not addon.Integration:IsPresentationSuspended()
end

-- Keep interaction hints and action shortcuts on the same native footer template.
local function createLegend(key, button)
    local hint = InputPromptLegends.CreateInputLegend(addon.UI.nativeChrome, key)
    local container = hint.promptContainerFrame
    local prompt = CreateFrame("Frame", nil, container, "InputPromptOneIconWithTextTemplate")
    prompt:SetPromptInputIconKey(1, button)
    local padding = addon.Layout.promptPadding
    prompt:SetPoint("TOPLEFT", container, "TOPLEFT", padding, -padding)

    function hint:SetLabel(text)
        prompt:SetPromptText(text)
        self:SetSize(prompt:GetWidth() + 2 * padding, addon.Layout.promptIconSize + 2 * padding)
        container:SetSize(self:GetSize())
    end
    return hint, prompt, container
end

function addon.CreateSquareHint(panel, text)
    local key = panel == BankFrame and "bankSquareHint" or "tradeSquareHint"
    local hint, prompt, container = createLegend(key, GAMEPAD_FACE_LEFT)
    hint:SetLabel(text)
    local padding = addon.Layout.promptPadding
    local cleanup
    if panel == BankFrame then
        cleanup = CreateFrame("Frame", nil, container, "InputPromptOneIconWithTextTemplate")
        cleanup:SetPromptInputIconKey(1, GAMEPAD_STICK_RIGHT_PRESS)
        cleanup:SetPoint("LEFT", prompt, "RIGHT", addon.Layout.promptGap, 0)
    end

    function hint:Refresh(enabled, cleanupText, cleanupEnabled)
        if cleanup and self.cleanupText ~= cleanupText then
            self.cleanupText = cleanupText
            cleanup:SetPromptText(cleanupText)
            local width = prompt:GetWidth() + addon.Layout.promptGap + cleanup:GetWidth() + 2 * padding
            self:SetWidth(width)
            container:SetWidth(width)
        end
        if cleanup and self.cleanupEnabled ~= cleanupEnabled then
            self.cleanupEnabled = cleanupEnabled
            if cleanupEnabled then cleanup:EnablePrompt() else cleanup:DisablePrompt() end
        end
        local state = addon.UI.nativePanelLayout
        if self.layout ~= state then
            self.layout = state
            self:SetScale(panel:GetEffectiveScale() / self:GetParent():GetEffectiveScale())
            self:ClearAllPoints()
            self:SetPoint("TOPLEFT", panel, "BOTTOMLEFT", 0, state.promptBottom)
        end
        enabled = not not enabled
        if self.promptEnabled ~= enabled then
            self.promptEnabled = enabled
            if prompt.EnablePrompt and prompt.DisablePrompt then
                if enabled then prompt:EnablePrompt() else prompt:DisablePrompt() end
            else
                prompt:SetAlpha(enabled and 1 or 0.4)
            end
        end
        self:Show()
    end
    return hint
end

-- Center each trigger under the corresponding model's projection area.
local function createPanePrompt(key, button)
    local frame, prompt, container = createLegend(key, button)
    -- The native window offsets include thick metal trim absent from footer prompts.
    local glowPadding = 5
    frame.layoutType = "ButtonFrameTemplateNoPortrait"
    local glow = CreateFrame("Frame", nil, frame, "FrameGlowTemplate")
    glow:ClearAllPoints()
    glow:SetPoint("TOPLEFT", container, "TOPLEFT", -glowPadding, glowPadding)
    glow:SetPoint("BOTTOMRIGHT", container, "BOTTOMRIGHT", glowPadding, -glowPadding)
    glow:SetFrameLevel(container:GetFrameLevel() - 1)
    glow:Hide()

    function frame:Refresh(label, active, side)
        local layout = addon.Layout
        local width, height = UIParent:GetSize()
        if self.label ~= label then
            self.label = label
            self.screenWidth = nil
            self:SetLabel(label)
        end
        if self.active ~= active then
            self.active = active
            glow:SetShown(active)
            if active then prompt:EnablePrompt() else prompt:DisablePrompt() end
            local color = active and NORMAL_FONT_COLOR or HIGHLIGHT_FONT_COLOR
            prompt.ControlDescText.FontString:SetTextColor(color:GetRGB())
        end
        if self.screenWidth ~= width or self.screenHeight ~= height then
            self.screenWidth, self.screenHeight = width, height
            local x = width * (layout.modelSideInset + layout.modelWidth / 2)
            local band = height * layout.modelBottomInset + layout.edgeMargin
            local scale = math.min(layout.maxScale, (band - 6) / (self:GetHeight() + 2 * glowPadding),
                width * layout.modelWidth / (self:GetWidth() + 2 * glowPadding))
            self:SetScale(scale)
            self:ClearAllPoints()
            self:SetPoint("CENTER", UIParent, side, (side == "BOTTOMLEFT" and x or -x) / scale, band / (2 * scale))
        end
        self:Show()
    end
    return frame
end

function addon.UpdatePaneHints(panel, inventorySelected)
    local ui = addon.UI
    local bags = ContainerFrameCombinedBags
    if not panel or not bags or not bags:IsShown() or not InputUtil or not InputUtil.IsGamepadUIEnabled() then
        if ui.leftPaneHint then ui.leftPaneHint:Hide(); ui.rightPaneHint:Hide() end
        return
    end
    if not ui.leftPaneHint then
        ui.leftPaneHint = createPanePrompt("leftPaneHint", GAMEPAD_TRIGGER_LEFT)
        ui.rightPaneHint = createPanePrompt("rightPaneHint", GAMEPAD_TRIGGER_RIGHT)
    end
    local label = panel == MerchantFrame and "Merchant" or panel == TradeFrame and "Trade"
        or panel == BankFrame and "Bank" or "Mail"
    ui.leftPaneHint:Refresh(label, not inventorySelected, "BOTTOMLEFT")
    ui.rightPaneHint:Refresh("Bags", inventorySelected, "BOTTOMRIGHT")
end
