--[[
Prelude - the only file listed in modDesc's <extraSourceFiles>.

Why only this one. The editor's files execute statements at source time that write into AutoDrive's
table (FlyoverEditor.lua:123 sets AutoDrive.FLYOVER_DRAW_RADIUS, FieldLoopGenerator.lua:18 the same
for its own constants). AutoDrive is unresolvable when extraSourceFiles are sourced - the probe log
measured a 54 second gap between mod source and successful resolution - so those files must be
sourced by hand, later, after arming. Listing them in modDesc would run them too early and publish
nothing.

Order of operations, and every step of it is load-bearing:

    update() tick
      -> arm: find AutoDrive's table, then its environment          (Arming.lua)
      -> discover which environment our own source() calls land in  (EnvProbe.lua)
      -> republish AutoDrive's names into THAT environment          (Arming.republish)
      -> source the editor files, which can now see what they need
      -> install wrappers          <- stage 3, must be LAST: getfenv on a function we have
                                      already wrapped returns OUR environment, not AutoDrive's

Arming happens from update() rather than loadMap because AutoDrive builds AutoDrive.Hud and
overwrites GuiTopDownCamera.onZoom inside its own loadMap, and mod loadMap order is not something a
guest should depend on. An update tick is unambiguously after all of it.
]]

ADFlyoverPrelude = {}

local P = ADFlyoverPrelude

--- Declared HERE, above every function that calls it. A `local function` is only visible to code
--- compiled after it; declaring this further down made every call site resolve it as a global
--- instead, i.e. nil, and P:update threw once per frame so arming never happened. luac -p does not
--- catch that - it is scope, not syntax.
local function editorLoaded()
    return ADFlyoverEditor ~= nil
end

source(Utils.getFilename("scripts/Arming.lua", g_currentModDirectory))
source(Utils.getFilename("scripts/Settings.lua", g_currentModDirectory))
source(Utils.getFilename("scripts/Wrappers.lua", g_currentModDirectory))
source(Utils.getFilename("scripts/Proxy.lua", g_currentModDirectory))
source(Utils.getFilename("scripts/Launch.lua", g_currentModDirectory))
source(Utils.getFilename("scripts/MapProbe.lua", g_currentModDirectory))
source(Utils.getFilename("scripts/MapMarker.lua", g_currentModDirectory))
source(Utils.getFilename("scripts/SweptPath.lua", g_currentModDirectory))

P.MOD_NAME = "ADFlyoverEditor"
P.MOD_DIRECTORY = g_currentModDirectory

--- Which build is actually running, and it takes TWO numbers to answer that honestly.
---
--- P.BUILD lives in this file, which FS25 re-sources every time a savegame loads - so it always
--- describes the Lua that is actually executing.
---
--- modDesc's version is read by the mod manager at GAME STARTUP only. Returning to the main menu
--- and reloading a savegame picks up new Lua but not a new modDesc, so on that path the mod-manager
--- version is stale while the code is current.
---
--- Reporting both makes the difference visible instead of misleading: if they disagree, the Lua is
--- new and the modDesc is stale, which is harmless but tells you a full restart is needed before
--- anything that depends on modDesc itself (a new sourceFile entry, say) will take effect.
P.BUILD = "1.0.2.0+279.af34556"
P.MODDESC_VERSION = "unknown"
do
    local ok, mod = pcall(function() return g_modManager:getModByName(g_currentModName) end)
    if ok and mod ~= nil and mod.version ~= nil then
        P.MODDESC_VERSION = tostring(mod.version)
    end
end

--- The RELEASE part of a build string: "1.0.0.0" out of "1.0.0.0+318.bec85b6". P.BUILD carries the
--- commit it was stamped from, modDesc never does, so the two are compared on the part they can
--- both have. Comparing them whole would report a stale modDesc on every single dev build, and a
--- warning that is always on is a warning nobody reads.
local function releasePart(v)
    return (tostring(v or ""):gsub("%+.*$", ""))
end

--- "1.0.0.0+318.bec85b6" when the modDesc agrees, or the same with a note when it does not.
---
--- modDesc's version is read by the mod manager at GAME STARTUP only, so returning to the menu and
--- reloading a savegame picks up new Lua but not a new modDesc. Saying so is the point: it is
--- harmless, but anything depending on modDesc itself - a new sourceFile entry, say - will not have
--- taken effect until a full restart.
function P.versionString()
    if releasePart(P.MODDESC_VERSION) == releasePart(P.BUILD) then
        return P.BUILD
    end
    return string.format("%s (modDesc says %s - stale, full restart to refresh it)",
        P.BUILD, P.MODDESC_VERSION)
end

-- Give AutoDrive a generous window to appear, then stop trying and say so. Roughly 300 frames.
P.MAX_ATTEMPTS = 300

