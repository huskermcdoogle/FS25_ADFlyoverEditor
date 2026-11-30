--[[
Launch - the two ways a player opens the editor without the developer console.

1. A key binding, declared in modDesc.xml as AD_FLYOVER_TOGGLE so it appears in the game's own
   controls menu and can be rebound. It has to work on foot AND in a vehicle.

   That is the hard part. An action event belongs to the input CONTEXT it was registered in, and the
   context changes under us: on foot is one, a vehicle is another, and the editor pushes its own.
   AutoDrive side-steps this by only registering in the active vehicle, which is exactly why its keys
   do nothing on foot. So this re-registers into whatever context is current each time it changes,
   removing its previous event first so a context that survived the round trip does not end up with
   two - which would open the editor and close it again on the same press.

   If the context cannot be read at all, it falls back to watching for the default key in keyEvent,
   which reaches a mod event listener in every context. That path is not rebindable, so it only runs
   when the proper one has failed, and it says so in the log.

2. A button on AutoDrive's HUD, anchored to its edge using the position AutoDrive publishes on its
   own table (AutoDrive.HudX / HudY) and the live instance's size. It follows the HUD when the player
   drags it. It is only there when AutoDrive's HUD is - which means in a vehicle - so it is the
   discoverable way in, not the only one.
]]

ADFlyoverLaunch = {
    ACTION = "AD_FLYOVER_TOGGLE",
    -- Recovery key: reset the editor's colours and scale. Registered the same context-following way
    -- as the toggle so it works everywhere, even with the editor closed - the point of it is to
    -- rescue a panel a custom colour has made unreadable, which you cannot do from that panel.
    RESET_ACTION = "AD_FLYOVER_RESET_THEME",
    -- Opens the settings dialog (same as the gear on the panel header). Opens the editor first if it
    -- is closed, since the dialog lives inside it.
    SETTINGS_ACTION = "AD_FLYOVER_SETTINGS",
    -- A single press can arrive by more than one route while a context is changing. Anything inside
    -- this window after a toggle is the same press, not a second one.
    DEBOUNCE_MS = 300,
    registeredContext = nil,
    eventId = nil,
    resetEventId = nil,
    settingsEventId = nil,
    everRegistered = false,
    loggedNoContext = false,
    lastToggleMs = -math.huge,
    buttonRect = nil,
    buttonDrawnAt = -math.huge,
    iconOverlay = nil,
}

local L = ADFlyoverLaunch

--- Image overlays load asynchronously: rendering one before it is ready draws nothing and makes the
--- engine log "renderOverlay called too soon". It asked, by name, for this check.
local function overlayReady(overlay)
    if getIsOverlayReady == nil then
        return true
    end
    local ok, ready = pcall(getIsOverlayReady, overlay)
    return not ok or ready
end

local function nowMs()
    return (g_time ~= nil and g_time) or 0
end

--- Open or close the editor, once per physical press.
function L.toggle(source)
    local t = nowMs()
    if t - L.lastToggleMs < L.DEBOUNCE_MS then
        return
    end
    L.lastToggleMs = t
    if ADFlyoverEditor == nil or ADFlyoverEditor.toggle == nil then
        Logging.warning("[ADFlyoverEditor] %s pressed, but the editor is not loaded.", tostring(source))
        return
    end
    Logging.info("[ADFlyoverEditor] editor toggled from the %s.", tostring(source))
    ADFlyoverEditor:toggle()
end

-- ---------------------------------------------------------------------------------------------
-- The key binding
-- ---------------------------------------------------------------------------------------------

--- The name of the input context that is current right now, or nil when it cannot be read.
--- Tried two ways because this is base-game internals and neither is documented for mods.
local function currentContextName()
    if g_inputBinding == nil then
        return nil
    end
    if type(g_inputBinding.getContextName) == "function" then
        local ok, name = pcall(function() return g_inputBinding:getContextName() end)
        if ok and name ~= nil then
            return name
        end
    end
    local field = rawget(g_inputBinding, "currentContextName")
    if field ~= nil then
        return field
    end
    return nil
end

local function onAction()
    L.toggle("key binding")
end

local function onResetAction()
    if ADFlyoverTheme == nil then
        return
    end
    ADFlyoverTheme:resetDefault()
    Logging.info("[ADFlyoverEditor] editor colours and scale reset to default via key binding.")
end

