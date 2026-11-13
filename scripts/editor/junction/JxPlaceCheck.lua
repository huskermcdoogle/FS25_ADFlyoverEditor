-- Part of the flyover editor, moved out of FlyoverEditor.lua (docs/editor-modules-spec.md). Prelude.lua
-- loads it after FlyoverEditor.lua, in the old file's order.
-- MODSPLIT: HELPERS FROM THE FILES LOADED BEFORE THIS ONE (tools/modsplit/split.py writes this block)
for _, name in ipairs({ "junctionPlacePattern", "junctionRouteCheck", "junctionShareCrossings", "junctionTieTidy", "jxBuildBegin", "jxBuildEnd", "jxState", "jxpUnit", "tryCall" }) do
    if ADFlyoverEditor.shared == nil or ADFlyoverEditor.shared[name] == nil then
        Logging.error("[FlyoverEditor]: JxPlaceCheck.lua needs %s, which no file loaded before it shares", name)
    end
end
local junctionPlacePattern = ADFlyoverEditor.shared.junctionPlacePattern
local junctionRouteCheck = ADFlyoverEditor.shared.junctionRouteCheck
local junctionShareCrossings = ADFlyoverEditor.shared.junctionShareCrossings
local junctionTieTidy = ADFlyoverEditor.shared.junctionTieTidy
local jxBuildBegin = ADFlyoverEditor.shared.jxBuildBegin
local jxBuildEnd = ADFlyoverEditor.shared.jxBuildEnd
local jxState = ADFlyoverEditor.shared.jxState
local jxpUnit = ADFlyoverEditor.shared.jxpUnit
local tryCall = ADFlyoverEditor.shared.tryCall

--- THE PATTERN'S COUNT LEAVES OUT A ROAD PASSING BY (Welker j6, 2026-11-13: "it's dropping a turn by turn
--- not a mod turn"). A two-way field loop running alongside the main road 12.8 m north of the T's centre
--- crossed the 15 m circle twice and read as two more roads: 18 movements, so the T was refused and the
--- junction built turn by turn - though place, which looks only at lanes within max(12 m, 3 lane gaps) of
--- the piece's centre (junctionPlaceRouteCheck), had fitted the T to all 3 roads with no lane end loose.
--- The count now looks at the same roads: each lane end is followed in along its lane (the straightest way
--- on at a fork, up to 60 points), and a lane that runs on past without ever coming inside that circle is
--- left out, with its movements. A lane that ends on the way is counted.
local function junctionLaneReaches(ap, cx, cz, Rc)
    local w, prev = ap.wp, nil
    for _ = 1, 60 do
        -- A lane that ends belongs here (a side road the clear cut back past the circle: registry j67).
        if w == nil then return true end
        if (w.x - cx) ^ 2 + (w.z - cz) ^ 2 <= Rc * Rc then return true end
        local nexts = (ap.dir == "in") and (w.out or {}) or (w.incoming or {})
        local best, bestC = nil, nil
        for _, id in ipairs(nexts) do
            local n = ADGraphManager:getWayPointById(id)
            if n ~= nil and n ~= prev then
                -- The first step goes towards the centre (a two-way line also leads away from it).
                local c = -math.sqrt((n.x - cx) ^ 2 + (n.z - cz) ^ 2)
                if prev ~= nil then
                    local ux, uz = jxpUnit(w.x - prev.x, w.z - prev.z)
                    local vx, vz = jxpUnit(n.x - w.x, n.z - w.z)
                    c = ux * vx + uz * vz
                end
                if bestC == nil or c > bestC then best, bestC = n, c end
            end
        end
        prev, w = w, best
    end
    return false
end
local function junctionTurnCount(movements, res)
    if res == nil or res.ox == nil then return #(movements or {}) end
    local Rc = math.max(12, 3 * (res.L or 4))
    local reaches = {}
    local function ok(ap)
        if reaches[ap] == nil then reaches[ap] = junctionLaneReaches(ap, res.ox, res.oz, Rc) end
        return reaches[ap]
    end
    local n = 0
    for _, m in ipairs(movements or {}) do
        if ok(m.from) and ok(m.to) then n = n + 1 end
    end
    return n
