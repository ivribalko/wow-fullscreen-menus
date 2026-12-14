-- Shared Square prompt below the active controller panel.
local _, addon = ...

function addon.HasSquareHint(panel)
    local ui = addon.UI
    local state = ui.nativePanelLayout
    return ui.nativeChrome and ui.nativeChrome:IsVisible() and state and state.applied
        and state.panel == panel and state.promptBottom and ui:GetNativePanel() == panel
        and not addon.Integration:IsPresentationSuspended()
end

function addon.CreateSquareHint(panel, text)
    local key = panel == BankFrame and "bankSquareHint" or "tradeSquareHint"
    local hint = InputPromptLegends.CreateInputLegend(addon.UI.nativeChrome, key)
    -- Forever exposes the legend and prompt template without CreateFrameAction.
    local container = hint.promptContainerFrame
    local prompt = CreateFrame("Frame", nil, container, "InputPromptOneIconWithTextTemplate")
    prompt:SetPromptInputIconKey(1, GAMEPAD_FACE_LEFT)
    prompt:SetPromptText(text)
    local padding = addon.Layout.promptPadding
    prompt:SetPoint("TOPLEFT", container, "TOPLEFT", padding, -padding)
    hint:SetSize(prompt:GetWidth() + 2 * padding, addon.Layout.promptIconSize + 2 * padding)
    container:SetSize(hint:GetSize())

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