local function onSettingsAction()
    if ADFlyoverEditor == nil then
        return
    end
    -- The dialog lives inside the editor, so open the editor first if it is not already up.
    if not ADFlyoverEditor.active and ADFlyoverEditor.toggle ~= nil then
        ADFlyoverEditor:toggle()
    end
    if ADFlyoverEditor.active and ADFlyoverEditor.openSettingsDialog ~= nil then
        ADFlyoverEditor:openSettingsDialog()
    end
end

--- Is our toggle among the current context's action events? True or false; nil when this build's
--- events table cannot be read (then nothing is re-registered on its word).
function L.isOurEventPresent()
    local ok, found = pcall(function()
        local events = rawget(g_inputBinding, "events")
        if type(events) ~= "table" then return nil end
        if events[L.eventId] ~= nil then return true end
        for _, event in pairs(events) do
            if type(event) == "table" then
                local name = event.actionName
                if name == nil and type(event.action) == "table" then name = event.action.name end
                if name == L.ACTION then return true end
            end
        end
        return false
    end)
    if not ok then return nil end
    return found
end

--- Drop our three events (toggle, reset, settings) and register them again in the context the game
--- is registering into right now. Returns ok, err for the toggle. No log lines: callers log.
local function registerOurEvents()
    -- Drop the previous registration before making a new one. If the context we left is later
    -- returned to intact, a second registration there would fire twice per press.
    if L.eventId ~= nil then
        pcall(function() g_inputBinding:removeActionEvent(L.eventId) end)
        L.eventId = nil
    end

    local ok, err = pcall(function()
        local _, id = g_inputBinding:registerActionEvent(InputAction[L.ACTION], L, onAction,
            false, true, false, true)
        L.eventId = id
    end)
    if ok and L.eventId ~= nil then
        L.everRegistered = true
        -- The key does its job whether or not it is advertised; keeping it out of the help box
        -- stops it cluttering every context for a key most people will press once a session.
        pcall(function() g_inputBinding:setActionEventTextVisibility(L.eventId, false) end)
    end

    -- The reset key rides along. Guarded on InputAction[RESET_ACTION] so an install whose modDesc has
    -- not been reloaded yet (the action needs a full restart) simply has no reset key, rather than
    -- erroring and taking the toggle registration down with it.
    if L.resetEventId ~= nil then
        pcall(function() g_inputBinding:removeActionEvent(L.resetEventId) end)
        L.resetEventId = nil
    end
    if InputAction[L.RESET_ACTION] ~= nil then
        pcall(function()
            local _, id = g_inputBinding:registerActionEvent(InputAction[L.RESET_ACTION], L, onResetAction,
                false, true, false, true)
            L.resetEventId = id
            if id ~= nil then g_inputBinding:setActionEventTextVisibility(id, false) end
        end)
    end

    -- Settings-dialog key, same registration and same nil-guard as the reset key.
    if L.settingsEventId ~= nil then
        pcall(function() g_inputBinding:removeActionEvent(L.settingsEventId) end)
        L.settingsEventId = nil
    end
    if InputAction[L.SETTINGS_ACTION] ~= nil then
        pcall(function()
            local _, id = g_inputBinding:registerActionEvent(InputAction[L.SETTINGS_ACTION], L, onSettingsAction,
                false, true, false, true)
            L.settingsEventId = id
            if id ~= nil then g_inputBinding:setActionEventTextVisibility(id, false) end
        end)
    end

    return ok, err
end

local function vehicleContextName()
    return (Vehicle ~= nil and Vehicle.INPUT_CONTEXT_NAME) or "VEHICLE"
end