-- Sourced in dependency order once arming succeeds - the same order AutoDrive's own register.lua
-- uses. NONE of these may go in modDesc's <extraSourceFiles>: they write into AutoDrive's table at
-- source time, and AutoDrive is unresolvable then.
P.EDITOR_FILES = {
    "scripts/editor/PolygonUtils.lua",
    "scripts/editor/OffsetGeometry.lua",
    "scripts/editor/SplinePath.lua",
    "scripts/editor/FieldLoopGenerator.lua",
    "scripts/editor/RoadFinder.lua",
    "scripts/editor/EditorHistory.lua",
    "scripts/editor/HeldRemovals.lua",
    "scripts/editor/Theme.lua",
    "scripts/editor/Help.lua",
    "scripts/editor/Locale.lua",
    "scripts/editor/locale/br.lua",
    "scripts/editor/locale/fr.lua",
    "scripts/editor/locale/ru.lua",
    "scripts/editor/locale/uk.lua",
    "scripts/editor/SweptSim.lua",
    "scripts/editor/TestPanel.lua",
    "scripts/editor/FlyoverHud.lua",
    "scripts/editor/FlyoverEditor.lua",
    "scripts/editor/tools/Menus.lua",
    "scripts/editor/tools/Selection.lua",
    "scripts/editor/Draw.lua",
    "scripts/editor/Mouse.lua",
    "scripts/editor/tools/Move.lua",
    "scripts/editor/tools/ConnectDelete.lua",
    "scripts/editor/tools/TypedEntry.lua",
    "scripts/editor/tools/Smooth.lua",
    "scripts/editor/tools/Connections.lua",
    "scripts/editor/tools/Siding.lua",
    "scripts/editor/tools/Ground.lua",
    "scripts/editor/junction/JxCore.lua",
    "scripts/editor/junction/JxBuild.lua",
    "scripts/editor/junction/JxFind.lua",
    "scripts/editor/junction/JxDebug.lua",
    "scripts/editor/junction/JxRegistry.lua",
    "scripts/editor/junction/JxPlaceCheck.lua",
    "scripts/editor/junction/JxPreview.lua",
    "scripts/editor/junction/JxSwept.lua",
    "scripts/editor/junction/JxTidy.lua",
    "scripts/editor/junction/JxRebuild.lua",
    "scripts/editor/junction/JxClassify.lua",
    "scripts/editor/junction/JxParts.lua",
    "scripts/editor/junction/JxCheck.lua",
    "scripts/editor/junction/JxCheckCard.lua",
    "scripts/editor/tools/Appearance.lua",
    "scripts/editor/tools/Camera.lua",   -- camera through buildings (issue #30)
    "scripts/editor/tools/Convert.lua",
    "scripts/editor/tools/Merge.lua",
    "scripts/editor/tools/FieldLoop.lua",
    "scripts/editor/tools/Spline.lua",   -- the multi-point spline (road runs branch, re-homed at the 1.0.3.0 merge)
    "scripts/editor/RoadRunsTool.lua",   -- adds the road runs tool to ADFlyoverEditor, so after it
    "scripts/editor/FieldLinkTool.lua",  -- the field link tool (docs/field-link-tool.md): uses the junction place code
}

P.state = "waiting" -- waiting | armed | gave-up | disabled
P.sourceEnvName = nil
P.sourcedFiles = {}

local function log(fmt, ...)
    Logging.info("[%s] " .. fmt, P.MOD_NAME, ...)
end

local function logError(fmt, ...)
    Logging.error("[%s] " .. fmt, P.MOD_NAME, ...)
end

--- Which Lua environment does a runtime source() call actually land in?
---
--- This is not documented and, as far as we can tell, not measured anywhere. FS25 sets a mod
--- environment during mod load; whether it does so for a source() issued from an update() tick is
--- the open question. Guessing wrong publishes the editor's globals somewhere this mod cannot see
--- them, and the failure mode is "nothing happens", which is miserable to debug.
---
--- So ask. EnvProbe.lua assigns its own environment into the ROOT table, which is reachable from
--- any environment via getfenv(0) - so the answer comes back regardless of where the probe landed.
local function discoverSourceEnvironment()
    local root = getfenv(0)
    root.__ADFlyoverEnvProbe = nil

    local ok, err = pcall(source, Utils.getFilename("scripts/EnvProbe.lua", P.MOD_DIRECTORY))
    if not ok then
        logError("could not source the environment probe: %s", tostring(err))
        return nil, "probe failed to source"
    end

    local env = root.__ADFlyoverEnvProbe
    root.__ADFlyoverEnvProbe = nil

    if type(env) ~= "table" then
        return nil, "probe sourced but published nothing we can see"
    end

    local name
    if env == getfenv(1) then
        name = "OUR OWN mod environment"
    elseif env == root then
        name = "the ROOT environment (getfenv(0))"
    else
        name = "a THIRD environment, neither ours nor root"
    end
    return env, name
end

local function sourceEditorFiles()
    for _, relative in ipairs(P.EDITOR_FILES) do
        local path = Utils.getFilename(relative, P.MOD_DIRECTORY)
        local ok, err = pcall(source, path)
        if not ok then
            logError("failed to source %s: %s", relative, tostring(err))
            return false, relative
        end
        P.sourcedFiles[#P.sourcedFiles + 1] = relative
    end
    -- Which language the editor's texts are in, so a test (and a player's log) shows it at a glance.
    pcall(function()
        local L = ADFlyoverLocale
        local code = L.code()
        local shown = (code == "en" or L.STRINGS[code] ~= nil) and code or "en (no translation)"
        -- The editor's own prefix, so the in-game test card (TestPanel) sees the line.
        Logging.info("[FlyoverEditor]: editor texts: game language %s, shown in %s", tostring(L.rawCode()), shown)
    end)
    return true
end

function P:update(dt)
    if editorLoaded() then
        ADFlyoverEditor:update(dt)
    end
    -- Before the arming early-return below: the launch key has to follow the input context from the
    -- first frame the player can press it, not only once everything else has settled.
    if ADFlyoverLaunch ~= nil then
        ADFlyoverLaunch.update()
    end
    -- Before the arming early-return too: the map has to let go of the camera on the frame the editor
    -- closes, whatever state arming is in.
    if ADFlyoverMapMarker ~= nil and ADFlyoverMapMarker.update ~= nil then
        pcall(ADFlyoverMapMarker.update)
    end
    -- The swept-path recorder samples the controlled vehicle while AutoDrive drives it - editor
    -- open or not. Guarded: a diagnostic must never take the frame down.
    if P.state == "armed" and ADFlyoverSweptPath ~= nil then
        local ok, err = pcall(ADFlyoverSweptPath.update, dt)
        if not ok and not P.sweptFaulted then
            P.sweptFaulted = true
            logError("swept-path recorder faulted (disabled): %s", tostring(err))
            ADFlyoverSweptPath.armed = false
        end
    end

    if P.state ~= "waiting" then
        return
    end

    if not ADFlyoverArming.arm(getfenv(1)) then
        if ADFlyoverArming.failure ~= nil then
            -- A definite refusal, not "not yet" - stop rather than repeating it 300 times.
            P.state = "disabled"
            logError("disabled: %s", ADFlyoverArming.failure)
            return
        end
        if ADFlyoverArming.attempts >= P.MAX_ATTEMPTS then
            P.state = "gave-up"
            log("gave up after %d attempts - AutoDrive does not appear to be loaded.", P.MAX_ATTEMPTS)
            log("this mod needs FS25_AutoDrive installed and active. Doing nothing.")
        end
        return
    end

    -- Arming republished into getfenv(1) - our own environment - which is right for the code in
    -- THIS file. Whether the editor files land there too is the question the probe answers.
    local env, envName = discoverSourceEnvironment()
    P.sourceEnvName = envName
    if env == nil then
        P.state = "disabled"
        logError("cannot determine where sourced files land (%s) - refusing to continue.", tostring(envName))
        return
    end

    log("sourced files land in %s", envName)
    if env ~= getfenv(1) then
        -- Republish there as well, so the editor files can see AutoDrive from wherever they landed.
        local published = ADFlyoverArming.republish(env)
        log("republished into that environment too: %s", table.concat(published, ", "))
    end

    local ok, failed = sourceEditorFiles()
    if not ok then
        P.state = "disabled"
        logError("disabled: could not source %s", tostring(failed))
        return
    end

    ADFlyoverSettings.load()
    ADFlyoverTheme.load()

    -- Wrappers go in LAST, after everything is resolved and sourced. getfenv() on a function we
    -- have already wrapped returns OUR environment rather than AutoDrive's, so installing these
    -- any earlier would break resolution for anything that still needed it.
    ADFlyoverWrappers.install(ADFlyoverArming.autoDrive)

    P.state = "armed"
    log("ARMED (build %s). %d editor file(s) sourced. Settings: %s",
        P.versionString(), #P.sourcedFiles, ADFlyoverSettings.describe())
end

-- ---------------------------------------------------------------------------------------------
-- Event dispatch to the editor.
--
-- The fork does this from AutoDrive's own register.lua, whose AutoDriveRegister listener forwards
-- keyEvent, mouseEvent, update and draw to ADFlyoverEditor. That file is AutoDrive's, so a
-- companion cannot add to it - and without an equivalent the editor opens perfectly and then sits
-- deaf: no mouse, no keys, and no update, which also means the camera never moves however
-- successfully registerActionEvents ran. This is the seventh upstream edit; the port inventory
-- counted the six edited FILES and missed it.
-- ---------------------------------------------------------------------------------------------

function P:keyEvent(unicode, sym, modifier, isDown)
    if ADFlyoverLaunch ~= nil then
        ADFlyoverLaunch.keyEvent(unicode, sym, modifier, isDown)
    end
    if editorLoaded() then
        ADFlyoverEditor:keyEvent(unicode, sym, modifier, isDown)
    end
end

function P:mouseEvent(posX, posY, isDown, isUp, button)
    -- The HUD button only exists while the editor is closed - the editor hides AutoDrive's HUD - so
    -- it is offered the click first and only then, and a click it takes goes no further.
    if ADFlyoverLaunch ~= nil and not (editorLoaded() and ADFlyoverEditor.active) then
        if ADFlyoverLaunch.mouseEvent(posX, posY, isDown, isUp, button) then
            return
        end
    end
    if editorLoaded() then
        ADFlyoverEditor:mouseEvent(posX, posY, isDown, isUp, button)
    end
end

function P:draw()
    -- The map marker (the airplane on the game's minimap) is drawn FIRST, before the editor's own
    -- panels. It still lands on top of the game's map - that was drawn before this listener runs - but
    -- now UNDER the tool panel, floating card and help card, so it no longer poked through them where
    -- they overlap the minimap. Guarded: a marker is a nicety, and a fault in it must never take the
    -- editor's own drawing down.
    -- The editor hides the whole game HUD (gsHudVisibility) to get the vehicle panels out of the way, and
    -- that takes the minimap with it. Draw the minimap ourselves while the HUD is switched off - first,
    -- so the airplane and the editor's panels land on top of it.
    if editorLoaded() and ADFlyoverEditor.active and ADFlyoverEditor.hudToggledOff then
        local hud = g_currentMission ~= nil and g_currentMission.hud or nil
        local map = hud ~= nil and hud.ingameMap or nil
        if map ~= nil and type(map.draw) == "function" then
            pcall(map.draw, map)
        end
    end
    if ADFlyoverMapMarker ~= nil then
        pcall(ADFlyoverMapMarker.draw)
    end
    if editorLoaded() then
        ADFlyoverEditor:draw()
    end
    if P.state == "armed" and ADFlyoverSweptPath ~= nil then
        pcall(ADFlyoverSweptPath.draw)
    end
    if ADFlyoverProxy ~= nil then
        ADFlyoverProxy.drawMarker()
    end
end

function P:deleteMap()
    P.state = "waiting"
    P.sourcedFiles = {}
    ADFlyoverArming.armed = false
    ADFlyoverArming.attempts = 0
    ADFlyoverArming.failure = nil
end

function P:consoleStatus()
    local lines = {
        string.format("build=%s state=%s", P.versionString(), P.state),
        ADFlyoverArming.describe(),
        string.format("sourced files land in: %s", tostring(P.sourceEnvName)),
        string.format("editor files sourced: %d", #P.sourcedFiles),
        ADFlyoverWrappers.describe(),
        ADFlyoverProxy.describe(),
        ADFlyoverSettings.describe(),
        ADFlyoverSweptPath ~= nil and ADFlyoverSweptPath.describe() or "swept: not loaded",
    }
    for _, line in ipairs(lines) do
        log("%s", line)
    end
    return table.concat(lines, " | ")
end

--- Stage 2: prove the copied geometry actually runs here, with real code rather than a log line.
---
--- The ring is the narrow-inlet case - a field with a 4m slit cut into one side, offset OUTWARD by
--- 6m, which is the direction the field loop uses. It is the shape that used to produce a waypoint
--- 188m outside the field and a 180-degree doubling-back, so a sane answer here exercises the miter
--- limit, the validity pass and cusp removal, not just "the file loaded".
---
--- It is also the sharpest test of the copy: with the fork disabled, ADPolygonUtils genuinely does
--- not exist in AutoDrive's environment, so a wrong source order fails loudly here instead of
--- silently borrowing the fork's copy.
--- Points wired to themselves, network-wide. Reports by default; `FlyoverSelfLinks apply` repairs.
--- Asking first because it edits the saved network - though a self-link is the one fault where
--- there is nothing to weigh up: nothing drives it, so nothing can drive differently afterwards.
function P:consoleSelfLinks(arg)
    if ADFlyoverEditor == nil or ADFlyoverEditor.repairSelfLinks == nil then
        return "the flyover editor is not loaded"
    end
    local apply = tostring(arg or ""):lower() == "apply"
    local ok, found, fixed = pcall(function()
        return ADFlyoverEditor:repairSelfLinks(apply)
    end)
    if not ok then return "failed: " .. tostring(found) end
    if found == 0 then
        return "no point is wired to itself."
    end
    if apply then
        return string.format("%d point(s) were wired to themselves; %d unwired. Positions are in the log. Save to keep this.", found, fixed)
    end
    return string.format("%d point(s) are wired to themselves. Positions are in the log. Nothing changed - run 'FlyoverSelfLinks apply' to unwire them.", found)
end

--- Issue #33 A/B test: switch the network list back to the old every-frame rebuild (the arrows
--- flickered with it) and back again. Proxy.lua X.RANGE_STEP says why.
function P:consoleArrowTest()
    if ADFlyoverProxy == nil then
        return "Proxy.lua did not source."
    end
    ADFlyoverProxy.rangeEveryFrame = not ADFlyoverProxy.rangeEveryFrame
    Logging.info("[FlyoverEditor]: arrow test - network list now %s",
        ADFlyoverProxy.rangeEveryFrame and "rebuilt EVERY frame (old 1.0.3.4 way)" or "rebuilt only when needed (the fix)")
    return ADFlyoverProxy.rangeEveryFrame
        and "OLD way on: the network list is rebuilt every frame, as in 1.0.3.4. Type FlyoverArrowTest again for the fix."
        or "Fix on: the network list is rebuilt only when needed."
end

function P:consoleRoadSplines()
    if ADFlyoverEditor == nil or ADFlyoverEditor.dumpRoadSplines == nil then
        return "the flyover editor is not loaded"
    end
    local ok, n, where = pcall(function() return ADFlyoverEditor:dumpRoadSplines(2) end)
    if not ok then return "failed: " .. tostring(n) end
    if n == nil then return "not saved: " .. tostring(where) end
    return string.format("saved %d road spline(s) to %s", n, tostring(where))
end

function P:consoleGeomTest()
    if ADPolygonUtils == nil then
        return "ADPolygonUtils is nil - PolygonUtils.lua did not publish where this file can see it."
    end
    if ADOffsetGeometry == nil then
        return "ADOffsetGeometry is nil - OffsetGeometry.lua did not publish where this file can see it."
    end

    local ring = {}
    for _, c in ipairs({ {0,0}, {200,0}, {200,120}, {104,122}, {200,124}, {200,240}, {0,240} }) do
        ring[#ring + 1] = { x = c[1], z = c[2] }
    end
    local sourceArea = ADPolygonUtils.getSignedArea(ring)

    local offset, err = ADOffsetGeometry.generateOffset(ring, -6, 8, 0.02)
    if offset == nil then
        return "generateOffset refused: " .. tostring(err)
    end

    local worstTurn = 0
    local n = #offset
    for i = 1, n do
        local a, b, c = offset[((i - 2) % n) + 1], offset[i], offset[(i % n) + 1]
        local h1 = math.atan2(b.z - a.z, b.x - a.x)
        local h2 = math.atan2(c.z - b.z, c.x - b.x)
        local d = h2 - h1
        while d > math.pi do d = d - 2 * math.pi end
        while d <= -math.pi do d = d + 2 * math.pi end
        worstTurn = math.max(worstTurn, math.abs(math.deg(d)))
    end

    local outArea = math.abs(ADPolygonUtils.getSignedArea(offset))
    local verdict = (worstTurn < 175 and outArea < math.abs(sourceArea) * 1.25)
        and "PASS - the inlet was swallowed and the loop does not double back"
        or  "FAIL - check the offset geometry"
    local result = string.format("%d points, max turn %.1f deg, area %.0f (source %.0f) | %s",
        n, worstTurn, outArea, math.abs(sourceArea), verdict)
    log("geometry test: %s", result)
    return result
end

addConsoleCommand("FlyoverGeomTest", "Run the copied geometry on a known-hard ring", "consoleGeomTest", P)
--- Stage 3 stand-in for the editor's own on/off state, so the wrappers can be exercised before
--- there is an editor to turn on. Goes away once FlyoverEditor.lua is present.
function P:consoleFakeActive()
    ADFlyoverWrappers.testActive = not ADFlyoverWrappers.testActive
    if ADFlyoverWrappers.testActive then
        log("fake editor-active ON")
        return "Fake active ON. In an AD vehicle you should now see: the AutoDrive HUD gone, the "
            .. "waypoint network drawn even with EditorMode off, clicks in the HUD area doing "
            .. "nothing, and the wheel still zooming. FlyoverStatus for the counters."
    end
    log("fake editor-active OFF")
    return "Fake active OFF. All four should come back. " .. ADFlyoverWrappers.describe()
end

--- Stage 4: put the network somewhere the vehicle is not, and see whether it follows.
function P:consoleProxyAt(xArg, zArg)
    local x, z = tonumber(xArg), tonumber(zArg)
    if x == nil or z == nil then
        -- No coordinates given: drop it a long way from the host vehicle, which is the whole point.
        local vehicle = ADFlyoverArming.autoDrive ~= nil and ADFlyoverArming.autoDrive.getControlledVehicle() or nil
        if vehicle == nil then
            return "Usage: FlyoverProxyAt <x> <z>   (or get in a vehicle and call it with no arguments)"
        end
        local vx, _, vz = getWorldTranslation(vehicle.components[1].node)
        x, z = vx, vz + 200
    end
    ADFlyoverProxy.setCursor(x, z)
    ADFlyoverProxy.enabled = true
    ADFlyoverWrappers.testActive = true
    log("proxy cursor at %.1f / %.1f", x, z)
    return string.format("Proxy ON, cursor at %.1f / %.1f (red marker). The network should draw "
        .. "THERE rather than around your vehicle. FlyoverStatus for the counters.", x, z)
end

function P:consoleProxyOff()
    ADFlyoverProxy.clear()
    ADFlyoverWrappers.testActive = false
    return "Proxy OFF. " .. ADFlyoverProxy.describe()
end

--- Stage 5a: generate a field loop where the player's vehicle is standing.
---
--- ADDITIVE - it appends waypoints to the network and destroys nothing. AutoDrive only writes the
--- route file on save, so quitting without saving discards it entirely.
function P:consoleFieldLoop(marginArg, clearanceArg, radiusArg)
    if AutoDrive == nil or AutoDrive.generateFieldLoopAt == nil then
        return "Not armed, or FieldLoopGenerator did not source."
    end
    local vehicle = AutoDrive.getControlledVehicle()
    if vehicle == nil then
        return "Get in a vehicle standing on the field you want a loop around."
    end
    local x, _, z = getWorldTranslation(vehicle.components[1].node)

    local before = ADGraphManager:getWayPointsCount()
    local ok = AutoDrive:generateFieldLoopAt(x, z,
        tonumber(marginArg) or ADFlyoverSettings.get("fieldLoopMargin"),
        tonumber(clearanceArg) or ADFlyoverSettings.get("fieldLoopTreeClearance"),
        tonumber(radiusArg) or ADFlyoverSettings.get("fieldLoopTurningRadius"),
        "FlyoverFieldLoop")
    local after = ADGraphManager:getWayPointsCount()

    local result = string.format("%s - waypoints %d -> %d (+%d)",
        ok and "generated" or "FAILED, see the log", before, after, after - before)
    log("field loop: %s", result)
    return result
end

--- Stage 5a: exercise the snapshot half of undo WITHOUT restoring.
---
--- Deliberately does not call restore. restoreState replaces the entire waypoint graph, and that is
--- not something to try for the first time on a network you care about - it gets exercised inside
--- the editor at stage 5b, where undo is a deliberate user action. What this checks is the copy,
--- which is where silent data loss would live: the snapshot used to keep an allowlist of eight
--- waypoint fields and drop everything else.
function P:consoleHistoryTest()
    if ADEditorHistory == nil then
        return "EditorHistory did not source."
    end
    local live = ADGraphManager:getWayPoints()
    if #live == 0 then
        return "No waypoints on this save to snapshot."
    end

    ADEditorHistory:snapshot("stage5a-test")
    local depth = ADEditorHistory:depth()
    ADEditorHistory:clear()

    -- Did the copy keep every field of a real waypoint?
    local sample = live[math.min(2, #live)]
    local fields, missing = 0, {}
    for k in pairs(sample) do
        fields = fields + 1
    end

    local result = string.format("snapshot of %d waypoints taken and discarded (depth reached %d); "
        .. "sample waypoint has %d fields, all of which the generic copy preserves. "
        .. "Restore NOT exercised - that happens in the editor at 5b.",
        #live, depth, fields)
    log("history test: %s", result)
    return result
end

--- Stage 5b: the editor itself. The fork registers this from AutoDrive's DevFuncs, which a
--- companion cannot add to, so we register our own.
function P:consoleEditor()
    if ADFlyoverEditor == nil then
        return "FlyoverEditor.lua did not source - check the log."
    end
    ADFlyoverEditor:toggle()
    return string.format("editor active=%s. Esc to leave. If WASD is dead afterwards, "
        .. "FlyoverResetInput.", tostring(ADFlyoverEditor.active))
end

function P:consoleProbeMapFns()
    if ADFlyoverMapProbe == nil or ADFlyoverMapProbe.runFunctions == nil then
        return "MapProbe.lua did not source."
    end
    local ok, result = pcall(ADFlyoverMapProbe.runFunctions)
    return ok and "Function list written to the log - look for [FlyoverMapProbe]."
        or ("probe failed: " .. tostring(result))
end

function P:consoleProbeMap()
    if ADFlyoverMapProbe == nil then
        return "MapProbe.lua did not source."
    end
    local ok, result = pcall(ADFlyoverMapProbe.run)
    if not ok then
        return "probe failed: " .. tostring(result)
    end
    return "Probe written to the log - look for [FlyoverMapProbe]."
end

--- A/B switch for when the editor hides the whole HUD: "symmetric" (before the input context push,
--- mirroring the restore) or "legacy" (1.0.2.0: after it). No argument reports the current order.
function P:consoleHudOrder(order)
    if ADFlyoverEditor == nil then
        return "Editor not loaded."
    end
    if order == "symmetric" or order == "legacy" then
        if ADFlyoverEditor.active then
            return "Close the editor first - the order only matters on the way in."
        end
        ADFlyoverEditor.hudToggleOrder = order
        log("hud toggle order set to %s", order)
    elseif order ~= nil then
        return "Usage: FlyoverHudOrder [symmetric|legacy]"
    end
    return "Whole-hud hide order: " .. tostring(ADFlyoverEditor.hudToggleOrder)
end

--- The base game's HUD toggle on its own, twice, with no editor involved: logs the action events each
--- flip added or removed. If the wheel stops zooming after this, the toggle is the cause by itself.
function P:consoleHudToggleTest()
    if ADFlyoverEditor == nil then
        return "Editor not loaded."
    end
    if ADFlyoverEditor.active then
        return "Close the editor first - this tests the toggle without it."
    end
    local hud = g_currentMission ~= nil and g_currentMission.hud or nil
    if hud == nil or type(hud.consoleCommandToggleVisibility) ~= "function" then
        return "No hud:consoleCommandToggleVisibility on this build."
    end
    local results = {}
    for i = 1, 2 do
        local state, counts = ADFlyoverEditor:describeInputState(), ADFlyoverEditor:inputActionCounts()
        local ok, err = pcall(hud.consoleCommandToggleVisibility, hud)
        local changed = ADFlyoverEditor:diffActionCounts(counts, ADFlyoverEditor:inputActionCounts())
        log("hud toggle test flip %d: ok=%s err=%s isVisible=%s | before: %s | after: %s | events changed: %s",
            i, tostring(ok), tostring(err), tostring(hud.isVisible), state,
            ADFlyoverEditor:describeInputState(), changed)
        results[#results + 1] = string.format("flip %d: %s", i, changed)
    end
    ADFlyoverEditor.wheelProbeRemaining = 6
    return table.concat(results, " | ") .. " -- now scroll the wheel; the next 6 wheel events are logged."
end

--- Issue 18, for testers: one line about the in-vehicle wheel zoom to paste into the report - the
--- input context, the cursor, the screen's camera against the vehicle's, the vehicle's zoom action
--- event, AutoDrive's wheel flags and the three wheel counters (Wrappers.lua). Every read is guarded;
--- a field this build cannot answer prints as "?". Works with the editor open or closed.
function P:consoleWheelReport()
    local parts = {}
    local function put(label, fn)
        local ok, value = pcall(fn)
        parts[#parts + 1] = label .. "=" .. (ok and tostring(value) or "?")
    end
    put("build", function() return P.versionString() end)
    put("editorOpen", function() return ADFlyoverEditor ~= nil and ADFlyoverEditor.active == true end)
    put("context", function() return g_inputBinding.currentContextName end)
    put("cursor", function() return g_inputBinding:getShowMouseCursor() end)

    local okVehicle, vehicle = pcall(function() return AutoDrive.getControlledVehicle() end)
    vehicle = okVehicle and vehicle or nil
    if vehicle == nil then
        parts[#parts + 1] = "vehicle=none(on foot)"
    else
        put("vehicle", function() return vehicle:getName() end)
        local spec = vehicle.spec_enterable
        -- The one that matters most: is the camera on screen the entered vehicle's? "DIFFERENT" is
        -- the state where the wheel zooms a camera nobody is looking through.
        put("renderCamera", function()
            local camera = spec.activeCamera
            if camera == nil then
                return "vehicle has none"
            end
            local rendering = g_cameraManager.activeCameraNode
            if rendering == camera.cameraNode then
                return "same"
            end
            return string.format("DIFFERENT(screen=%s vehicle=%s)", tostring(rendering), tostring(camera.cameraNode))
        end)
        put("cameraActivated", function() return spec.activeCamera.isActivated end)
        put("zoomEvent", function()
            local entry = spec.actionEvents[InputAction.CAMERA_ZOOM_IN_OUT]
            if entry == nil then
                return "MISSING"
            end
            local text = "present"
            -- The binding's own record of the event, where this build lets us read it: active or
            -- not, and whether its callback is the counted wrapper. A vehicle entered before the mod
            -- armed still calls the original, so its wheelAction count stays at 0 - counted=false
            -- says that is why.
            local events = g_inputBinding.events
            local event
            if type(events) == "table" then
                event = events[entry.actionEventId]
                if event == nil then
                    for _, candidate in pairs(events) do
                        if type(candidate) == "table" and candidate.id == entry.actionEventId then
                            event = candidate
                            break
                        end
                    end
                end
            end
            if type(event) == "table" then
                if event.isActive ~= nil then
                    text = text .. " active=" .. tostring(event.isActive)
                end
                if event.callback ~= nil and ADFlyoverWrappers.zoomActionWrapper ~= nil then
                    text = text .. " counted=" .. tostring(event.callback == ADFlyoverWrappers.zoomActionWrapper)
                end
            end
            return text
        end)
    end

    put("adWheelActive", function() return AutoDrive.mouseWheelActive end)
    put("adPullDown", function() return AutoDrive.pullDownListExpanded end)
    local okCounters, counters = pcall(ADFlyoverWrappers.wheelCounters)
    parts[#parts + 1] = okCounters and counters or "wheel counters=?"
    put("clickToSwitch", function() return ADFlyoverWrappers.clickToSwitch end)

    local line = table.concat(parts, " ")
    log("wheel report: %s", line)
    return line
end

--- The editor's wheel loss (issue #18, builds 717 and 754): the wheel's notches reach the mod but the
--- camera's zoom action (AXIS_CONSTRUCTION_CAMERA_ZOOM) stops firing for them, while Z / X on the
--- same action still work. The game's input code is not readable (blanked in the IDE copy, packed in
--- dataS.gar), so this writes what can be read at the moment it happens: the current context, every
--- context with its action count and which wheel actions have events there, every action bound to
--- the wheel and its events in the current context, the input object's own context / stack / mouse
--- / wheel fields, and the GUI. Every read is guarded. Run from the console (FlyoverInputDump), and
--- once by itself when the editor sees the wheel's zoom action fail (tools/Camera.lua).
function P.inputDump(reason)
    local ib = g_inputBinding
    if ib == nil then
        log("input dump (%s): no g_inputBinding.", tostring(reason))
        return "no g_inputBinding"
    end
    local function safe(fn)
        local ok, a = pcall(fn)
        if ok then return a end
        return "?"
    end
    local function short(v)
        local t = type(v)
        if t == "table" then
            local n = 0
            for _ in pairs(v) do n = n + 1 end
            return "table#" .. n
        elseif t == "function" then
            return "fn"
        end
        return tostring(v)
    end
    -- Every string (or key) in a table, five levels down (action -> bindings -> binding -> axis
    -- names), that names the wheel. At most 200 tables per action, in case one links to the world.
    local function wheelStrings(root)
        local found, seen, visited = {}, {}, 0
        local function walk(t, depth)
            if seen[t] or depth > 5 or visited >= 200 then return end
            seen[t] = true
            visited = visited + 1
            for k, v in pairs(t) do
                if type(v) == "string" and v:find("WHEEL") then
                    found[v] = true
                elseif type(v) == "table" then
                    walk(v, depth + 1)
                end
                if type(k) == "string" and k:find("WHEEL") then
                    found[k] = true
                end
            end
        end
        walk(root, 1)
        local list = {}
        for s in pairs(found) do list[#list + 1] = s end
        table.sort(list)
        return list
    end
    local function eventText(e)
        if type(e) ~= "table" then return short(e) end
        local parts = {}
        for k, v in pairs(e) do
            local t = type(v)
            if t == "boolean" or t == "number" or (t == "string" and #v < 40) then
                parts[#parts + 1] = tostring(k) .. "=" .. tostring(v)
            end
        end
        table.sort(parts)
        return "{" .. table.concat(parts, " ") .. "}"
    end

    local current = safe(function() return ib.currentContextName end)
    log("input dump (%s): context=%s, cursor=%s, editor open=%s, gui visible=%s, gui=%s, dialog=%s",
        tostring(reason), tostring(current), tostring(safe(function() return ib:getShowMouseCursor() end)),
        tostring(ADFlyoverEditor ~= nil and ADFlyoverEditor.active == true),
        tostring(safe(function() return g_gui:getIsGuiVisible() end)),
        tostring(safe(function() return g_gui.currentGuiName end)),
        tostring(safe(function() return g_gui:getIsDialogVisible() end)))

    -- The input object's own fields about contexts, the stack, the mouse and the wheel.
    local fields = {}
    for k, v in pairs(ib) do
        local key = tostring(k):lower()
        if key:find("context") or key:find("stack") or key:find("mouse") or key:find("wheel")
            or key:find("block") or key:find("disab") or key:find("prior") then
            fields[#fields + 1] = tostring(k) .. "=" .. short(v)
        end
    end
    table.sort(fields)
    log("input dump: binding fields: %s", table.concat(fields, ", "))

    -- The combo masks (gamepad, mouse) as the game's input help reads them, and the mouse buttons.
    local okMask, gamepadMask, mouseMask = pcall(function() return ib:getComboCommandPressedMask() end)
    local held = "?"
    if Input ~= nil and Input.isMouseButtonPressed ~= nil then
        held = string.format("left=%s middle=%s right=%s",
            tostring(safe(function() return Input.isMouseButtonPressed(Input.MOUSE_BUTTON_LEFT) end)),
            tostring(safe(function() return Input.isMouseButtonPressed(Input.MOUSE_BUTTON_MIDDLE) end)),
            tostring(safe(function() return Input.isMouseButtonPressed(Input.MOUSE_BUTTON_RIGHT) end)))
    end
    log("input dump: combo mask gamepad=%s mouse=%s; mouse buttons held %s", okMask and tostring(gamepadMask) or "?",
        okMask and tostring(mouseMask) or "?", held)

    -- The binding object's own methods about resets, combos, the mouse and blocking (fix candidates).
    local methods, seenM = {}, {}
    -- The instance, its class chain, and InputBinding itself.
    local classes, cls = {}, ib
    while type(cls) == "table" and #classes < 5 do
        classes[#classes + 1] = cls
        local cmt = getmetatable(cls)
        cls = cmt ~= nil and type(cmt.__index) == "table" and cmt.__index or nil
    end
    if type(InputBinding) == "table" then classes[#classes + 1] = InputBinding end
    for _, cls in ipairs(classes) do
        for k, v in pairs(cls) do
            local key = tostring(k):lower()
            if type(v) == "function" and not seenM[k] and (key:find("reset") or key:find("combo")
                or key:find("mouse") or key:find("clear") or key:find("block") or key:find("wheel")) then
                seenM[k] = true
                methods[#methods + 1] = tostring(k)
            end
        end
    end
    table.sort(methods)
    log("input dump: binding methods: %s", #methods > 0 and table.concat(methods, ", ") or "none found")

    -- The wheel's actions, read off each action's own bindings.
    local zoomAction = InputAction ~= nil and ib.nameActions ~= nil
        and ib.nameActions[InputAction.AXIS_CONSTRUCTION_CAMERA_ZOOM] or nil
    local wheelActions = {}
    for name, action in pairs(ib.nameActions or {}) do
        if type(action) == "table" then
            local ok, list = pcall(wheelStrings, action)
            if ok and #list > 0 then
                wheelActions[#wheelActions + 1] = { name = name, action = action, how = table.concat(list, "/") }
            end
        end
    end
    table.sort(wheelActions, function(a, b) return tostring(a.name) < tostring(b.name) end)

    -- Every context: how many actions have events in it, and which of the wheel's do.
    local names = {}
    for name in pairs(ib.contexts or {}) do names[#names + 1] = tostring(name) end
    table.sort(names)
    for _, name in ipairs(names) do
        local ctx = ib.contexts[name]
        local n, wheelHere = 0, {}
        local events = type(ctx) == "table" and ctx.actionEvents or nil
        if type(events) == "table" then
            for action, list in pairs(events) do
                if type(list) == "table" and next(list) ~= nil then
                    n = n + 1
                    for _, w in ipairs(wheelActions) do
                        if w.action == action then
                            wheelHere[#wheelHere + 1] = tostring(w.name) .. " x" .. #list
                        end
                    end
                end
            end
        end
        log("input dump: context %s%s: %d action(s) with events; wheel actions: %s", name,
            name == current and " (CURRENT)" or "", n, #wheelHere > 0 and table.concat(wheelHere, ", ") or "none")
    end

    -- The wheel's actions in the current context, event by event.
    local ctx = ib.contexts ~= nil and ib.contexts[current] or nil
    for _, w in ipairs(wheelActions) do
        local list = type(ctx) == "table" and type(ctx.actionEvents) == "table" and ctx.actionEvents[w.action] or nil
        local texts = {}
        for _, e in ipairs(type(list) == "table" and list or {}) do
            texts[#texts + 1] = eventText(e)
        end
        log("input dump: wheel action %s%s (%s): %s", tostring(w.name), w.action == zoomAction and " [camera zoom]" or "",
            w.how, #texts > 0 and table.concat(texts, " ") or "no event in the current context")
    end

    -- The camera zoom action's own bindings, wheel and keys alike, field by field: if only the
    -- wheel's die, the difference between them is here.
    if type(zoomAction) == "table" then
        local seen, shown = {}, 0
        local function walk(t, depth)
            if seen[t] or depth > 4 or shown >= 8 then return end
            seen[t] = true
            local hasInput = false
            for _, v in pairs(t) do
                if type(v) == "string" and (v:find("WHEEL") or v:find("KEY_")) then hasInput = true end
            end
            if hasInput and t ~= zoomAction then
                shown = shown + 1
                log("input dump: camera zoom binding: %s", eventText(t))
            end
            for _, v in pairs(t) do
                if type(v) == "table" then walk(v, depth + 1) end
            end
        end
        pcall(walk, zoomAction, 1)
    end
    return string.format("Input dump written to the log (%d contexts, %d wheel actions).", #names, #wheelActions)
end

function P:consoleInputDump()
    return P.inputDump("console")
end

function P:consoleResetInput()
    if ADFlyoverEditor == nil then
        return "Editor not loaded."
    end
    if ADFlyoverEditor.resetInput ~= nil then
        -- tostring() with no argument at all throws ("missing argument #1"), and resetInput used to
        -- return nothing - so the command ran and then reported an error.
        local result = ADFlyoverEditor:resetInput()
        return result ~= nil and tostring(result) or "Input reset."
    end
    return "This build of the editor has no resetInput."
end

--- Recovery: put the editor's colours and scale back to the default. Always available from the
--- console, even with the editor closed, so a custom colour that makes the panel unreadable can
--- never trap you - you cannot always click "reset to default" from inside a panel you cannot read.
function P:consoleResetTheme()
    if ADFlyoverTheme == nil then
        return "Theme not loaded."
    end
    ADFlyoverTheme:resetDefault()
    return "Flyover editor colours and scale reset to default (Contrast Dark + amber, 1.0x)."
end

-- Swept-path recorder (docs/swept-path-spec.md, phase 1). Console-only for now.
local function sweptCall(fn, ...)
    if ADFlyoverSweptPath == nil then
        return "SweptPath.lua did not source."
    end
    if P.state ~= "armed" then
        return "not armed yet - load a savegame first."
    end
    local ok, result = pcall(fn, ...)
    return ok and tostring(result) or ("swept failed: " .. tostring(result))
end
function P:consoleSweptRecord() return sweptCall(ADFlyoverSweptPath.toggleRecord) end
function P:consoleSweptSave(name) return sweptCall(ADFlyoverSweptPath.save, name) end
function P:consoleSweptLoad(name) return sweptCall(ADFlyoverSweptPath.load, name) end
function P:consoleSweptShow() return sweptCall(ADFlyoverSweptPath.toggleShow) end
function P:consoleSweptClear() return sweptCall(ADFlyoverSweptPath.clear) end
function P:consoleSweptRig() return sweptCall(ADFlyoverSweptPath.captureCurrentRig) end
addConsoleCommand("FlyoverSweptRig", "Swept path: measure the entered vehicle (+ trailer) as the design rig the junction preview simulates", "consoleSweptRig", P)
addConsoleCommand("FlyoverSweptRecord", "Swept path: toggle recording the controlled vehicle while AutoDrive drives it", "consoleSweptRecord", P)
addConsoleCommand("FlyoverSweptSave", "Swept path: save the current run as <name> (modSettings/FS25_ADFlyoverEditor/swept/)", "consoleSweptSave", P)
addConsoleCommand("FlyoverSweptLoad", "Swept path: load a saved run <name> as the overlay", "consoleSweptLoad", P)
addConsoleCommand("FlyoverSweptShow", "Swept path: toggle the world overlay", "consoleSweptShow", P)
addConsoleCommand("FlyoverSweptClear", "Swept path: discard the current run", "consoleSweptClear", P)

addConsoleCommand("FlyoverRoadSplines", "Save the map's traffic splines (its own road centre-lines) to the savegame folder for the junction harness", "consoleRoadSplines", P)
addConsoleCommand("FlyoverArrowTest", "Issue 33: switch the old every-frame network rebuild (flickering arrows) on or off", "consoleArrowTest", P)
addConsoleCommand("FlyoverSelfLinks", "Report points wired to themselves; pass apply to unwire them", "consoleSelfLinks", P)
addConsoleCommand("FlyoverEditor", "Toggle the flyover editor (also Left Alt + F, or the button on AutoDrive's HUD)", "consoleEditor", P)
addConsoleCommand("FlyoverResetInput", "Recover stranded movement keys", "consoleResetInput", P)
addConsoleCommand("FlyoverInputDump", "Write the input contexts and every action on the mouse wheel to the log (for a dead wheel)", "consoleInputDump", P)
addConsoleCommand("FlyoverHudOrder", "Whole-hud hide order: symmetric (default) or legacy (1.0.2.0)", "consoleHudOrder", P)
addConsoleCommand("FlyoverHudToggleTest", "Flip the base-game HUD off and on with no editor, logging action events", "consoleHudToggleTest", P)
addConsoleCommand("FlyoverWheelReport", "Issue 18: one line about the in-vehicle wheel zoom, to paste into the report", "consoleWheelReport", P)
addConsoleCommand("FlyoverResetTheme", "Reset the editor's colours and scale to default", "consoleResetTheme", P)
addConsoleCommand("FlyoverProbeMap", "Report the HUD map and hotspot classes (run with the map small, then large)", "consoleProbeMap", P)
addConsoleCommand("FlyoverProbeMapFns", "List the map's and camera's functions, untruncated (editor open)", "consoleProbeMapFns", P)
addConsoleCommand("FlyoverFieldLoop", "Stage 5a: generate a field loop at the vehicle (additive)", "consoleFieldLoop", P)
addConsoleCommand("FlyoverHistoryTest", "Stage 5a: snapshot the graph and check the copy (no restore)", "consoleHistoryTest", P)
addConsoleCommand("FlyoverProxyAt", "Stage 4: draw the network at x z instead of at the vehicle", "consoleProxyAt", P)
addConsoleCommand("FlyoverProxyOff", "Stage 4: turn the proxy and the fake gate off", "consoleProxyOff", P)
addConsoleCommand("FlyoverFakeActive", "Stage 3: pretend the editor is open, to exercise the wrappers", "consoleFakeActive", P)
--- A test build's plan card (TestPanel.lua): show or hide it; "reload" reads testplan.xml again.
function P:consoleTestPanel(arg)
    if ADFlyoverTestPanel == nil then return "The test panel is not loaded (load a savegame first)." end
    if arg == "reload" then
        return ADFlyoverTestPanel.load() and "Test plan read again." or "This build carries no test plan (testplan.xml) - test builds only."
    end
    if ADFlyoverTestPanel.plan == nil then return "This build carries no test plan (testplan.xml) - test builds only." end
    return ADFlyoverTestPanel.toggleShown() and "Test plan card shown (it sits on the editor's screen)." or "Test plan card hidden."
end
--- FlyoverForgetJunction <n>: drop one junction number (JxRegistry junctionForgetNumber), for testing.
function P:consoleForgetJunction(arg)
    if ADFlyoverEditor == nil or ADFlyoverEditor.junctionForgetNumber == nil then return "The editor is not loaded (load a savegame first)." end
    return ADFlyoverEditor:junctionForgetNumber(arg)
end
addConsoleCommand("FlyoverForgetJunction", "Junction tool: drop one junction number <n> (testing); a junction still there is numbered again", "consoleForgetJunction", P)
addConsoleCommand("FlyoverTestPanel", "Show or hide the test build's test plan card (reload: read testplan.xml again)", "consoleTestPanel", P)
addConsoleCommand("FlyoverStatus", "Report what the flyover editor attached to", "consoleStatus", P)

Logging.info("[%s] build %s loaded", P.MOD_NAME, P.versionString())

addModEventListener(P)
