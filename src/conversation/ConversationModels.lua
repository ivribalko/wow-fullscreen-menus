local _, NS = ...
local Layout = NS.Layout

-- ConversationModels places native animated unit copies beside interaction panels.
local Models = { generation = 0 }
NS.ConversationModels = Models
local driver = CreateFrame("Frame")
local panels = { "TradeFrame", "MailFrame", "TaxiFrame", "FlightMapFrame", "GossipFrame", "QuestFrame", "ClassTrainerFrame", "MerchantFrame" }
local opens = {
    MAIL_SHOW = true, TAXIMAP_OPENED = true, GOSSIP_SHOW = true, QUEST_GREETING = true, QUEST_DETAIL = true,
    QUEST_PROGRESS = true, QUEST_COMPLETE = true, TRAINER_SHOW = true, MERCHANT_SHOW = true, TRADE_SHOW = true,
}

-- Native model animation IDs, not chat emotes; only the displayed copies act.
local talk, question, bow, wave, nod = 60, 65, 66, 67, 185
local emotes = {
    greeting = { wave, nod },
    QUEST_DETAIL = { question, nod },
    QUEST_PROGRESS = { talk, nod },
    QUEST_COMPLETE = { bow, nod },
    TRAINER_SHOW = { question, nod },
    MERCHANT_SHOW = { question, nod },
    conversation = { talk, nod },
}
local emoteChance, emoteCooldown = 0.35, 3
local gestureSafetyTimeout = 6
local rotationDeadzone, rotationSpeed = 0.15, math.pi

-- Read the mapped camera stick without taking ownership of native input bindings.
function Models:RotateModels(delta)
    if not self.active or not self.npc or not self.player
        or not C_GamePad or not C_GamePad.GetDeviceMappedState
        or not C_GamePad.StickIndexToConfigName then return end
    local state = C_GamePad.GetDeviceMappedState()
    if not state then return end
    for index, stick in ipairs(state.sticks) do
        if C_GamePad.StickIndexToConfigName(index - 1) == "Camera" then
            local amount = math.abs(stick.x)
            if amount <= rotationDeadzone then return end
            local direction = stick.x < 0 and -1 or 1
            local rotation = direction * (amount - rotationDeadzone)
                / (1 - rotationDeadzone) * rotationSpeed * math.min(delta, 0.1)
            for _, model in ipairs({ self.npc, self.player }) do
                if (model.guid or model.mailbox) and model:IsVisible() then
                    model.facing = (model.facing + rotation) % (2 * math.pi)
                end
            end
            self:PositionModels()
            return
        end
    end
end

local function stand(model)
    model.activeGesture = nil
    model.playback:SetScript("OnAnimFinished", nil)
    model.playback:Hide()
    model:SetAnimation(0)
end

