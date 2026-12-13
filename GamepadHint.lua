-- Shared Square prompt below the active controller panel.
local _, addon = ...

local Layout = addon.Layout

function addon.HasSquareHint(panel)
    local ui = addon.UI
    local state = ui.nativePanelLayout
    return ui.nativeChrome and ui.nativeChrome:IsVisible() and state and state.applied
        and state.panel == panel and state.promptBottom and ui:GetNativePanel() == panel
        and not addon.Integration:IsPresentationSuspended()
end

function addon.CreateSquareHint(panel, text)
    local hint = CreateFrame("Frame", nil, addon.UI.nativeChrome, "BackdropTemplate")
    hint:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8X8" })
    hint:SetBackdropColor(0, 0, 0, 0.85)
    hint.icon = hint:CreateTexture(nil, "ARTWORK")
    hint.icon:SetSize(Layout.promptIconSize, Layout.promptIconSize)
    hint.icon:SetPoint("LEFT", Layout.promptPadding, 0)
    local label = hint:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    label:SetPoint("LEFT", hint.icon, "RIGHT", Layout.promptTextGap, 0)
    label:SetText(text)
    hint:SetSize(label:GetStringWidth() + Layout.promptIconSize + Layout.promptTextGap + 2 * Layout.promptPadding,
        Layout.promptIconSize + 2 * Layout.rowGap)
    function hint:Refresh(enabled)
        local state = addon.UI.nativePanelLayout
        if self.layout ~= state then
            self.layout = state
            self:SetScale(panel:GetEffectiveScale() / self:GetParent():GetEffectiveScale())
            self:ClearAllPoints()
            self:SetPoint("TOP", panel, "BOTTOM", 0, state.promptBottom)
        end
        local atlas = InputIconTextureSetUtility.GetNormalActiveInputIconButtonTexture(GAMEPAD_FACE_LEFT)
        if atlas and self.icon:GetAtlas() ~= atlas then self.icon:SetAtlas(atlas) end
        self:SetAlpha(enabled and 1 or 0.45)
        self:Show()
    end
    return hint
end