--- ISSUE 34 (1.0.3.4): the game rebuilds the VEHICLE context's keys every time the vehicle you sit in
--- asks for it (Vehicle:requestActionEventUpdate - a state change on the vehicle or its tools, and
--- far more often with AutoDrive / Courseplay helpers working). Each rebuild wiped our key, and the
--- half-second check below put it back with two log lines: thousands per session for one player.
--- The game keeps its own global keys (menu, map...) alive the same way: Enterable:onRegisterActionEvents
--- registers them again inside every rebuild. So ours is registered right there too, next to them,
--- with no log line. The half-second check stays as a safety net.
function L.onVehicleKeysRebuilt(vehicle)
    if g_inputBinding == nil or InputAction == nil or InputAction[L.ACTION] == nil then
        return
    end
    -- Only while the player is really in the vehicle's controls. Inside the editor (its own context)
    -- or a menu, the one event we own lives there; moving it into VEHICLE would kill Alt+F where the
    -- player is. update() brings it back to VEHICLE when that context returns.
    local vctx = vehicleContextName()
    if currentContextName() ~= vctx then
        return
    end
    -- The same test the game uses before it registers its own global keys here.
    local okEntered, entered = pcall(function()
        return vehicle:getIsEntered() and vehicle:getIsActiveForInput(true, true)
    end)
    if not okEntered or not entered then
        return
    end
    local ok = registerOurEvents()
    if ok and L.eventId ~= nil then
        L.registeredContext = vctx
        L.rebuilds = (L.rebuilds or 0) + 1
        L.reRegistered = 0
    end
end

--- Hook Enterable:onRegisterActionEvents once. Specialization events are looked up by name on the
--- class table at every raise (SpecializationUtil.raiseEvent: spec[eventName](object, ...)), so
--- appending here reaches every vehicle, including ones loaded before us.
function L.installRebuildHook()
    if L.rebuildHookTried then
        return
    end
    L.rebuildHookTried = true
    if Enterable == nil or type(Enterable.onRegisterActionEvents) ~= "function" or Utils == nil
        or Utils.appendedFunction == nil then
        Logging.warning("[ADFlyoverEditor] could not hook the vehicle key rebuild; the launch key "
            .. "falls back to the half-second check in vehicles.")
        return
    end
    Enterable.onRegisterActionEvents = Utils.appendedFunction(Enterable.onRegisterActionEvents,
        function(vehicle)
            pcall(L.onVehicleKeysRebuilt, vehicle)
        end)
    L.rebuildHookInstalled = true
end

--- One line when leaving the vehicle's controls: how many key rebuilds the toggle rode through, and
--- how often the half-second check still had to put it back (0 = the hook does the whole job).
--- The first 3 a session always; after that only when the check had to step in.
local function logVehicleSummary()
    local rebuilds, putBack = L.rebuilds or 0, L.putBack or 0
    L.summaries = (L.summaries or 0) + 1
    if (rebuilds > 0 or putBack > 0) and (L.summaries <= 3 or putBack > 0) then
        Logging.info("[FlyoverEditor]: launch key kept in the vehicle through %d key rebuild(s); "
            .. "put back by the check %d time(s).", rebuilds, putBack)
    end
    L.rebuilds, L.putBack = 0, 0
end

--- Keep the toggle registered in whatever context is current. Called every frame; does real work
--- only when the context has changed since last time.
function L.update()
    if g_inputBinding == nil or InputAction == nil or InputAction[L.ACTION] == nil then
        return
    end
    L.installRebuildHook()

    local context = currentContextName()
    if context == nil then
        if not L.loggedNoContext then
            L.loggedNoContext = true
            Logging.warning("[ADFlyoverEditor] could not read the current input context, so the %s "
                .. "binding cannot follow it between on-foot and vehicle. Falling back to watching "
                .. "for Left Alt + V or Left Alt + F directly - that works everywhere but is not rebindable.", L.ACTION)
        end
        return
    end
    if context == L.registeredContext then
        -- THE KEY CAN VANISH WITHOUT A CONTEXT CHANGE (1.0.3.1 test, 2026-10-16): registered in
        -- 'VEHICLE' on getting in, yet a minute later the vehicle's events held no AD_FLYOVER_TOGGLE and
        -- Alt+F / Alt+V did nothing until the next context change. Something rebuilds the context's
        -- events under us. So twice a second, check ours is still there and register again if not.
        -- Since issue 34 the rebuild hook above puts it back inside each rebuild, so this check
        -- should find it there; it stays as a safety net for whatever else drops it.
        local t = nowMs()
        if t - (L.lastCheckMs or -math.huge) < 500 then
            return
        end
        L.lastCheckMs = t
        local present = nil
        if L.eventId ~= nil then present = L.isOurEventPresent() end
        if present ~= false then
            -- seen there again: a later wipe gets its full set of tries
            if present == true then L.reRegistered = 0 end
            return
        end
        -- at most 5 tries in a row that never show up, so a build that lists events differently
        -- cannot spam the log
        L.reRegistered = (L.reRegistered or 0) + 1
        if L.reRegistered > 5 then
            return
        end
        -- Logged the first 3 times a session only (issue 34: one player had 2,333 of these). The
        -- count goes in the summary line when the player leaves the vehicle.
        L.putBack = (L.putBack or 0) + 1
        L.putBackLogged = (L.putBackLogged or 0) + 1
        if L.putBackLogged <= 3 then
            Logging.info("[ADFlyoverEditor] %s was gone from context '%s' - registering it again%s.",
                L.ACTION, tostring(context),
                L.putBackLogged == 3 and " (not logged again this session)" or "")
        end
        L.silentPutBack = true
        L.registeredContext = nil
        L.keepRetryCount = true
    end

    if L.registeredContext == vehicleContextName() and context ~= L.registeredContext then
        logVehicleSummary()
    end

    local ok, err = registerOurEvents()

    L.registeredContext = context
    if not L.keepRetryCount then L.reRegistered = 0 end
    L.keepRetryCount = nil
    local silent = L.silentPutBack
    L.silentPutBack = nil
    if ok and L.eventId ~= nil then
        -- Once per context name a session: menus and text boxes come and go all the time, and the
        -- line says nothing new the second time.
        L.loggedContexts = L.loggedContexts or {}
        if not silent and not L.loggedContexts[context] then
            L.loggedContexts[context] = true
            Logging.info("[ADFlyoverEditor] %s registered in context '%s'.", L.ACTION, tostring(context))
        end
    else
        Logging.warning("[ADFlyoverEditor] %s could not be registered in context '%s'%s.",
            L.ACTION, tostring(context), err ~= nil and (": " .. tostring(err)) or "")
    end