local function tryEmote(model, now, guaranteed)
    local choices = model.pendingEmoteChoices
    if not choices or not model.guid or not model.bounds or not model:IsVisible()
        or (not guaranteed and model.nextEmote and now < model.nextEmote) then return end
    -- Consume each request only after loading and cooldown have completed.
    model.pendingEmoteChoices = nil
    model.nextEmote = now + emoteCooldown
    if not guaranteed and math.random() >= emoteChance then return end
    local animation = choices[math.random(#choices)]
    local ok, success = pcall(model.SetAnimation, model, animation, 0)
    if not ok or success == false then
        animation = talk
        ok, success = pcall(model.SetAnimation, model, animation, 0)
        if not ok or success == false then
            stand(model)
            return
        end
    end

    local gesture = {}
    model.activeGesture = gesture
    -- PlayerModel provides a separate completion event for scene actors
    -- that hold the final pose. Match the unit and animation variation.
    local playback = model.playback
    local function startPlayback()
        if model.activeGesture ~= gesture then return end
        playback:SetScript("OnModelLoaded", nil)
        playback:SetScript("OnAnimFinished", nil)
        playback:SetAnimation(animation, 0)
        playback:SetScript("OnAnimFinished", function()
            if model.activeGesture == gesture then stand(model) end
        end)
    end
    playback:Show()
    if playback.ready then
        startPlayback()
    else
        playback:SetScript("OnModelLoaded", function()
            playback.ready = true
            startPlayback()
        end)
    end
    -- Looping animations may never report completion.
    C_Timer.After(gestureSafetyTimeout, function()
        if model.activeGesture == gesture then stand(model) end
    end)
end

-- Dungeon restrictions can make unit identities opaque to addon code.
local function readableGUID(unit)
    local guid = UnitGUID(unit)
    if issecretvalue and issecretvalue(guid) then return nil, true end
    return guid, false
end

-- Keep greeting memory across closures, independently of speech addons.
function Models:TrackGreeting(event, suppliedText)
    local npc = readableGUID("npc")
    if npc ~= self.lastNPC then self.introduction = nil end
    self.lastNPC = npc
    self.suppressGreeting = false
    if not npc or (event ~= "GOSSIP_SHOW" and event ~= "QUEST_GREETING") then return end
    local getter = event == "GOSSIP_SHOW" and (C_GossipInfo and C_GossipInfo.GetText or GetGossipText)
        or GetGreetingText
    if suppliedText == nil and type(getter) ~= "function" then return end
    local ok, text = true, suppliedText
    if text == nil then ok, text = pcall(getter) end
    if not ok or type(text) ~= "string" then return end
    text = text:gsub("|H.-|h(.-)|h", "%1")
        :gsub("|T.-|t", ""):gsub("|A.-|a", "")
        :gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|cn[%w_]+:", "")
        :gsub("|r", ""):gsub("|n", "\n"):gsub("||", "|")
        :gsub(",", ""):gsub("%.%.+", " "):gsub("…", " ")
        :gsub("%s+", " "):match("^%s*(.-)%s*$")
    if text == "" then return end
    self.suppressGreeting = self.introduction == text
    if not self.introduction then self.introduction = text end
end

-- Repeated introductions cancel both active and queued gestures.
function Models:UpdateEmotes(now)
    if self.suppressGreeting then
        for _, model in ipairs({ self.npc, self.player }) do
            model.pendingEmoteChoices = nil
            if model.activeGesture then stand(model) end
        end
    else
        tryEmote(self.npc, now, true)
        tryEmote(self.player, now)
    end
end

-- A new page interrupts the previous NPC gesture, without a probability gate
-- or cooldown. While loading, retain only the currently displayed prose.
function Models:UpdateNPCText(panel)
    local text = NS.ConversationEmotes:ReadText(panel)
    local guid = self.npc.guid
    if guid == self.textNPC and text == self.interactionText then return end
    self.textNPC, self.interactionText = guid, text
    local name = panel:GetName()
    local greeting = name == "GossipFrame" and "GOSSIP_SHOW"
        or (name == "QuestFrame" and GreetingText and GreetingText:IsVisible() and "QUEST_GREETING")
    self:TrackGreeting(greeting or "DIALOGUE", text)
    self.npc.pendingEmoteChoices = nil
    if self.npc.activeGesture then stand(self.npc) end
    if text ~= "" then self.npc.pendingEmoteChoices = NS.ConversationEmotes:Choose(text) end
end

local function finite(value)
    return type(value) == "number" and value == value and math.abs(value) < math.huge
end

-- Read the native geometry bounds once; animation never refits the camera.
local function readBounds(actor)
    local x0, y0, z0, x1, y1, z1 = actor:GetActiveBoundingBox()
    if type(x0) == "table" and x0.GetXYZ and type(y0) == "table" and y0.GetXYZ then
        local bottom, top = x0, y0
        x0, y0, z0 = bottom:GetXYZ()
        x1, y1, z1 = top:GetXYZ()
    end
    if not (finite(x0) and finite(y0) and finite(z0)
        and finite(x1) and finite(y1) and finite(z1)) then return end
    if x1 <= x0 or y1 <= y0 or z1 <= z0 then return end
    local scale = actor:GetScale()
    return { minX = x0 * scale, maxX = x1 * scale,
        minY = y0 * scale, maxY = y1 * scale,
        bottom = z0 * scale, top = z1 * scale }
end

local function measure(actor)
    if actor.bounds or not actor:IsLoaded() then return end
    -- Creature-display actors can stay non-geo-ready after loading. Their
    -- validated bounds are sufficient; dressed players still wait for equipment.
    if actor.dressed and actor.IsGeoReady and not actor:IsGeoReady() then return end
    actor:SetUseCenterForOrigin(false, false, false)
    actor:SetScale(Layout.modelScale)
    actor:SetPitch(0)
    actor:SetRoll(0)
    if not actor.mailbox then stand(actor) end
    actor:SetPreferModelCollisionBounds(false)
    local bounds = readBounds(actor)
    if not bounds then return end
    -- Body collision bounds keep a sword, cape, or particle from defining feet.
    -- The API falls back to model bounds when collision bounds are unavailable.
    actor:SetPreferModelCollisionBounds(true)
    local body = readBounds(actor) or bounds
    actor:SetPreferModelCollisionBounds(false)
    bounds.centerX = (body.minX + body.maxX) / 2
    bounds.centerY = (body.minY + body.maxY) / 2
    bounds.ground = body.bottom
    actor.bounds = bounds
end

function Models:PositionModels()
    if not self.cameraDistance then return end
    for _, model in ipairs({ self.npc, self.player }) do
        local bounds = model.bounds
        if bounds then
            local cosine, sine = math.cos(model.facing), math.sin(model.facing)
            model:SetYaw(model.facing)
            model:SetPosition(-bounds.centerX * cosine + bounds.centerY * sine,
                model.sideOffset - bounds.centerX * sine - bounds.centerY * cosine, -bounds.ground)
        end
    end
end

--@alpha@
-- Capture stalled pairs too; successful projection samples cannot explain missing models.
function Models:TraceLoading()
    if not NS.Data or not NS.Data.db then return end
    local now = GetTime()
    if self.loadingGeneration ~= self.generation then
        self.loadingGeneration, self.loadingSamples, self.loadingNext = self.generation, 0, now + 1
    end
    if self.loadingSamples >= 4 or now < self.loadingNext then return end
    self.loadingSamples = self.loadingSamples + 1
    self.loadingNext = now + 1
    local entry = { fitted = self.cameraDistance ~= nil,
        frameSize = { self.root:GetWidth(), self.root:GetHeight() } }
    for _, role in ipairs({ "player", "npc" }) do
        local model = self[role]
        entry[role] = { bound = model.unit ~= nil, loaded = model:IsLoaded(),
            geometryReady = model.IsGeoReady and model:IsGeoReady() or false,
            measured = model.bounds ~= nil, loader = model.loaderState }
    end
    local trace = NS.Data.db.modelLoadingDiagnostics
    if type(trace) ~= "table" then
        trace = { entries = {} }
        NS.Data.db.modelLoadingDiagnostics = trace
    end
    trace.entries[#trace.entries + 1] = entry
    if #trace.entries > 16 then table.remove(trace.entries, 1) end
end

-- Numeric world positions and native projected ground points verify alignment.
function Models:TraceProjection()
    if not NS.Data or not NS.Data.db or not self.cameraDistance then return end
    local now = GetTime()
    if self.projectionGeneration ~= self.generation then
        self.projectionGeneration, self.projectionSamples, self.projectionNext = self.generation, 0, 0
    end
    if self.projectionSamples >= 4 or now < self.projectionNext then return end
    self.projectionSamples = self.projectionSamples + 1
    self.projectionNext = now + 1
    local entry = { elapsed = now, sample = self.projectionSamples,
        camera = { self.root:GetCameraPosition() },
        fieldOfView = self.root:GetCameraFieldOfView(),
        frameSize = { self.root:GetWidth(), self.root:GetHeight() } }
    for _, role in ipairs({ "player", "npc" }) do
        local model = self[role]
        entry[role] = { modelFile = model:GetModelFileID(), bounds = model.bounds,
            scale = model:GetScale(), position = { model:GetPosition() }, facing = model:GetYaw(),
            projectedGround = { self.root:Project3DPointTo2D(0, model.sideOffset, 0) } }
    end
    local trace = NS.Data.db.modelProjectionDiagnostics
    if type(trace) ~= "table" or trace.version ~= 3 then
        trace = { version = 3, entries = {} }
        NS.Data.db.modelProjectionDiagnostics = trace
    end
    trace.entries[#trace.entries + 1] = entry
    if #trace.entries > 16 then table.remove(trace.entries, 1) end
end
--@end-alpha@

-- Fit against the client's projection, whose magnification and axis signs
-- differ from a textbook camera on this client. Never infer them from FOV.
function Models:FitActors(mail)
    local player, npc = self.player, self.npc
    measure(player)
    if not mail or npc.mailbox then measure(npc) end
    if not player.bounds or (not mail and not npc.bounds) then return end
    -- Keep the player visible while the mailbox asset loads.
    local actors = { player }
    if npc.bounds then actors[2] = npc end
    local width, height = self.root:GetWidth(), self.root:GetHeight()
    if width * Layout.modelWidth <= 2 * Layout.edgeMargin
        or height * Layout.modelHeight <= 2 * Layout.edgeMargin then return end
    if self.fittedPlayer ~= player.bounds or self.fittedNPC ~= npc.bounds
        or self.fittedWidth ~= width or self.fittedHeight ~= height then
        local corners, maximumDepth, maximumHeight = {}, 0, 0
        for _, model in ipairs(actors) do
            local bounds = model.bounds
            local cosine, sine = math.cos(model.defaultFacing), math.sin(model.defaultFacing)
            local left = model.side < 0 and width * Layout.modelSideInset
                or width * (1 - Layout.modelSideInset - Layout.modelWidth)
            local limits = { left = left + Layout.edgeMargin,
                right = left + width * Layout.modelWidth - Layout.edgeMargin }
            for _, x in ipairs({ bounds.minX - bounds.centerX, bounds.maxX - bounds.centerX }) do
                for _, y in ipairs({ bounds.minY - bounds.centerY, bounds.maxY - bounds.centerY }) do
                    local depth, lateral = x * cosine - y * sine, x * sine + y * cosine
                    maximumDepth = math.max(maximumDepth, depth)
                    for _, z in ipairs({ bounds.bottom - bounds.ground, bounds.top - bounds.ground }) do
                        corners[#corners + 1] = { model = model, x = depth, y = lateral, z = z, limits = limits }
                        maximumHeight = math.max(maximumHeight, math.abs(z))
                    end
                end
            end
        end
        local bottom = height * Layout.modelBottomInset + Layout.edgeMargin
        local top = height * (Layout.modelBottomInset + Layout.modelHeight) - Layout.edgeMargin
        local function evaluate(distance)
            self.root:SetCameraPosition(distance, 0, 0)
            local originX = self.root:Project3DPointTo2D(0, 0, 0)
            local unitX = self.root:Project3DPointTo2D(0, 1, 0)
            if not finite(originX) or not finite(unitX) or math.abs(unitX - originX) < 0.000001 then return end
            local offsets = {}
            for _, model in ipairs(actors) do
                local center = width * (Layout.modelSideInset + Layout.modelWidth / 2)
                if model.side > 0 then center = width - center end
                offsets[model] = (center - originX) / (unitX - originX)
            end
            local minimumHeight, maximumCameraHeight = -math.huge, math.huge
            for _, corner in ipairs(corners) do
                local y = corner.y + offsets[corner.model]
                local screenX, screenY = self.root:Project3DPointTo2D(corner.x, y, corner.z)
                local _, higherY = self.root:Project3DPointTo2D(corner.x, y, corner.z + 1)
                if not finite(screenX) or not finite(screenY) or not finite(higherY) then return end
                if screenX < corner.limits.left or screenX > corner.limits.right then return end
                local slope = higherY - screenY
                if math.abs(slope) < 0.000001 then return end
                local low, high = (screenY - top) / slope, (screenY - bottom) / slope
                if low > high then low, high = high, low end
                minimumHeight = math.max(minimumHeight, low)
                maximumCameraHeight = math.min(maximumCameraHeight, high)
            end
            if minimumHeight > maximumCameraHeight then return end
            return maximumCameraHeight, offsets
        end
        local near = maximumDepth + 0.02
        local far = near + maximumHeight
        local cameraHeight, offsets
        -- Bracket a visible fit, then find the closest fitting shared distance.
        for _ = 1, 16 do
            cameraHeight, offsets = evaluate(far)
            if cameraHeight then break end
            far = far * 2
            if far >= 900 then return end
        end
        if not cameraHeight then return end
        for _ = 1, 16 do
            local candidate = (near + far) / 2
            local candidateHeight, candidateOffsets = evaluate(candidate)
            if candidateHeight then
                far, cameraHeight, offsets = candidate, candidateHeight, candidateOffsets
            else
                near = candidate
            end
        end
        self.cameraDistance = far
        self.root:SetCameraPosition(far, 0, cameraHeight)
        for _, model in ipairs(actors) do model.sideOffset = offsets[model] end
        self.fittedPlayer, self.fittedNPC = player.bounds, npc.bounds
        self.fittedWidth, self.fittedHeight = width, height
    end
    self:PositionModels()
    player:Show()
    if npc.bounds then npc:Show() else npc:Hide() end
    --@alpha@
    if npc.bounds then self:TraceProjection() end
    --@end-alpha@
end

-- Actors share one scene, one native projection, and the scene's z=0 floor.
local function createModel(scene, facing, side)
    local model = scene:CreateActor("FullscreenMenusConversationActorTemplate")
    local playback = CreateFrame("PlayerModel", nil, scene)
    playback:SetSize(1, 1)
    playback:SetPoint("CENTER")
    playback:SetAlpha(0)
    playback:EnableMouse(false)
    playback:Hide()
    model.playback = playback
    model.ReturnToStand = stand
    model.facing, model.defaultFacing, model.side = facing, facing, side
    model:Hide()
    return model
end

-- Reward previews dress the existing conversation actor without opening another panel.
function Models:CanPreviewReward()
    local player = self.player
    return self.active and self.root and self.root:IsVisible()
        and player and player.guid and player.guid == readableGUID("player") and player:IsVisible()
        and player:IsLoaded() and (not player.IsGeoReady or player:IsGeoReady())
end

local previewLinks = {}
local previewsToRestore

function Models:GetPreviewSlot(link)
    for slot, triedLink in pairs(previewLinks) do
        if triedLink == link then return slot end
    end
end

function Models:PreviewReward(link)
    if not self:CanPreviewReward() or not C_Item.IsDressableItemByID(link) then return false end
    local slot = self:GetPreviewSlot(link)
    if slot then
        previewLinks[slot] = nil
        if slot ~= "outfit" then previewsToRestore = previewLinks end
        previewLinks = {}
        -- Rebuild from the equipped player, including originally empty slots.
        self.player.guid = nil
        self:Update()
        return true
    end
    if self.player:TryOn(link) ~= Enum.ItemTryOnReason.Success then return false end
    local inventoryType = C_Item.GetItemInventoryTypeByID(link)
    slot = inventoryType and C_Transmog.GetSlotForInventoryType(inventoryType)
    previewLinks[slot or "outfit"] = link
    return true
end

function Models:Hide()
    previewsToRestore = nil
    wipe(previewLinks)
    self.generation = self.generation + 1
    self.active, self.npcGUID, self.missingSince, self.mailSession = nil, nil, nil, nil
    self.suppressGreeting = nil
    self.textNPC, self.interactionText = nil, nil
    self.pendingEmote, self.emoteContext, self.emoteEvent = nil, nil, nil
    self.cameraDistance, self.fittedPlayer, self.fittedNPC = nil, nil, nil
    driver:SetScript("OnUpdate", nil)
    if self.root then
        self.root:Hide()
        for _, model in ipairs({ self.player, self.npc }) do
            model.playback:SetScript("OnAnimFinished", nil)
            model.playback:SetScript("OnModelLoaded", nil)
            model.playback:Hide()
            model.playback:ClearModel()
            model:Hide()
            model:ClearModel()
            model.bounds, model.sideOffset = nil, nil
            model.guid = nil
            model.unit = nil
            model.mailbox = nil
            --@alpha@
            model.loaderState = nil
            --@end-alpha@
            model.facing = model.defaultFacing
            model.activeGesture, model.nextEmote, model.pendingEmoteChoices = nil, nil, nil
        end
    end
end

local function bind(model, unit, guid)
    if not guid or not UnitExists(unit) then return end
    if model.guid == guid then return end
    if unit == "player" then wipe(previewLinks) end
    model.bounds = nil
    model.unit = unit
    model:Hide()
    model:ClearModel()
    local ok, success
    -- Trade recipients and quest sharers use the same unit token as NPCs.
    model.dressed = unit == "player" or guid:match("^Player%-") ~= nil
    if model.dressed then
        ok, success = pcall(model.SetModelByUnit, model, unit, false, true, false, false)
    else
        ok, success = pcall(model.SetModelByUnitCreatureDisplayID, model, unit)
    end
    --@alpha@
    model.loaderState = not ok and "error" or success == false and "rejected" or "accepted"
    --@end-alpha@
    if ok and success ~= false then
        model.guid = guid
        local playback = model.playback
        playback:SetScript("OnAnimFinished", nil)
        playback:ClearModel()
        playback.ready = false
        playback:SetScript("OnModelLoaded", function() playback.ready = true end)
        playback:Show()
        playback:SetUnit(unit)
        measure(model)
    end
end

-- Mail has no unit token for the clicked object. Choose a postbox by player faction.
local mailboxFiles = { Alliance = 199999, Horde = 200007 }
local function bindMailbox(actor)
    if actor.mailbox ~= nil then return end
    actor.dressed = false
    local mailboxFile = mailboxFiles[UnitFactionGroup("player")] or mailboxFiles.Alliance
    local ok, loaded = pcall(actor.SetModelByFileID, actor, mailboxFile)
    actor.mailbox = ok and loaded ~= false
end

function Models:Update()
    if not self.active then return end
    local panel
    for _, name in ipairs(panels) do
        local candidate = _G[name]
        if candidate and candidate:IsVisible() then panel = candidate; break end
    end
    if not panel then
        self.missingSince = self.missingSince or GetTime()
        if GetTime() - self.missingSince > 0.2 then self:Hide() end
        return
    end
    self.missingSince = nil
    local chrome = NS.UI.nativeChrome
    -- The preserved backdrop keeps models behind menu controls and survives
    -- FullscreenMenus UI isolation when switching merchant/inventory panes.
    local background = NS.UI.nativeBackground
    if not chrome or not background or not chrome:IsShown() then
        if self.root then self.root:Hide() end
        return
    end
    local playerGUID, playerRestricted = readableGUID("player")
    local mail = panel == MailFrame
    local guid, npcRestricted
    if not mail then guid, npcRestricted = readableGUID("npc") end
    local trading = panel == TradeFrame
    if playerRestricted or npcRestricted or (trading and (not guid or not guid:match("^Player%-"))) then
        if self.root then self.root:Hide() end
        return
    end
    local parent = background
    if not self.root then
        self.root = CreateFrame("ModelScene", nil, parent)
        self.root:EnableMouse(false)
        self.root:SetCameraFieldOfView(Layout.modelCameraFieldOfView)
        -- Let the engine construct its camera basis; hand-built axis vectors
        -- can reflect the view and reverse triangle winding.
        self.root:SetCameraOrientationByYawPitchRoll(math.pi, 0, 0)
        self.root:SetCameraNearClip(0.01)
        self.root:SetCameraFarClip(1000)
        self.root:SetLightAmbientColor(0.8, 0.8, 0.8)
        self.root:SetLightDiffuseColor(0.8, 0.8, 0.8)
        self.root:SetLightDirection(-1, 0, -1)
        self.root:SetLightVisible(true)
        self.player = createModel(self.root, -0.35, 1)
        self.npc = createModel(self.root, 0.35, -1)
    elseif self.root:GetParent() ~= parent then
        self.root:SetParent(parent)
    end
    self.root:SetAllPoints(UIParent)
    local strata = background:GetFrameStrata()
    local level = background:GetFrameLevel()
    self.root:SetFrameStrata(strata)
    self.root:SetFrameLevel(level)
    self.root:Show()
    bind(self.player, "player", playerGUID)
    if guid and self.npcGUID and guid ~= self.npcGUID then
        self.npc:Hide()
        self.npc.playback:Hide()
        self.npc:ClearModel()
        self.npc.bounds = nil
        self.npc.guid = nil
        self.npc.activeGesture, self.npc.nextEmote, self.npc.pendingEmoteChoices = nil, nil, nil
        self.npc.facing = self.npc.defaultFacing
        self.player.facing = self.player.defaultFacing
    end
    if mail then
        bindMailbox(self.npc)
    elseif guid then
        self.npcGUID = guid
        bind(self.npc, "npc", guid)
    end
    local now = GetTime()
    self:FitActors(mail)
    if previewsToRestore and self:CanPreviewReward() then
        for slot, link in pairs(previewsToRestore) do
            if self.player:TryOn(link) == Enum.ItemTryOnReason.Success then
                previewLinks[slot] = link
            end
        end
        previewsToRestore = nil
    end
    --@alpha@
    self:TraceLoading()
    --@end-alpha@
    local context = table.concat({ panel:GetName(), NS.UI.nativeChromeMode or "",
        tostring(panel.selectedTab or ""), tostring(NS.NativeBags.inventorySelected or false) }, ":")
    if self.pendingEmote or self.emoteContext ~= context then
        local opening = not self.emoteContext
        self.emoteContext = context
        local event = self.pendingEmote and self.emoteEvent
        self.pendingEmote = nil
        local choices = emotes[event] or (opening and emotes.greeting) or emotes.conversation
        -- Keep the latest player context while its model loads.
        self.player.pendingEmoteChoices = choices
    end
    if not mail then self:UpdateNPCText(panel) end
    self:UpdateEmotes(now)
end

function Models:Open(event)
    if event == "TRADE_SHOW" or event == "MAIL_SHOW" or self.mailSession then self:Hide() end
    self.mailSession = event == "MAIL_SHOW"
    self.active = true
    self.pendingEmote, self.emoteEvent = true, event
    self.generation = self.generation + 1
    self.missingSince = nil
    local generation = self.generation
    -- Allow native frames and FullscreenMenus to finish opening and fitting first.
    C_Timer.After(0, function()
        if generation ~= self.generation then return end
        self:Update()
        if not self.active then return end
        local elapsed = 0
        driver:SetScript("OnUpdate", function(_, delta)
            self:RotateModels(delta)
            elapsed = elapsed + delta
            if elapsed < 0.1 then return end
            elapsed = 0
            self:Update()
        end)
    end)
end

driver:SetScript("OnEvent", function(_, event, unit)
    if opens[event] then
        Models:Open(event)
    elseif event == "PLAYER_LEAVING_WORLD" or event == "PLAYER_DEAD" then
        Models:Hide()
    elseif Models.active then
        if event == "PLAYER_EQUIPMENT_CHANGED" or unit == "player" then
            previewsToRestore = nil
            if Models.player then Models.player.guid = nil end
        elseif unit == "npc" and Models.npc and not Models.npc.mailbox then
            Models.npc.guid = nil
        end
    end
end)
for event in pairs(opens) do pcall(driver.RegisterEvent, driver, event) end
for _, event in ipairs({ "PLAYER_LEAVING_WORLD", "PLAYER_DEAD", "PLAYER_EQUIPMENT_CHANGED",
    "UNIT_MODEL_CHANGED", "UNIT_PORTRAIT_UPDATE" }) do
    pcall(driver.RegisterEvent, driver, event)
end
