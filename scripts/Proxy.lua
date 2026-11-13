--[[
Proxy - drawing AutoDrive's waypoint network around the cursor instead of around the vehicle,
without copying AutoDrive's ~300 lines of drawing code.

The problem. AutoDrive:onDrawEditorMode takes its centre from locals:

    local startNode = self.components[1].node
    local x, y, z = getWorldTranslation(startNode)

Locals cannot be reached from outside, and the function is registered with registerFunction, which
copies the POINTER - so replacing it afterwards would not intercept the registered call either.

The way round. Don't fight the locals; change what `self` is. Across that whole function `self` is
touched only as `self.ad` (state, read and written), four specialization functions, and
`self.components` exactly ONCE, on the line above. So hand it a stand-in whose components[1].node
sits at the cursor and let __index send everything else to the real vehicle - state is then read and
written exactly where AutoDrive expects it. AutoDrive already calls the function this way itself, in
constructionScreenDraw, with an explicit self.

Measured in game by the earlier spike: 4,813 calls with this stand-in, zero errors, network rendered
at the cursor in AutoDrive's own colours.

Why it rides AutoDrive.draw rather than doing its own flush: ADDrawingManager is another global in
AutoDrive's environment, and queueing immediately before AutoDrive's own flush means we never need
to reach it. AutoDrive.draw is a mod event listener, so the engine looks it up by name each frame
and the wrapper intercepts.
]]

ADFlyoverProxy = {}

local X = ADFlyoverProxy

X.MOD_NAME = "ADFlyoverEditor"

X.enabled = false
X.cursorX = nil
X.cursorZ = nil
X.cursorNode = nil
X.draws = 0
X.drewThisFrame = false
X.lastError = nil
X.showMarker = true
-- Latched true by a draw failure (see run()). "disabled" in the log message next to lastError used
-- to be aspirational: X.clear() only touched X.enabled, and run()'s own "wanted" check is
-- `X.enabled or ADFlyoverEditor.active` - true regardless of X.enabled for as long as the editor
-- stays open - so a genuine per-frame error retried and re-failed on every single frame, 910 times
-- in one measured session for one underlying fault. This is the actual latch: checked before any
-- work is attempted, and the one thing run() clears back to false on a fresh enable().
X.failed = false