end

--- The fallback path. keyEvent reaches a mod event listener in every context, which is what makes it
--- usable when the action cannot follow the context - but it can only see the DEFAULT key.
function L.keyEvent(unicode, sym, modifier, isDown)
    if not isDown or L.everRegistered then
        return
    end
    if Input == nil or sym == nil then
        return
    end
    local isLaunchKey = (Input.KEY_v ~= nil and sym == Input.KEY_v)
        or (Input.KEY_f ~= nil and sym == Input.KEY_f)
    if not isLaunchKey then
        return
    end
    local altHeld = Input.MOD_LALT ~= nil and modifier ~= nil and bitAND ~= nil
        and bitAND(modifier, Input.MOD_LALT) ~= 0
    if altHeld then
        L.toggle("fallback key")
    end
end

-- ---------------------------------------------------------------------------------------------
-- The HUD button
-- ---------------------------------------------------------------------------------------------

local function ensureIcon()
    if L.iconOverlay ~= nil then
        return L.iconOverlay ~= false
    end
    local dir = ADFlyoverPrelude ~= nil and ADFlyoverPrelude.MOD_DIRECTORY or nil
    if dir == nil or createImageOverlay == nil then
        L.iconOverlay = false
        return false
    end
    local ok, overlay = pcall(function()
        return createImageOverlay(Utils.getFilename("modIcon.dds", dir))
    end)
    if ok and overlay ~= nil and overlay ~= 0 then
        L.iconOverlay = overlay
        return true
    end
    L.iconOverlay = false
    Logging.warning("[ADFlyoverEditor] could not load modIcon.dds for the HUD button.")
    return false
end

local function mouseOver(rect, x, y)
    return rect ~= nil and x ~= nil and y ~= nil
        and x >= rect.x and x <= rect.x + rect.w and y >= rect.y and y <= rect.y + rect.h
end