end
-- MODSPLIT: end of the helpers

-- THE ROUTE CHECK FOR A PLACED PIECE (doc 08 step 4). The build's check (junctionRouteCheck) wants the
-- junction's lanes in and out and the turns meant; place works those out from the piece itself:
--   * lanes in and out: every lane crossing a circle three lane gaps out from the piece's centre;
--   * roads: those lanes grouped by their direction from the centre (in and out of one road sit
--     side by side);
--   * meant: every lane in to every lane out on another road - no U-turns.
-- Then the same check: routes AutoDrive could drive that we didn't mean, and meant turns it can't.
local function junctionPlaceRouteCheck(res)
    local cx, cz = res.ox, res.oz
    local Rc = math.max(12, 3 * (res.L or 4))
    local aps, seen = {}, {}
    local ldx, ldz = 0, 0
    local function add(w, dir)
        local k = tostring(w) .. dir
        if seen[k] then return end
        seen[k] = true
        aps[#aps + 1] = { wp = w, dir = dir, bearing = math.atan2(w.x - cx, w.z - cz), dx = ldx, dz = ldz }
    end
    for _, a in pairs(ADGraphManager:getWayPoints()) do
        if a ~= nil and a.id ~= nil then
            local ain = (a.x - cx) ^ 2 + (a.z - cz) ^ 2 <= Rc * Rc
            for _, bid in ipairs(a.out or {}) do
                local b = ADGraphManager:getWayPointById(bid)
                if b ~= nil then
                    local bin = (b.x - cx) ^ 2 + (b.z - cz) ^ 2 <= Rc * Rc
                    if ain ~= bin then ldx, ldz = jxpUnit(b.x - a.x, b.z - a.z) end
                    if not ain and bin then add(a, "in") elseif ain and not bin then add(b, "out") end
                end
            end
        end
    end
    if #aps == 0 then return nil end
    -- Roads: two approaches are one road's two lanes when they run parallel (either way), sit side by side
    -- (within 1.6 lane gaps across) and on the same side of the centre. Not by direction from the centre
    -- alone: a side road meeting far off square (j7, 47 degrees) comes in right beside the main road's arm.
    local road, L0 = {}, res.L or 4
    local function find(i) while road[i] ~= i do i = road[i] end return i end
    for i = 1, #aps do road[i] = i end
    for i = 1, #aps do
        for j = i + 1, #aps do
            local a, b = aps[i], aps[j]
            local par = math.abs(a.dx * b.dx + a.dz * b.dz) > 0.94
            local across = math.abs((b.wp.x - a.wp.x) * a.dz - (b.wp.z - a.wp.z) * a.dx)
            local gap = math.abs(a.bearing - b.bearing)
            if gap > math.pi then gap = 2 * math.pi - gap end
            if par and across < 1.6 * L0 and gap < math.rad(60) then road[find(i)] = find(j) end
        end
    end
    local roots, arm = {}, 0
    for i = 1, #aps do
        local r = find(i)
        if roots[r] == nil then arm = arm + 1 roots[r] = arm end
        road[i] = roots[r]
    end    local moves, placedSet = {}, {}
    for i, a in ipairs(aps) do
        if a.dir == "in" then
            for j, b in ipairs(aps) do
                if b.dir == "out" and road[i] ~= road[j] then
                    local m = { from = { wp = a.wp }, to = { wp = b.wp }, exists = false }
                    moves[#moves + 1] = m
                    placedSet[m] = true
                end
            end
        end
    end
    local rc = junctionRouteCheck({ approaches = aps, movements = moves }, placedSet, cx, cz, Rc)
    if rc == nil then return nil end
    rc.roads, rc.meant = math.max(arm, 1), #moves
    -- A ROAD NO ROUTE REACHES AT ALL isn't part of this piece: a lane of something else crossing the
    -- circle (j34), or a plain piece's arm left loose. Its turns are counted apart as "not joined" instead
    -- of as turns that can't be driven.
    local roadOf = {}
    for i, a in ipairs(aps) do roadOf[tostring(a.wp) .. a.dir] = road[i] end
    local meantBy, missBy = {}, {}
    for _, m in ipairs(moves) do
        for _, r in ipairs({ roadOf[tostring(m.from.wp) .. "in"], roadOf[tostring(m.to.wp) .. "out"] }) do
            meantBy[r] = (meantBy[r] or 0) + 1
        end
    end
    for _, e in ipairs(rc.missing or {}) do
        for _, r in ipairs({ roadOf[tostring(e.from) .. "in"], roadOf[tostring(e.to) .. "out"] }) do
            missBy[r] = (missBy[r] or 0) + 1
        end
    end
    local unjoined = {}
    for r, n in pairs(meantBy) do if (missBy[r] or 0) >= n then unjoined[r] = true end end
    local kept, nUn = {}, 0
    for _ in pairs(unjoined) do nUn = nUn + 1 end
    for _, e in ipairs(rc.missing or {}) do
        if not unjoined[roadOf[tostring(e.from) .. "in"]] and not unjoined[roadOf[tostring(e.to) .. "out"]] then
            kept[#kept + 1] = e
        end
    end
    rc.missing, rc.unjoined = kept, nUn
    return rc
end

--- THE JUNCTION'S MOVEMENTS, COUNTED AT 15 M from a given spot, whatever the search radius (the pattern's
--- test, step A, in game 2026-10-12): at the user's 22 m the build's circle took in more than the junction
--- - the course's J4 read 12 movements and 1e, its twin 1w inside the circle, 4 - so the T was refused
--- where it fitted. 15 m is what every survey result was measured at. Worked out with the road, obstacle
--- and swept checks off: they refuse turns but never change which there are. At 15 m from the click
--- itself the build's own count is that already.
--- A TWIN CLOSER THAN 30 M (step A, 2026-10-15): at a part of a split junction the circle shrinks to half
--- the way to the other part, 8 m at the least, and does not grow to cut lane ends - built after its twin,
--- 1e's 15 m circle took in 1w's T 20 m off and was refused, laid turn by turn, and those wide turns were
--- then cut away by 1w's next clear. Only for twins: shrunk for any neighbour, survey j86 counted 6 of its
--- 14 movements and was given a T.
function ADFlyoverEditor:junctionMovementsAt15(jp, ox, oz, res)
    if self._jxCountAt15 or ox == nil then return #(jp.movements or {}) end
    local R = 15
    tryCall("junction build: the twin part for the count", function()
        for _, e in ipairs(self:junctionRegistry() or {}) do
            if e.decision == "split" and e.parts ~= nil and #e.parts >= 2 then
                local here = nil
                for _, q in ipairs(e.parts) do
                    if (q.x - ox) ^ 2 + (q.z - oz) ^ 2 <= 6 * 6 then here = q end
                end
                for _, q in ipairs(here and e.parts or {}) do
                    local d = math.sqrt((q.x - here.x) ^ 2 + (q.z - here.z) ^ 2)
                    if q ~= here and d < 30 then R = math.min(R, math.max(8, d / 2)) end
                end
            end
        end
    end)
    local a = self.junctionArmed
    if R == 15 and math.abs(self:junctionRadiusValue() - 15) < 0.5 and a ~= nil and math.abs(a.cx - ox) < 0.01
        and math.abs(a.cz - oz) < 0.01 then
        return junctionTurnCount(jp.movements, res)
    end
    local keep = { self.junctionRadius, self.junctionPreview, self.junctionPreviewKey, self.junctionSite,
        self.junctionRefused, self.junctionSwept, self.junctionCheckSurface, self.junctionCheckObstacles,
        self.junctionArmed, AutoDrive.FLYOVER_JUNCTION_GROW_TO_ENDS }
    self._jxCountAt15 = true
    -- The circle still grows to the lane ends a clear cut (j86's far roads are found only that way),
    -- except beside a twin, where it would reach into the twin.
    if R < 15 then AutoDrive.FLYOVER_JUNCTION_GROW_TO_ENDS = false end
    self.junctionRadius, self.junctionSwept, self.junctionCheckSurface, self.junctionCheckObstacles = R, false, false, false
    self.junctionArmed = { cx = ox, cz = oz, cy = (keep[9] ~= nil and keep[9].cy) or 0 }
    self.junctionPreview, self.junctionPreviewKey = nil, nil
    local n = #(jp.movements or {})
    tryCall("junction build: the pattern's count at 15 m", function()
        self:updateJunctionPreview()
        local p15 = self.junctionPreview
        if p15 ~= nil and not p15.clearMode and not p15.placeMode then n = junctionTurnCount(p15.movements, res) end
    end)
    self.junctionRadius, self.junctionPreview, self.junctionPreviewKey, self.junctionSite = keep[1], keep[2], keep[3], keep[4]
    self.junctionRefused, self.junctionSwept, self.junctionCheckSurface, self.junctionCheckObstacles = keep[5], keep[6], keep[7], keep[8]
    self.junctionArmed = keep[9]
    AutoDrive.FLYOVER_JUNCTION_GROW_TO_ENDS = keep[10]
    self._jxCountAt15 = false
    return n
end

--- DOES THE PATTERN FIT, dry: the build's own test (junctionBuildAsPattern), asked without laying
--- anything, so the card can say before the right-click what the build will do (doc 12). Returns the
--- site and place's plan where the pattern (junctionPattern: mod or smooth) fits every road, else nil
--- and why not.
function ADFlyoverEditor:junctionPatternFit(jp)
    local site = self.junctionSite
    if site ~= nil and not site.virgin then
        return nil, nil, "turn wiring is still here"
    end
    -- NO SITE FROM THE FINDER: THE SAME TRIES FOR EVERY JUNCTION, NUMBERED OR NOT (the user, 2026-11-03: a
    -- numbered site must not get a different build from the same junction fresh). Before, a numbered site was
    -- fitted at its saved point and nowhere else, and a fresh one at the click and the side road's mouth, with
    -- a check for turns still wired that a road bending through the junction tripped (survey j79). Now every
    -- such junction is tried at the click, at the side road's mouth (the lane end and lane start nearest the
    -- click), and at its saved point if it has one; the first try that lays the whole pattern is the site.
    -- A wired junction is the finder's to see (refused above), and the route check still guards the rest.
    -- One intended difference: a PART of a junction the user split is tried at its saved point first, as
    -- before - each part sees its twin's turns, kept on purpose (the course's pair: 1w lies 15.3 m from the
    -- pair's middle). A junction with no number is "new" in the log and on the card.
    local tries = nil
    if site == nil then
        local saved, bd = nil, 15 * 15
        for _, e in ipairs(self:junctionRegistry() or {}) do
            local spots = { e }
            if e.decision == "split" and e.parts ~= nil and #e.parts >= 2 then spots = e.parts end
            for _, q in ipairs(spots) do
                local d = (q.x - jp.cx) ^ 2 + (q.z - jp.cz) ^ 2
                if d < bd then saved, bd = { x = q.x, z = q.z, virgin = true, part = (spots ~= nil and q ~= e) or nil }, d end
            end
        end
        local fresh = (saved == nil) or nil
        tries = {}
        if saved ~= nil and saved.part then tries[1] = saved end
        if #(jp.movements or {}) > 0 then
            tries[#tries + 1] = { x = jp.cx, z = jp.cz, virgin = true, fresh = fresh }
            local e, s, de, ds = nil, nil, 20 * 20, 20 * 20
            for _, w in pairs(ADGraphManager:getWayPoints()) do
                if w ~= nil and w.id ~= nil then
                    local d = (w.x - jp.cx) ^ 2 + (w.z - jp.cz) ^ 2
                    local nin, nout = #(w.incoming or {}), #(w.out or {})
                    if nout == 0 and nin >= 1 and d < de then e, de = w, d end
                    if nin == 0 and nout >= 1 and d < ds then s, ds = w, d end
                end
            end
            if e ~= nil and s ~= nil and (e.x - s.x) ^ 2 + (e.z - s.z) ^ 2 < 14 * 14 then
                tries[#tries + 1] = { x = (e.x + s.x) / 2, z = (e.z + s.z) / 2, virgin = true, fresh = fresh }
            end
        end
        if saved ~= nil and not saved.part then tries[#tries + 1] = saved end
        site = tries[1]
    end
    if site == nil then
        return nil, nil, "no junction place knows here"
    end
    local shape = self.junctionPattern or "exact"
    local ok, res, why = tryCall("junction build: does the pattern fit", function()
        return junctionPlacePattern(site.x, site.z, 15, shape, true)
    end)
    local function good(o, r) return o and r ~= nil and #(r.loose or {}) == 0 and not (r.shape == "plain" and r.kind ~= "X") end
    for i = 2, #(tries or {}) do
        if good(ok, res) then break end
        local t = tries[i]
        local ok2, res2, why2 = tryCall("junction build: does the pattern fit (another try)", function()
            return junctionPlacePattern(t.x, t.z, 15, shape, true)
        end)
        if good(ok2, res2) then site, ok, res, why = t, ok2, res2, why2 end
    end
    if not ok or res == nil then
        return nil, nil, tostring(why or "it does not fit")
    end
    if #(res.loose or {}) > 0 then
        return nil, nil, string.format("it would leave %d lane end(s) loose", #res.loose)
            .. ((res.fitWhy ~= nil) and string.format(" (the fitted %s: %s)", tostring(res.kind), tostring(res.fitWhy)) or "")
    end
    -- ONLY A PLAIN TWO-LANE T OR X: the pattern lays 6 movements on a T and 12 on an X, so the junction
    -- must have exactly those - no more (a T laid on a 4-way left half its routes out: 38, 83 on the
    -- survey map), no fewer (one-way roads), refused turns counted, as the pattern lays them anyway.
    -- And never the plain piece on a T: that is place's fallback where the T does not fit, and in game
    -- it left a road unjoined (43, 2026-10-07).
    -- From the click, as every survey result was counted; where that disagrees, from the piece's own centre
    -- too, and either will do. From the click alone 1e read 4 from one spot and 6 from another two metres
    -- off; from the centre alone j34 took in a lane of something else passing (12).
    local click = self.junctionArmed or { cx = jp.cx, cz = jp.cz }
    local need = self:junctionMovementsAt15(jp, click.cx, click.cz, res)
    if need ~= (res.lays or ((res.kind == "X") and 12 or 6)) then
        local atCentre = self:junctionMovementsAt15(jp, res.ox, res.oz, res)
        -- Both counts in the log when neither will do: in game (build 548) 1w read 7 from a click 5 m up its
        -- side road where offline both read 6, and the log could not say which count it was.
        if atCentre ~= (res.lays or ((res.kind == "X") and 12 or 6)) then
            Logging.info("[FlyoverEditor]: junction build - the %s's count: %d movement(s) from the click at %.1f, %.1f, %d from its centre at %.1f, %.1f, %d at the search radius (%.0f m).",
                tostring(res.kind), need, click.cx, click.cz, atCentre, res.ox, res.oz, #(jp.movements or {}), self:junctionRadiusValue())
        end
        if atCentre == (res.lays or ((res.kind == "X") and 12 or 6)) then need = atCentre end
    end
    local lays = res.lays or ((res.kind == "X") and 12 or 6)
    if need ~= lays then
        return nil, nil, string.format("the junction has %d movement(s), the %s lays %d", need, tostring(res.kind), lays)
    end
    if res.shape == "plain" and res.kind ~= "X" then
        return nil, nil, "only the plain piece would go here"
            .. ((res.fitWhy ~= nil) and string.format(" (the fitted T: %s)", tostring(res.fitWhy)) or "")
    end
    return site, res
end

--- Place mode's right-click: lay the X or T the preview worked out, under one undo.
--- THE BUILD LAYS THE MOD'S PATTERN WHERE IT FITS (the user, 2026-10-02 "build must place the X/T pattern",
--- and 2026-10-08). The traffic study (doc 09) ran every pair of movements through each layout: the
--- mod's exact T and plain X came out with no crash and no stand-off, for both tractor rigs, where the
--- turn-by-turn build of the same X still crashed (24 of 3168 runs, big rig). So on a cleared junction
--- the build first asks place, dry, whether the pattern fits; if it joins every road there (no lane
--- end left loose) it is laid exactly as place lays it, and the turn-by-turn build is only for
--- junctions the pattern does not fit. Wired, or nowhere place would work, it says no.
--- Returns true when it laid the pattern (the build is done).
function ADFlyoverEditor:junctionBuildAsPattern(jp)
    self.junctionLastPattern, self.junctionLastPatternWhy = nil, nil
    local site, res, why = self:junctionPatternFit(jp)
    if site == nil then
        self.junctionLastPatternWhy = why
        return false
    end
    local shape = self.junctionPattern or "exact"
    Logging.info("[FlyoverEditor]: junction build - the mod's %s %s fits every road here, so it is laid as the pattern (the traffic study, doc 09).",
        tostring(res.shape), tostring(res.kind))
    if site.fresh then
        Logging.info("[FlyoverEditor]: junction build - a new junction (no number yet, no turn wired): the mod's %s fitted at %.1f, %.1f.",
            tostring(res.kind), site.x, site.z)
    end
    self.junctionPreview = { placeMode = true, cx = site.x, cz = site.z, shape = shape, ok = true, plan = res }
    self:applyJunctionPlace()
    local last = self.junctionLastPlace or {}
    self.junctionLastPattern = { shape = last.shape, kind = last.kind }
    self.junctionLastRouteCheck = self.junctionLastPlaceRouteCheck
    self:junctionBuildCheckKeep({ card = last.routeCard or { "Route check: could not run - see the log" },
        number = jp.junctionNumber, x = site.x, z = site.z, extra = last.extra })
    return true
end

function ADFlyoverEditor:applyJunctionPlace()
    local jp = self.junctionPreview
    if jp == nil or not jp.ok then return end
    local cap = self:debugCaptureBegin("place", { x = jp.cx, z = jp.cz }, {
        string.format("shape                %s", tostring(jp.shape)),
    })
    ADEditorHistory:snapshot("place junction")
    jxBuildBegin()
    local okCall, res, why = tryCall("junction place", function()
        return junctionPlacePattern(jp.cx, jp.cz, 15, jp.shape)
    end)
    local placed = okCall and res ~= nil
    -- Smooth curves cross the lanes and each other between the pattern's own points: each crossing gets
    -- its shared point, as everywhere else.
    local shared = 0
    -- (Not the plain piece: it is the mod's own shape, its shared points already in it, and it may sit
    -- over roads it does not fit, which it must not be joined to.)
    if placed and res.shape ~= "plain" and AutoDrive.FLYOVER_JUNCTION_SHARE_CROSSINGS ~= false then
        tryCall("junction share crossings", function() shared = junctionShareCrossings(jp.cx, jp.cz, 15) end)
    end
    -- ...and the old lane points left right beside the pattern's ties taken out (doc 09).
    if placed and res.shape ~= "plain" and AutoDrive.FLYOVER_JUNCTION_TIE_TIDY ~= false then
        local tidied = 0
        tryCall("junction tie tidy", function() tidied = junctionTieTidy(jp.cx, jp.cz, 15) end)
        if tidied > 0 then
            ADFlyoverSettings.debugLog("[FlyoverEditor]: junction - %d old lane point(s) right beside a new tie taken out, so AutoDrive sees further ahead.", tidied)
        end
    end
    if placed then
        ADFlyoverSettings.debugLog("[FlyoverEditor]: junction placed: %s %s, lane gap %.1f m, %d turn piece(s), %d shared crossing point(s), %d loose end(s).",
            res.shape == "exact" and "mod" or res.shape, res.kind, res.L, res.turns, shared, #(res.loose or {}))
        if res.fitWhy ~= nil then
            ADFlyoverSettings.debugLog("[FlyoverEditor]:   placed plain because it does not fit: %s.", tostring(res.fitWhy))
        end
    else
        Logging.warning("[FlyoverEditor]: junction place failed: %s", tostring(why or "see above"))
    end
    -- THE ROUTE CHECK on the piece as laid (report only: never refused, doc 08).
    local rc = nil
    if placed then
        tryCall("junction place route check", function() rc = junctionPlaceRouteCheck(res) end)
    end
    local routeCard = nil
    if placed then
        if rc == nil then
            routeCard = { "Route check: could not run - see the log" }
        elseif #rc.extra == 0 and #(rc.missing or {}) == 0 then
            routeCard = { string.format("Route check: all %d routes as meant", rc.routes) }
            if (rc.unjoined or 0) > 0 then routeCard[#routeCard + 1] = string.format("%d road(s) nearby not joined to it", rc.unjoined) end
        else
            routeCard = {}
            if #rc.extra > 0 then routeCard[#routeCard + 1] = string.format("Route check: %d route(s) we did not lay", #rc.extra) end
            if #(rc.missing or {}) > 0 then routeCard[#routeCard + 1] = string.format("Route check: %d turn(s) cannot be driven", #rc.missing) end
            if (rc.unjoined or 0) > 0 then routeCard[#routeCard + 1] = string.format("%d road(s) nearby not joined to it", rc.unjoined) end
            routeCard[#routeCard + 1] = "see the log for where"
        end
        if rc ~= nil then
            ADFlyoverSettings.debugLog("[FlyoverEditor]: junction place route check - %d road(s), %d turn(s) meant, %d route(s) found, %d extra, %d cannot be driven, %d road(s) not joined.",
                rc.roads or 0, rc.meant or 0, rc.routes, #rc.extra, #(rc.missing or {}), rc.unjoined or 0)
            for _, e in ipairs(rc.extra) do
                Logging.warning("[FlyoverEditor]:   route we did not lay: from the lane in at %.1f, %.1f to the lane out at %.1f, %.1f.",
                    e.from.x, e.from.z, e.to.x, e.to.z)
                -- The way it goes, point by point, so where it slips through can be seen.
                local via = {}
                for i, w in ipairs(e.path or {}) do
                    if i <= 16 then via[#via + 1] = string.format("%.1f,%.1f", w.x, w.z) end
                end
                ADFlyoverSettings.debugLog("[FlyoverEditor]:     by way of %s%s", table.concat(via, " > "),
                    (#(e.path or {}) > 16) and " ..." or "")
            end
            for _, e in ipairs(rc.missing or {}) do
                Logging.warning("[FlyoverEditor]:   turn that cannot be driven: from the lane in at %.1f, %.1f to the lane out at %.1f, %.1f.",
                    e.from.x, e.from.z, e.to.x, e.to.z)
            end
        end
    end
    self.junctionLastPlace = { ok = placed, kind = placed and res.kind or nil, shape = placed and res.shape or nil,
        routeCard = routeCard, extra = rc and #rc.extra or nil, missing = rc and #(rc.missing or {}) or nil, routes = rc and rc.routes or nil,
        unjoined = rc and rc.unjoined or nil,
        turns = placed and res.turns or 0, shared = shared, why = (not placed) and tostring(why) or nil,
        loose = placed and #(res.loose or {}) or 0, fitWhy = placed and res.fitWhy or nil,
        x = jp.cx, z = jp.cz }
    self.junctionLastPlaceRouteCheck = rc
    self.junctionLastLinkLabels = jxState.jxLinkLabel
    self.junctionLastNodeLabels = jxState.jxNodeLabel
    jxBuildEnd()
    self:invalidateIdReferences()
    ADGraphManager:markChanges()
    self:debugCaptureEnd(cap)
    self.junctionArmed, self.junctionPreview, self.junctionPreviewKey = nil, nil, nil
end