-- The in-range list (issue #33, flickering arrows). AutoDrive's DrawingManager keeps a pool of arrow,
-- line and sphere objects and gives task N to object N every frame (drawObjects_alternative2). The
-- tasks come out in the order of the borrowed vehicle's wayPointsInRange. Rebuilding that list round
-- the moving cursor EVERY frame (what run() did up to 1.0.3.4) adds and drops points at the edge of
-- the draw circle on almost every frame, which shifts every later task one slot, so most arrow objects
-- jump to a different arrow, often far away, each frame. Offline on the exported Welker network
-- (2 m of cursor per frame) that was 143 of 190 arrow objects per frame. The picture is right within the
-- frame, but temporal anti-aliasing / DLSS / FSR / motion blur read every jump as fast motion and
-- smear it: the flicker. AutoDrive's own in-vehicle draw keeps the list until the vehicle has moved
-- drawDistance / 2, so there the objects stay put.
-- So the list is now rebuilt only when it has to be: the cursor moved RANGE_STEP of the draw distance
-- from where it was built, the network changed (markChanges, or a different point count), or
-- something else cleared or rebuilt it (AutoDrive's own editing calls rebuild it round the VEHICLE).
-- 2026-11-13: zoomed out, a small mouse move slides the cursor tens of metres, and the whole round
-- patch of drawn network is on screen, so lines at its edge still popped on and off while the cursor
-- moved (the user: "only when the cursor is moving"). So the list is now built round the CAMERA's
-- look-at point (camera.cameraX / cameraZ, the point AutoDrive itself draws round in the game's
-- construction screen), not round the cursor: moving the mouse alone changes nothing drawn. To keep
-- the network under a far cursor drawn, the radius grows with the camera's distance (RANGE_VIEW),
-- never below AutoDrive's own draw distance and never above RANGE_MAX.
X.RANGE_STEP = 0.25            -- share of the draw radius the centre may move before a rebuild
X.RANGE_VIEW = 1.2             -- draw radius = camera distance x this ...
X.RANGE_ROUND = 50             -- ... rounded up to this many metres, so zooming rebuilds in steps
X.RANGE_MAX = 300              -- metres; the most the radius grows to when zoomed right out. Welker:
                               -- up to ~1,900 points at 300 m, ~1,050 at AutoDrive's own 150 m, ~5,200 at 600 m
X.rangeRadius = nil            -- the radius the list was last built with
X.rangeEveryFrame = false      -- FlyoverArrowTest: true = the old every-frame rebuild, for an A/B test
X.rangeX, X.rangeZ = nil, nil  -- where the list was last built
X.rangeList = nil              -- the vehicle.ad.distances.wayPoints table we built (identity check)
X.rangeHost = nil
X.rangeSerial = -1
X.rangeCount = -1
X.graphSerial = 0              -- bumped by every ADGraphManager:markChanges (hook below)
X.graphHooked = false
X.rangeStats = { since = nil, moved = 0, graph = 0, other = 0, cursorFrames = 0, lastX = nil, lastZ = nil, reports = 0 }

local function log(fmt, ...)
    Logging.info("[%s] " .. fmt, X.MOD_NAME, ...)
end

local function terrainHeight(x, z)
    local AD = ADFlyoverArming.autoDrive
    if AD ~= nil and type(AD.getTerrainHeightAtWorldPos) == "function" then
        local ok, y = pcall(AD.getTerrainHeightAtWorldPos, AD, x, z)
        if ok and type(y) == "number" then
            return y
        end
    end
    if g_currentMission ~= nil and g_currentMission.terrainRootNode ~= nil then
        return getTerrainHeightAtWorldPos(g_currentMission.terrainRootNode, x, 0, z)
    end
    return 0
end

local function ensureCursorNode()
    if X.cursorNode == nil or not entityExists(X.cursorNode) then
        X.cursorNode = createTransformGroup("adFlyoverCursor")
        link(getRootNode(), X.cursorNode)
    end
    return X.cursorNode
end

function X.setCursor(x, z)
    X.cursorX, X.cursorZ = x, z
    setWorldTranslation(ensureCursorNode(), x, terrainHeight(x, z), z)
end

function X.clear()
    X.enabled = false
    X.drewThisFrame = false
    ADFlyoverWrappers.proxyOwnsNetwork = false
end

--- Give the proxy a fresh chance next time it is asked to draw. Called from
--- ADFlyoverEditor:enable(), so a failure in one session (an AutoDrive version gap, say) does not
--- follow the player into every session for the rest of the game - but also does not retry within
--- the same session, which is what turned one fault into hundreds of identical log lines.
function X.resetFailure()
    X.failed = false
    X.lastError = nil
end

--- Any vehicle carrying AutoDrive state will do: the stand-in borrows its .ad tables and its
--- specialization functions, never its position.
local function findHostVehicle()
    local AD = ADFlyoverArming.autoDrive
    if AD == nil then
        return nil
    end
    local controlled = AD.getControlledVehicle()
    if controlled ~= nil and controlled.ad ~= nil and controlled.ad.stateModule ~= nil then
        return controlled
    end
    for _, vehicle in pairs(AD.getAllVehicles()) do
        if vehicle ~= nil and vehicle.ad ~= nil and vehicle.ad.stateModule ~= nil then
            return vehicle
        end
    end
    return nil
end

--- components[1].node is the ONLY field overridden. Everything else - self.ad and the four
--- specialization functions - falls through to the real vehicle.
local function buildStandIn(vehicle)
    return setmetatable({ components = { { node = X.cursorNode } } }, { __index = vehicle })
end

--- Called from inside the wrapper on AutoDrive's own draw(), so whatever this queues is flushed by
--- AutoDrive on the very next line.
--- The editor owns the cursor once it is open; the manual cursor is only for testing before it
--- exists. This is the job the fork did by editing onDrawEditorMode to read ADFlyoverEditor.cursorX
--- directly - a companion cannot edit that function, so it feeds the position in through the
--- stand-in instead.
local function activeCursor()
    if ADFlyoverEditor ~= nil and ADFlyoverEditor.active and ADFlyoverEditor.cursorX ~= nil then
        return ADFlyoverEditor.cursorX, ADFlyoverEditor.cursorZ
    end
    return X.cursorX, X.cursorZ
end

--- Will the proxy draw AutoDrive's network this frame?
---
--- A PREDICATE, deliberately, not a "did it happen" flag. Our mod's listener is registered before
--- AutoDrive's - measured from the load order - so our draw() runs BEFORE AutoDrive.draw, which is
--- where the proxy runs. Anything asking "has the proxy drawn yet" is therefore always told no, and
--- the editor's fallback renderer drew its own network every frame on top of AutoDrive's. Two
--- networks, ours above theirs. A predicate has no ordering to get wrong.
function X.willDraw()
    if ADFlyoverEditor ~= nil and ADFlyoverEditor.active and ADFlyoverEditor.cursorX ~= nil then
        return findHostVehicle() ~= nil
    end
    if X.enabled and X.cursorX ~= nil then
        return findHostVehicle() ~= nil
    end
    return false
end

--- Count network edits. AutoDrive calls markChanges from every graph edit (GraphManager.lua) and the
--- editor's tools call it after theirs; nothing on foot ever resets the flag, so a serial is the only
--- way to see a SECOND change. Hooked once, lazily, so load order does not matter.
local function hookGraphChanges()
    if X.graphHooked or ADGraphManager == nil or type(ADGraphManager.markChanges) ~= "function" then
        return
    end
    local original = ADGraphManager.markChanges
    ADGraphManager.markChanges = function(manager, ...)
        X.graphSerial = X.graphSerial + 1
        return original(manager, ...)
    end
    X.graphHooked = true
end

--- Once every 5 s while the editor is open and the list was rebuilt at all: how often, and why.
--- "cursor moved on N frames" is how many rebuilds the old every-frame code would have done.
local function noteRebuild(reason, cx, cz)
    local s = X.rangeStats
    local now = g_time or 0
    if s.since == nil then
        s.since = now
    end
    if reason ~= nil then
        s[reason] = s[reason] + 1
    end
    if s.lastX ~= nil and (s.lastX ~= cx or s.lastZ ~= cz) then
        s.cursorFrames = s.cursorFrames + 1
    end
    s.lastX, s.lastZ = cx, cz
    if now - s.since >= 5000 then
        local total = s.moved + s.graph + s.other
        -- The first 3 windows after the editor opens (run() resets the count when it closes), and
        -- every window while the old way is on, so a release log does not fill up with these.
        if (total > 0 or s.cursorFrames > 0) and (s.reports < 3 or X.rangeEveryFrame) then
            s.reports = s.reports + 1
            Logging.info("[FlyoverEditor]: network list rebuilt %d times in %.0f s (cursor moved on %d frames; moved %d, edits %d, other %d; radius %s m; %s)",
                total, (now - s.since) / 1000, s.cursorFrames, s.moved, s.graph, s.other,
                tostring(X.rangeRadius), X.rangeEveryFrame and "OLD every-frame rebuild" or "new rebuild, round the camera")
        end
        s.since, s.moved, s.graph, s.other, s.cursorFrames = now, 0, 0, 0, 0
    end
end

--- Where to build the list and how wide: the editor camera's look-at point and a radius that grows
--- with the camera's distance (see X.RANGE_VIEW). Falls back to the cursor and AutoDrive's own draw
--- distance when there is no editor camera, and in the FlyoverArrowTest old way.
local function viewCentre(baseRadius)
    local editor = ADFlyoverEditor
    local cam = editor ~= nil and editor.active and editor.camera or nil
    if X.rangeEveryFrame or cam == nil or cam.cameraX == nil or cam.cameraZ == nil then
        return X.cursorX, X.cursorZ, baseRadius
    end
    local radius = baseRadius
    if cam.camera ~= nil and cam.cameraBaseNode ~= nil then
        local ok, ax, ay, az = pcall(getWorldTranslation, cam.camera)
        local ok2, bx, by, bz = pcall(getWorldTranslation, cam.cameraBaseNode)
        if ok and ok2 and type(ax) == "number" and type(bx) == "number" then
            local dist = math.sqrt((ax - bx) ^ 2 + (ay - by) ^ 2 + (az - bz) ^ 2)
            radius = math.ceil(dist * X.RANGE_VIEW / X.RANGE_ROUND) * X.RANGE_ROUND
            radius = math.max(baseRadius, math.min(X.RANGE_MAX, radius))
        end
    end
    return cam.cameraX, cam.cameraZ, radius
end

--- Rebuild the borrowed vehicle's in-range list only when it is needed. See X.RANGE_STEP for why
--- not every frame. AutoDrive.drawDistance is already set to `radius` by the caller.
local function refreshRange(vehicle, cx, cz, radius)
    local ad = vehicle.ad
    local reason = nil
    local count = ADGraphManager ~= nil and ADGraphManager.getWayPointsCount ~= nil
        and ADGraphManager:getWayPointsCount() or -1
    if X.rangeEveryFrame then
        reason = "moved"
    elseif ad == nil or ad.distances == nil or ad.wayPointsInRange == nil or ad.distances.wayPoints == nil
        or ad.distances.wayPoints ~= X.rangeList or X.rangeHost ~= vehicle or X.rangeX == nil then
        reason = "other"
    elseif X.rangeSerial ~= X.graphSerial or X.rangeCount ~= count then
        reason = "graph"
    elseif X.rangeRadius ~= radius then
        reason = "moved"
    else
        local step = radius * X.RANGE_STEP
        local dx, dz = cx - X.rangeX, cz - X.rangeZ
        if dx * dx + dz * dz > step * step then
            reason = "moved"
        end
    end
    if reason ~= nil then
        if type(vehicle.updateWayPointsDistance) == "function" then
            vehicle:updateWayPointsDistance(cx, cz)
        elseif ad ~= nil then
            -- No such function on this build: at least drop the cache so it is rebuilt, even if it
            -- is rebuilt around the vehicle.
            ad.wayPointsInRange = nil
        end
        X.rangeX, X.rangeZ, X.rangeHost, X.rangeRadius = cx, cz, vehicle, radius
        X.rangeSerial, X.rangeCount = X.graphSerial, count
        X.rangeList = ad ~= nil and ad.distances ~= nil and ad.distances.wayPoints or nil
    end
    noteRebuild(reason, X.cursorX, X.cursorZ)
end

--- After AutoDrive's draw: if it rebuilt the list itself (onDrawEditorMode does after a network edit
--- while you sit in the vehicle), it did so round the cursor. Note that truthfully, so the next frame
--- moves it back round the camera only if the cursor is far enough off.
local function adoptRange(vehicle, cx, cz)
    local ad = vehicle.ad
    local list = ad ~= nil and ad.distances ~= nil and ad.distances.wayPoints or nil
    if list ~= nil and list ~= X.rangeList then
        X.rangeList, X.rangeX, X.rangeZ = list, cx, cz
    end
end

--- AutoDrive re-centres the list on its own once the stand-in (the cursor) is drawDistance / 2 from
--- ad.lastDrawPosition. The list is ours to place now, so keep that point on the cursor.
local function holdAutoDriveCentre(vehicle, cx, cz)
    local ad = vehicle.ad
    if ad == nil then
        return
    end
    if type(ad.lastDrawPosition) == "table" then
        ad.lastDrawPosition.x, ad.lastDrawPosition.z = cx, cz
    else
        ad.lastDrawPosition = { x = cx, z = cz }
    end
end

function X.run()
    if X.failed then
        -- Already logged once, in detail, when it happened. Retrying every frame only turns that
        -- one fault into a log full of identical lines - see X.failed's own comment.
        ADFlyoverWrappers.proxyOwnsNetwork = false
        return
    end
    local cx, cz = activeCursor()
    local wanted = X.enabled or (ADFlyoverEditor ~= nil and ADFlyoverEditor.active)
    if not wanted or cz == nil then
        -- Hand the network back on the way out. Leaving proxyOwnsNetwork true after the editor
        -- closes is stale state that reads as a fault in the next diagnosis.
        ADFlyoverWrappers.proxyOwnsNetwork = false
        X.rangeStats.reports, X.rangeStats.since = 0, nil
        X.pointsLogged = false
        -- Once, on the way out: drop the list built round the camera (it may reach X.RANGE_MAX), so
        -- AutoDrive's own draw rebuilds it round the vehicle at its own distance.
        if X.rangeHost ~= nil then
            local ad = X.rangeHost.ad
            if ad ~= nil and ad.distances ~= nil then
                ad.distances.wayPoints = nil
                ad.wayPointsInRange = nil
            end
            X.rangeHost, X.rangeList = nil, nil
        end
        return
    end
    X.cursorX, X.cursorZ = cx, cz

    local vehicle = findHostVehicle()
    if vehicle == nil then
        -- Nothing to borrow state from. Hand the network back rather than leaving the world empty.
        ADFlyoverWrappers.proxyOwnsNetwork = false
        return
    end

    -- Only now may wrapper 2 suppress the vehicle-centred draw: something else is drawing it.
    ADFlyoverWrappers.proxyOwnsNetwork = true

    -- AutoDrive reads AutoDrive.drawDistance for both the list and the draw. Widened for our calls
    -- only (see X.RANGE_VIEW) and put back after the pcall, error or not.
    local baseDistance = AutoDrive ~= nil and AutoDrive.drawDistance or nil
    local ok, err = pcall(function()
        X.setCursor(X.cursorX, X.cursorZ)
        local standIn = buildStandIn(vehicle)
        local AD = ADFlyoverArming.autoDrive

        -- Re-point the borrowed vehicle's in-range list at the CURSOR.
        --
        -- AutoDrive:getWayPointsInRange caches its result on vehicle.ad.wayPointsInRange and only
        -- rebuilds when that field is nil. The one thing that clears it is updateWayPointsDistance,
        -- called from the vehicle's own update - so a vehicle nobody is driving never clears it.
        --
        -- That is what made waypoints laid on foot invisible: the write was fine, but the borrowed
        -- vehicle's cache was built before them and never rebuilt, so the draw walked a list the new
        -- points were not in. Established network drew; anything new did not; getting into the truck
        -- updated that vehicle and everything appeared at once.
        --
        -- Passing the cursor position does double duty - it clears the stale cache AND builds the
        -- new one around what is being looked at rather than around a vehicle that may be a
        -- kilometre away, which is the same re-centring the stand-in does for the draw itself.
        -- Not every frame any more: that made the arrows flicker (issue #33, see X.RANGE_STEP).
        -- Built round the camera's look-at point, not the cursor, since 2026-11-13 (X.RANGE_VIEW).
        hookGraphChanges()
        local rx, rz, radius = viewCentre(baseDistance or 100)
        if baseDistance ~= nil then
            AutoDrive.drawDistance = radius
        end
        refreshRange(vehicle, rx, rz, radius)
        holdAutoDriveCentre(vehicle, X.cursorX, X.cursorZ)

        -- While a modal (the browsable manual or the settings dialog) is up, draw NEITHER. We keep
        -- proxyOwnsNetwork true above so AutoDrive's own vehicle-centred draw stays suppressed - the
        -- world just goes quiet behind the modal - but we skip our own editor draw so its waypoint
        -- labels, ids and the editor cursor are not queued as text on top of the page. Engine text
        -- composites in a pass an overlay cannot cover, so the only way to keep it off a modal is not
        -- to draw it (the editor's own network draw and panel are skipped for the same reason).
        local modalUp = ADFlyoverEditor ~= nil and type(ADFlyoverEditor.isModalOpen) == "function"
            and ADFlyoverEditor:isModalOpen()
        if not modalUp then
            -- AutoDrive's own points too, not only its lines and arrows: its extended editor view for
            -- this one call (Wrappers.lua 3b). Cleared again after the pcall, error or not.
            ADFlyoverWrappers.forceExtendedDraw = true
            if not X.pointsLogged then
                X.pointsLogged = true
                Logging.info("[FlyoverEditor]: AutoDrive draws its points in the editor (its extended view, for the editor's draw only; AutoDrive's own setting: %s)",
                    tostring(AutoDrive ~= nil and type(AutoDrive.getSetting) == "function" and AutoDrive.getSetting("EditorMode") or "?"))
            end
            AD.onDrawEditorMode(standIn)
            ADFlyoverWrappers.forceExtendedDraw = false
            adoptRange(vehicle, X.cursorX, X.cursorZ)
            -- AutoDrive draws these as a PAIR - onDrawUIInfo calls onDrawEditorMode and then
            -- onDrawPreviews, under the same condition. Suppressing onDrawUIInfo takes both away, so
            -- calling only the first left the spline tool placing curves that were never drawn, and a
            -- curvature wheel with nothing on screen to show its effect. Same stand-in, same reason.
            --
            -- The AutoDrive.splineInterpolation check here is OURS, not just belt-and-braces: AutoDrive's
            -- own onDrawPreviews only grew "if splineInterpolation == nil or not .valid then return end"
            -- at 3.0.0.8. On 3.0.0.6 and earlier it goes straight to
            -- AutoDrive.splineInterpolation.startNode.y with nothing guarding it - which is nil every
            -- frame there is no live spline preview, i.e. almost always - so calling it unconditionally
            -- crashed on the very first draw on those versions ("attempt to index nil with 'startNode'",
            -- reported from Specialization.lua) and disabled the proxy for the rest of the session. This
            -- mirrors the check newer AutoDrive already does internally, so it is a no-op there and the
            -- one thing that makes this safe on every version regardless of whether AutoDrive's own copy
            -- of it exists.
            if type(AD.onDrawPreviews) == "function"
                and AutoDrive.splineInterpolation ~= nil and AutoDrive.splineInterpolation.valid then
                AD.onDrawPreviews(standIn)
            end
        end
    end)
    ADFlyoverWrappers.forceExtendedDraw = false
    if baseDistance ~= nil then
        AutoDrive.drawDistance = baseDistance
    end
    X.draws = X.draws + 1
    -- The editor's own fallback renderer keys off this: it draws only when we did not.
    X.drewThisFrame = ok

    if not ok then
        X.lastError = tostring(err)
        X.clear()
        X.failed = true
        Logging.error("[%s] proxy draw failed, disabled: %s", X.MOD_NAME, X.lastError)
    end
end

--- Drawn from our own draw() rather than queued, so it needs nothing of AutoDrive's.
function X.drawMarker()
    if not X.enabled or X.cursorX == nil or not X.showMarker then
        return
    end
    local y = terrainHeight(X.cursorX, X.cursorZ)
    drawDebugLine(X.cursorX, y, X.cursorZ, 1, 0, 0, X.cursorX, y + 15, X.cursorZ, 1, 0, 0)
end

function X.describe()
    return string.format("proxy enabled=%s failed=%s cursor=%s/%s draws=%d%s",
        tostring(X.enabled),
        tostring(X.failed),
        X.cursorX and string.format("%.1f", X.cursorX) or "-",
        X.cursorZ and string.format("%.1f", X.cursorZ) or "-",
        X.draws,
        X.lastError and (" LAST ERROR: " .. X.lastError) or "")
end