--- Draw the button against the edge of AutoDrive's HUD. Called from the drawHud wrapper, after
--- AutoDrive has drawn, with AutoDrive's own HUD instance - so the position is always this frame's.
function L.drawHudButton(hud)
    if hud == nil or not ensureIcon() then
        return
    end
    -- AutoDrive keeps its own HUD "mouse active" while the in-game menu's AI job / map-overview
    -- page is open (AutoDrive.isMouseActiveForHud honours AutoDrive.aiFrameOpen) - which is exactly
    -- when the launch button must NOT be there, since ADFlyoverEditor:enable() now refuses under
    -- that page anyway. Not drawing it, rather than drawing it disabled, reuses the same staleness
    -- check mouseEvent already applies when AutoDrive's HUD disappears for a mundane reason (the
    -- player left the vehicle): buttonRect/buttonDrawnAt simply stop being refreshed.
    if ADFlyoverEditor ~= nil and ADFlyoverEditor.isGuiBlocking ~= nil and ADFlyoverEditor:isGuiBlocking() then
        return
    end
    -- Settings-dialog controlled: a player who does not want the button there at all (or wants it
    -- somewhere other than the default corner) sets this once, under LAUNCH BUTTON, and it sticks.
    if ADFlyoverSettings ~= nil and ADFlyoverSettings.get("launchButtonHidden") then
        return
    end
    -- Nil-guarded throughout: if AutoDrive ever renames these, the button goes missing rather than
    -- taking their HUD down with it.
    local hx, hy = hud.posX or AutoDrive.HudX, hud.posY or AutoDrive.HudY
    local hw, hh = hud.width, hud.height
    if hx == nil or hy == nil or hw == nil or hh == nil then
        return
    end

    local uiScale = (g_gameSettings ~= nil and g_gameSettings:getValue("uiScale")) or 1
    local w, h = getNormalizedScreenValues(44 * uiScale, 44 * uiScale)
    local gapX = getNormalizedScreenValues(6 * uiScale, 0)
    local _, gapY = getNormalizedScreenValues(0, 6 * uiScale)

    local position = (ADFlyoverSettings ~= nil and ADFlyoverSettings.get("launchButtonPosition")) or "auto"
    local x, y
    if position == "left" then
        x, y = hx - w - gapX, hy + hh - h
    elseif position == "right" then
        x, y = hx + hw + gapX, hy + hh - h
    elseif position == "above" then
        x, y = hx + (hw - w) * 0.5, hy + hh + gapY
    elseif position == "below" then
        x, y = hx + (hw - w) * 0.5, hy - h - gapY
    else
        -- "auto" (and anything unrecognised): flush to the HUD's left edge and level with its top,
        -- so it reads as part of the panel by default. The left side because the HUD defaults to
        -- the right-hand edge of the screen - on the right there is nowhere to put it - unless the
        -- HUD has been dragged hard against the left edge, in which case go on its right instead of
        -- off screen.
        x, y = hx - w - gapX, hy + hh - h
        if x < 0 then
            x = hx + hw + gapX
        end
    end
    -- Never off screen, whatever side was picked (issue 28: "right" with the HUD against the right
    -- edge drew it out of sight). A side with no room flips to the other side of the HUD; anything
    -- still hanging over an edge is pulled back in.
    if x + w > 1 then
        x = hx - w - gapX
    elseif x < 0 then
        x = hx + hw + gapX
    end
    if y + h > 1 then
        y = hy - h - gapY
    elseif y < 0 then
        y = hy + hh + gapY
    end
    x = math.max(0, math.min(x, 1 - w))
    y = math.max(0, math.min(y, 1 - h))

    L.buttonRect = { x = x, y = y, w = w, h = h }
    L.buttonDrawnAt = nowMs()

    local hovering = g_inputBinding ~= nil and g_inputBinding:getShowMouseCursor()
        and mouseOver(L.buttonRect, L.mouseX, L.mouseY)
    local alpha = hovering and 1 or 0.85
    if not overlayReady(L.iconOverlay) then
        return
    end
    setOverlayColor(L.iconOverlay, 1, 1, 1, alpha)
    renderOverlay(L.iconOverlay, x, y, w, h)

    if hovering then
        setTextAlignment(RenderText.ALIGN_RIGHT)
        setTextColor(1, 1, 1, 1)
        renderText(x - gapX, y + h * 0.35, 0.012 * uiScale, "Flyover editor")
        setTextAlignment(RenderText.ALIGN_LEFT)
    end
end

--- Clicks on the button. Only while it has been drawn recently: AutoDrive's HUD disappears when the
--- player leaves the vehicle, and a rectangle remembered from before would otherwise still catch
--- clicks on empty screen.
function L.mouseEvent(posX, posY, isDown, isUp, button)
    L.mouseX, L.mouseY = posX, posY
    if not isDown or L.buttonRect == nil then
        return false
    end
    if nowMs() - L.buttonDrawnAt > 500 then
        return false
    end
    local left = Input ~= nil and Input.MOUSE_BUTTON_LEFT or 1
    if button ~= left then
        return false
    end
    if mouseOver(L.buttonRect, posX, posY) then
        L.toggle("HUD button")
        return true
    end
    return false
end
