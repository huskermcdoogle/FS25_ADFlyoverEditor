--[[
Field link tool: joins an AutoDrive field loop to the main road with the mod's own connection
(docs/field-link-tool.md, agreed with the user 2026-11-15).

  one link   hover the field loop: the link shows, square across to the road; click lays it
  auto       click a field loop: links are planned round it; tick the ones wanted, then lay them

What is laid, from the loop to the road:
  - an even Y onto the loop: a tie 3.5 m off the loop, two two-way legs to loop points 3.5 m either
    side along it (45 / 45 degrees; a single square join would be a 90 degree bend, which AutoDrive
    never routes - over 80)
  - one two-way link, square to the road, from the tie to the road
  - the junction tool's farm-road T where it meets the road (JxBuild, the place code laid as is)
One undo takes all of it back.

Loaded after FlyoverEditor.lua and the junction files (it adds to ADFlyoverEditor and uses the place
code), see Prelude.EDITOR_FILES.
]]

local E = ADFlyoverEditor

E.TOOL.FIELDLINK = 17
E.TOOL_NAMES[E.TOOL.FIELDLINK] = "field link"

E.FIELDLINK_REACH = 50      -- the loop may be this far from the near lane's centre (m)
E.FIELDLINK_MIN = 9         -- and at least this close: mouth 1.9 + link 3.5 + tie 3.5
E.FIELDLINK_SLANT = 20      -- the loop may run this many degrees off the road's line
E.FIELDLINK_TIE = 3.5       -- the tie sits this far off the loop
E.FIELDLINK_LEG = 3.5       -- the legs land this far along the loop either side
E.FIELDLINK_MOUTH = 1.9     -- the link stops about here past the near lane; the T puts its mouth at half a lane gap
E.FIELDLINK_STEP = 5        -- link points at most this far apart
E.FIELDLINK_SNAP = 1.0      -- a loop point this close to where a leg lands is used as it is
E.FIELDLINK_PICK = 4        -- the cursor picks the loop within this distance (m)
E.FIELDLINK_SAMPLE = 4      -- auto: a spot tried every this far round the loop (m)
E.FIELDLINK_EDGE = 15       -- auto: a planned spot keeps this far from the end of a stretch that fits (m)
E.FIELDLINK_MAX_AUTO = 12   -- auto: never more links than this on one loop

E.fieldLinkMode = "one"     -- "one" | "auto"
E.fieldLinkDrive = 400      -- auto: the longest drive along the loop to a link (m)
E.fieldLinkApart = 100      -- auto: links at least this far apart along the road (m)
E.fieldLinkJunc = 15        -- a new T at least this far from any other junction (m); the user, 2026-11-15: 15 m (j20 has a fork 16 m off)

-- ---------------------------------------------------------------------------------------------
-- small helpers

local function unit(x, z)
    local n = math.sqrt(x * x + z * z)
    if n < 1e-9 then return 0, 0 end
    return x / n, z / n
end

local function wp(id) return ADGraphManager:getWayPointById(id) end

local function linked(a, b) return table.contains(a.out or {}, b.id) end
local function twoWay(a, b) return linked(a, b) and linked(b, a) end

local function neighbourIds(w)
    local seen, list = {}, {}
    for _, id in ipairs(w.out or {}) do if not seen[id] then seen[id] = true list[#list + 1] = id end end
    for _, id in ipairs(w.incoming or {}) do if not seen[id] then seen[id] = true list[#list + 1] = id end end
    return list
end

local function within(x, z, r)
    local t = {}
    for _, w in pairs(ADGraphManager:getWayPoints()) do
        if w ~= nil and w.id ~= nil and w.x ~= nil and (w.x - x) ^ 2 + (w.z - z) ^ 2 <= r * r then t[#t + 1] = w end
    end
    return t
end

local function deg(c) return math.deg(math.acos(math.max(-1, math.min(1, c)))) end

-- where segment p-q crosses segment a-b: t along p-q (0..1) and s along a-b, or nil
local function crossAt(px, pz, qx, qz, ax, az, bx, bz)
    local rx, rz, sx, sz = qx - px, qz - pz, bx - ax, bz - az
    local den = rx * sz - rz * sx
    if math.abs(den) < 1e-9 then return nil end
    local t = ((ax - px) * sz - (az - pz) * sx) / den
    local s = ((ax - px) * rz - (az - pz) * rx) / den
    if t < 0 or t > 1 or s < 0 or s > 1 then return nil end
    return t, s
end

-- ---------------------------------------------------------------------------------------------
-- the loop

--- The two-way link under the cursor: { a, b, t, x, z } (t along a -> b), or nil.
function E:fieldLinkLoopAt(x, z, r)
    r = r or self.FIELDLINK_PICK
    local best, bd = nil, r * r
    for _, a in ipairs(within(x, z, r + 60)) do
        for _, bid in ipairs(a.out or {}) do
            local b = wp(bid)
            if b ~= nil and a.id < b.id and twoWay(a, b) then
                local dx, dz = b.x - a.x, b.z - a.z
                local len2 = dx * dx + dz * dz
                if len2 > 1e-6 then
                    local t = math.max(0, math.min(1, ((x - a.x) * dx + (z - a.z) * dz) / len2))
                    local px, pz = a.x + t * dx, a.z + t * dz
                    local d = (px - x) ^ 2 + (pz - z) ^ 2
                    if d < bd then best, bd = { a = a, b = b, t = t, x = px, z = pz }, d end
                end
            end
        end
    end
    return best
end

-- The next point on along the loop after a -> b: b's other two-way neighbour, the straightest one.
local function onward(a, b)
    local hx, hz = unit(b.x - a.x, b.z - a.z)
    local best, bc = nil, -2
    for _, id in ipairs(neighbourIds(b)) do
        local c = wp(id)
        if c ~= nil and c ~= a and twoWay(b, c) then
            local cx, cz = unit(c.x - b.x, c.z - b.z)
            local cs = hx * cx + hz * cz
            if cs > bc then best, bc = c, cs end
        end
    end
    return best
end

--- Walk `dist` metres along the loop from the point t along a -> b, towards b. Returns the place
--- { x, z, p, q, s } (s along p -> q) and every point passed on the way, or nil where the loop ends.
local function walk(a, b, t, dist)
    local cx, cz = a.x + t * (b.x - a.x), a.z + t * (b.z - a.z)
    local passed = {}
    for _ = 1, 400 do
        local left = math.sqrt((b.x - cx) ^ 2 + (b.z - cz) ^ 2)
        if dist <= left + 1e-6 then
            local ux, uz = unit(b.x - a.x, b.z - a.z)
            local x, z = cx + ux * dist, cz + uz * dist
            local L = math.sqrt((b.x - a.x) ^ 2 + (b.z - a.z) ^ 2)
            local s = L > 1e-9 and math.sqrt((x - a.x) ^ 2 + (z - a.z) ^ 2) / L or 0
            return { x = x, z = z, p = a, q = b, s = s }, passed
        end
        dist = dist - left
        passed[#passed + 1] = b
        local c = onward(a, b)
        if c == nil then return nil, passed end
        a, b, cx, cz = b, c, b.x, b.z
    end
    return nil, passed
end

--- The whole loop from a link on it, as a ring of points, or nil when it is not a closed loop.
function E:fieldLinkRing(a, b)
    local ring = { a }
    local p, q = a, b
    for _ = 1, 20000 do
        if q == a then return ring end
        ring[#ring + 1] = q
        local c = onward(p, q)
        if c == nil then return nil end
        p, q = q, c
    end
    return nil
end

local function inRing(ring, x, z)
    local c = false
    local j = #ring
    for i = 1, #ring do
        local pi, pj = ring[i], ring[j]
        if (pi.z > z) ~= (pj.z > z) and x < (pj.x - pi.x) * (z - pi.z) / (pj.z - pi.z) + pi.x then c = not c end
        j = i
    end
    return c
end

-- ---------------------------------------------------------------------------------------------
-- the plan for one spot

--- Everything about a link at the loop spot `at` ({ a, b, t, x, z }). `ring` (optional) is the loop's
--- ring, to tell the field side; `opts` may carry junc (m). Returns a plan; plan.ok false carries why.
function E:fieldLinkPlanAt(at, ring, opts)
    opts = opts or {}
    local a, b = at.a, at.b
    local ux, uz = unit(b.x - a.x, b.z - a.z)
    local plan = { ok = false, at = at, P = { x = at.x, z = at.z }, ux = ux, uz = uz }
    local reachRay = self.FIELDLINK_REACH / math.cos(math.rad(self.FIELDLINK_SLANT)) + 2
    local cands = {}
    for _, sg in ipairs({ 1, -1 }) do
        local nx, nz = -uz * sg, ux * sg
        if ring == nil or not inRing(ring, at.x + nx * 1.0, at.z + nz * 1.0) then
            cands[#cands + 1] = { nx = nx, nz = nz }
        end
    end
    local best = nil
    for _, cd in ipairs(cands) do
        local ex, ez = at.x + cd.nx * reachRay, at.z + cd.nz * reachRay
        local hit, ht = nil, nil
        for _, w in ipairs(within(at.x, at.z, reachRay + 30)) do
            for _, id in ipairs(w.out or {}) do
                local v = wp(id)
                if v ~= nil and v ~= w and w ~= a and w ~= b and v ~= a and v ~= b then
                    local t = crossAt(at.x, at.z, ex, ez, w.x, w.z, v.x, v.z)
                    if t ~= nil and t * reachRay > 0.5 and (ht == nil or t < ht) then hit, ht = { w = w, v = v }, t end
                end
            end
        end
        if hit ~= nil then
            local r = { nx = cd.nx, nz = cd.nz, hit = hit, dist = ht * reachRay }
            if best == nil or r.dist < best.dist then best = r end
        end
    end
    if best == nil then
        plan.why = string.format("No road within %d m square across from here.", self.FIELDLINK_REACH)
        return plan
    end
    plan.nx, plan.nz = best.nx, best.nz
    local la, lb = best.hit.w, best.hit.v
    if twoWay(la, lb) then
        plan.why = "The first line square across from here runs both ways. The link only joins a road of one-way lanes."
        return plan
    end
    local dx, dz = unit(lb.x - la.x, lb.z - la.z)
    plan.dx, plan.dz = dx, dz
    plan.slant = deg(math.abs(ux * dx + uz * dz))
    -- square to the near lane: C is the loop spot's foot on it, m points from the field to the road
    local s = (at.x - la.x) * dx + (at.z - la.z) * dz
    local Cx, Cz = la.x + s * dx, la.z + s * dz
    plan.near = math.sqrt((at.x - Cx) ^ 2 + (at.z - Cz) ^ 2)
    local mx, mz = unit(Cx - at.x, Cz - at.z)
    plan.mx, plan.mz = mx, mz
    plan.lane = { a = la, b = lb }
    if plan.near > self.FIELDLINK_REACH then
        plan.why = string.format("No road within %d m square across from here.", self.FIELDLINK_REACH)
        return plan
    end
    if plan.near < self.FIELDLINK_MIN then
        plan.why = string.format("The loop is only %.1f m from the near lane here. The link and its Y need %d m.", plan.near, self.FIELDLINK_MIN)
        return plan
    end
    if plan.slant > self.FIELDLINK_SLANT then
        plan.why = string.format("The loop runs %d° off the road here. Up to %d° is allowed.", math.floor(plan.slant + 0.5), self.FIELDLINK_SLANT)
        return plan
    end
    -- the tie, and the link from it square to the road
    local tnx, tnz = best.nx, best.nz
    local Tx, Tz = at.x + tnx * self.FIELDLINK_TIE, at.z + tnz * self.FIELDLINK_TIE
    local st = (Tx - la.x) * dx + (Tz - la.z) * dz
    local Ctx, Ctz = la.x + st * dx, la.z + st * dz          -- the T's crossing on the near lane
    local Ex, Ez = Ctx - mx * self.FIELDLINK_MOUTH, Ctz - mz * self.FIELDLINK_MOUTH
    plan.tie = { x = Tx, z = Tz }
    plan.E = { x = Ex, z = Ez }
    plan.C = { x = Ctx, z = Ctz }
    plan.linkLen = math.sqrt((Ex - Tx) ^ 2 + (Ez - Tz) ^ 2)
    if plan.linkLen < 3 then
        plan.why = string.format("The loop is only %.1f m from the near lane here. The link and its Y need %d m.", plan.near, self.FIELDLINK_MIN)
        return plan
    end
    -- the road there must be two one-way lanes: the far lane, running the other way, 2-8 m beyond
    local far = nil
    for _, w in ipairs(within(Ctx, Ctz, 30)) do
        for _, id in ipairs(w.out or {}) do
            local v = wp(id)
            if v ~= nil and v ~= w and not twoWay(w, v) then
                local t = crossAt(Ctx + mx * 1.5, Ctz + mz * 1.5, Ctx + mx * 8, Ctz + mz * 8, w.x, w.z, v.x, v.z)
                if t ~= nil then
                    local fx, fz = unit(v.x - w.x, v.z - w.z)
                    if fx * dx + fz * dz < -0.9 then far = { w = w, v = v } end
                end
            end
        end
    end
    if far == nil then
        plan.why = "The road here isn't two one-way lanes. The farm-road T needs them."
        return plan
    end
    -- nothing else in the way between the loop and the road
    for _, w in ipairs(within((Tx + Ex) / 2, (Tz + Ez) / 2, plan.linkLen / 2 + 30)) do
        for _, id in ipairs(w.out or {}) do
            local v = wp(id)
            if v ~= nil and v ~= w and not (w == la and v == lb) and w ~= a and w ~= b and v ~= a and v ~= b then
                if crossAt(Tx, Tz, Ex, Ez, w.x, w.z, v.x, v.z) ~= nil then
                    plan.why = "Another line crosses where the link would go."
                    return plan
                end
            end
        end
    end
    -- far enough from every other junction (a point with three or more neighbours)
    local jmin = opts.junc or self.fieldLinkJunc
    for _, w in ipairs(within(Ctx, Ctz, jmin)) do
        if #neighbourIds(w) >= 3 then
            plan.why = string.format("The T would be %.0f m from another junction. It needs %d m.",
                math.sqrt((w.x - Ctx) ^ 2 + (w.z - Ctz) ^ 2), jmin)
            return plan
        end
    end
    -- the legs: 3.5 m along the loop either side
    local fwd, passF = walk(a, b, at.t, self.FIELDLINK_LEG)
    local back, passB = walk(b, a, 1 - at.t, self.FIELDLINK_LEG)
    if fwd == nil or back == nil then
        plan.why = "The loop ends too close to here for the Y."
        return plan
    end
    for _, w in ipairs(passF) do if #neighbourIds(w) > 2 then plan.why = "Something already joins the loop here." return plan end end
    for _, w in ipairs(passB) do if #neighbourIds(w) > 2 then plan.why = "Something already joins the loop here." return plan end end
    local function landing(pl)
        local snap = self.FIELDLINK_SNAP
        if (pl.q.x - pl.x) ^ 2 + (pl.q.z - pl.z) ^ 2 <= snap * snap and #neighbourIds(pl.q) <= 2 then return { node = pl.q, x = pl.q.x, z = pl.q.z } end
        if (pl.p.x - pl.x) ^ 2 + (pl.p.z - pl.z) ^ 2 <= snap * snap and #neighbourIds(pl.p) <= 2 then return { node = pl.p, x = pl.p.x, z = pl.p.z } end
        return { x = pl.x, z = pl.z, p = pl.p, q = pl.q, s = pl.s }
    end
    plan.legA, plan.legB = landing(back), landing(fwd)
    if plan.legA.node ~= nil and plan.legA.node == plan.legB.node then
        plan.why = "The loop's points are too far apart here for the Y."
        return plan
    end
    -- the bends a truck takes: onto a leg from the loop, and from a leg onto the link (AutoDrive routes
    -- 80 degrees at most; the even Y is 45 / 45 when the loop runs square)
    local worst = 0
    local lkx, lkz = unit(Ex - Tx, Ez - Tz)
    for _, lg in ipairs({ { land = plan.legA, along = 1 }, { land = plan.legB, along = -1 } }) do
        local gx, gz = unit(Tx - lg.land.x, Tz - lg.land.z)
        worst = math.max(worst, deg(gx * lkx + gz * lkz))                         -- leg -> link, at the tie
        worst = math.max(worst, deg(gx * ux * lg.along + gz * uz * lg.along))     -- loop -> leg, where it lands
    end
    plan.bend = worst
    if worst > 75 then
        plan.why = string.format("The Y would bend %d° here. AutoDrive needs under 80°.", math.floor(worst + 0.5))
        return plan
    end
    plan.ok = true
    return plan
end

--- The plan for the loop spot under (x, z), or nil when the cursor is not on a two-way line.
function E:fieldLinkPlan(x, z)
    local at = self:fieldLinkLoopAt(x, z)
    if at == nil then return nil end
    local ring = self:fieldLinkRing(at.a, at.b)
    return self:fieldLinkPlanAt(at, ring)
end

-- ---------------------------------------------------------------------------------------------
-- laying it

-- The surface nearest the loop's height (the ground tool's targeting, as the junction place reads it),
-- the terrain where that cannot be read, the loop's own height offline.
local function groundY(x, z, near)
    local y = near
    if E.groundTargetAt ~= nil and near ~= nil then
        local ok, v = pcall(E.groundTargetAt, E, x, near, z, near, true)
        if ok and type(v) == "number" then return v end
    end
    if E.resolveHeightAt ~= nil then
        local ok, v = pcall(E.resolveHeightAt, E, x, z, near)
        if ok and type(v) == "number" then y = v end
    end
    return y or 0
end

-- Lay the link and its Y for one plan (no snapshot, no T). Returns the link's end point (by the road),
-- or nil and why.
function E:fieldLinkLayLink(plan)
    local a = plan.at.a
    local flags = a.flags or AutoDrive.FLAG_NONE
    -- the legs' landing points on the loop: a point put into the loop is part of it (its flags and field
    -- number carried on, insertOnSegment)
    local ids = {}
    local done = {}
    for k, lg in ipairs({ plan.legA, plan.legB }) do
        if lg.node ~= nil then
            ids[k] = lg.node.id
        else
            local p, q = lg.p, lg.q
            -- the other leg may already have split this link: find the piece it lies on now
            for _, d in ipairs(done) do
                if (d.p == p and d.q == q) or (d.p == q and d.q == p) then
                    local along = (lg.x - p.x) * (q.x - p.x) + (lg.z - p.z) * (q.z - p.z)
                    local dAlong = (d.x - p.x) * (q.x - p.x) + (d.z - p.z) * (q.z - p.z)
                    if along > dAlong then p = wp(d.id) else q = wp(d.id) end
                end
            end
            local id = self:insertOnSegment(p.id, q.id, { x = lg.x, y = groundY(lg.x, lg.z, p.y), z = lg.z }, true, p.flags or flags)
            if id == nil then return nil, "could not put a point into the loop" end
            ids[k] = id
            done[#done + 1] = { p = lg.p, q = lg.q, x = lg.x, z = lg.z, id = id }
        end
    end
    -- the link, tie first, points at most FIELDLINK_STEP apart
    local Tx, Tz, Ex, Ez = plan.tie.x, plan.tie.z, plan.E.x, plan.E.z
    local n = math.max(1, math.ceil(plan.linkLen / self.FIELDLINK_STEP))
    local pts = {}
    for i = 0, n do
        local t = i / n
        local x, z = Tx + t * (Ex - Tx), Tz + t * (Ez - Tz)
        pts[#pts + 1] = { x = x, z = z, y = groundY(x, z, a.y) }
    end
    local firstId, lastId = nil, nil
    for _, p in ipairs(pts) do
        local w = ADFlyoverRecordWayPoint(p.x, p.y, p.z, lastId ~= nil, true, false, lastId or 0, flags, false)
        lastId = (w ~= nil and w.id) or ADGraphManager:getWayPointsCount()
        firstId = firstId or lastId
    end
    if firstId == nil or lastId == nil then return nil, "could not lay the link" end
    local tie = wp(firstId)
    for _, id in ipairs(ids) do
        local l = wp(id)
        if l ~= nil and tie ~= nil then ADGraphManager:toggleConnectionBetween(l, tie, false, true, false) end
    end
    return wp(lastId), nil
end

--- Lay the farm-road T where the link meets the road: the junction tool's place, as it lays it.
--- Returns true, or false and why. A T whose route check finds a route nobody laid, or a turn that can
--- no longer be driven, counts as failed: it broke something nearby (a junction too close).
function E:fieldLinkLayT(plan)
    self.junctionPreview = { placeMode = true, cx = plan.C.x, cz = plan.C.z, shape = "exact", ok = true }
    local okCall, err = pcall(self.applyJunctionPlace, self)
    local last = self.junctionLastPlace or {}
    if not okCall then return false, tostring(err) end
    if not last.ok then return false, tostring(last.why or "the farm-road T did not fit") end
    if last.kind ~= "T" then return false, "the junction code laid a " .. tostring(last.kind) .. ", not a T" end
    if (last.loose or 0) > 0 then return false, string.format("the T left %d lane end(s) loose", last.loose) end
    if (last.extra or 0) > 0 or (last.missing or 0) > 0 then
        return false, string.format("the T would break routes nearby (%d route(s) nobody laid, %d turn(s) that cannot be driven); a junction is too close", last.extra or 0, last.missing or 0), last
    end
    return true, nil, last
end

-- Throw away everything since `entry` was put on the undo stack (a link that failed half way).
local function rollBack(entry)
    local H = ADEditorHistory
    if entry == nil or H == nil or H.foldOnto == nil or H.undo == nil then return false end
    if not H:foldOnto(entry) then return false end
    if H:undo() == nil then return false end
    if type(H.redoStack) == "table" then table.remove(H.redoStack) end
    return true
end

local function capture(label)
    local H = ADEditorHistory
    if H == nil or H.capture == nil or H.commit == nil then return nil end
    local entry = H:capture(label)
    if entry ~= nil then H:commit(entry) end
    return entry
end

--- Lay a list of plans (one link, or the ticked auto links). Each link is laid whole or not at all: one
--- that fails goes back on its own and the others stay. One undo takes back every link this laid.
--- Returns how many were laid, and why the first one that failed did.
function E:fieldLinkLay(plans, label)
    local first = capture(label or "field link")
    local laid, why, failed = 0, nil, 0
    for i, plan in ipairs(plans) do
        -- worked out again on the network as it is now: the links laid before this one changed it (the
        -- T's tidy takes lane points out, and AutoDrive renumbers the points after a removal)
        if i > 1 then
            local at = self:fieldLinkLoopAt(plan.P.x, plan.P.z, 1)
            local fresh = at and self:fieldLinkPlanAt(at, self:fieldLinkRing(at.a, at.b)) or nil
            if fresh == nil then fresh = { ok = false, why = "the loop is gone from here", P = plan.P } end
            if not fresh.ok then fresh.why = "after the links before it: " .. tostring(fresh.why) end
            plan = fresh
        end
        local mine = (i > 1) and capture(label or "field link") or first
        local E1, w1 = nil, plan.why
        if plan.ok then E1, w1 = self:fieldLinkLayLink(plan) end
        local ok, w2, last = false, w1, nil
        if E1 ~= nil then ok, w2, last = self:fieldLinkLayT(plan) end
        if not ok then
            failed = failed + 1
            why = why or w2
            local back = (E1 ~= nil) and rollBack(mine) or false
            Logging.warning("[FlyoverEditor]: field link %d at %.1f, %.1f not laid%s: %s", i, plan.P.x, plan.P.z,
                (E1 ~= nil) and (back and " (taken back)" or " (COULD NOT BE TAKEN BACK - undo it)") or "", tostring(w2))
            if E1 ~= nil and not back and mine == first then first = nil end
        else
            laid = laid + 1
            Logging.info("[FlyoverEditor]: field link - laid at the loop %.1f, %.1f: loop %.1f m from the near lane, %d deg slant, link %.1f m two-way, Y bends up to %d deg, farm-road T at %.1f, %.1f (%s).",
                plan.P.x, plan.P.z, plan.near, math.floor(plan.slant + 0.5), plan.linkLen, math.floor((plan.bend or 0) + 0.5),
                plan.C.x, plan.C.z, (last and last.routeCard and last.routeCard[1]) or "no route check")
        end
    end
    -- one undo for the lot: everything since the first capture folds onto it; nothing laid, it goes too
    local H = ADEditorHistory
    if first ~= nil and H ~= nil and H.foldOnto ~= nil then
        H:foldOnto(first)
        if laid == 0 and type(H.stack) == "table" and H.stack[#H.stack] == first then table.remove(H.stack) end
    end
    if self.invalidateIdReferences ~= nil then self:invalidateIdReferences() end
    ADGraphManager:markChanges()
    self.fieldLinkResult = { laid = laid, failed = failed, why = why }
    return laid, why
end

-- ---------------------------------------------------------------------------------------------
-- auto: plan the links round one loop

--- Plan links round the loop through `at`. Returns { plans, worst, total, why }.
function E:fieldLinkAutoPlan(at)
    local ring = self:fieldLinkRing(at.a, at.b)
    if ring == nil then return { plans = {}, why = "Auto needs a closed field loop." } end
    -- spots every FIELDLINK_SAMPLE m round the ring, with their distance along it
    local spots, s = {}, 0
    for i = 1, #ring do
        local p, q = ring[i], ring[i % #ring + 1]
        local L = math.sqrt((q.x - p.x) ^ 2 + (q.z - p.z) ^ 2)
        local n = math.max(1, math.floor(L / self.FIELDLINK_SAMPLE))
        for j = 0, n - 1 do
            local t = j / n
            spots[#spots + 1] = { at = { a = p, b = q, t = t, x = p.x + t * (q.x - p.x), z = p.z + t * (q.z - p.z) }, s = s + t * L }
        end
        s = s + L
    end
    local total = s
    for _, sp in ipairs(spots) do sp.plan = self:fieldLinkPlanAt(sp.at, ring, { junc = self.fieldLinkJunc }) end
    -- keep clear of the ends of a stretch that fits
    local edge = math.max(1, math.floor(self.FIELDLINK_EDGE / self.FIELDLINK_SAMPLE + 0.5))
    local function fits(i) return spots[(i - 1) % #spots + 1].plan.ok end
    local cands = {}
    for i, sp in ipairs(spots) do
        if sp.plan.ok and fits(i - edge) and fits(i + edge) then cands[#cands + 1] = sp end
    end
    local function gap(a, b) local d = math.abs(a - b) return math.min(d, total - d) end
    local function worstWith(list)
        if #list == 0 then return math.huge end
        local w = 0
        for _, sp in ipairs(spots) do
            local m = math.huge
            for _, c in ipairs(list) do m = math.min(m, gap(sp.s, c.s)) end
            if m > w then w = m end
        end
        return w
    end
    local function apart(p1, p2)
        local d1x, d1z = p1.dx, p1.dz
        if p1.lane.a == p2.lane.a or p1.lane.b == p2.lane.b or math.abs(d1x * p2.dx + d1z * p2.dz) > 0.95 then
            return math.abs((p2.C.x - p1.C.x) * d1x + (p2.C.z - p1.C.z) * d1z)
        end
        return math.sqrt((p2.C.x - p1.C.x) ^ 2 + (p2.C.z - p1.C.z) ^ 2)
    end
    local chosen = {}
    local cur = math.huge
    for _ = 1, self.FIELDLINK_MAX_AUTO do
        if cur <= self.fieldLinkDrive then break end
        local best, bw = nil, cur
        for _, c in ipairs(cands) do
            local ok = true
            for _, o in ipairs(chosen) do
                if apart(c.plan, o.plan) < self.fieldLinkApart then ok = false break end
            end
            if ok then
                chosen[#chosen + 1] = c
                local w = worstWith(chosen)
                chosen[#chosen] = nil
                if w < bw - 1 then best, bw = c, w end
            end
        end
        if best == nil then break end
        chosen[#chosen + 1] = best
        cur = bw
    end
    table.sort(chosen, function(p, q) return p.s < q.s end)
    local plans = {}
    for _, c in ipairs(chosen) do plans[#plans + 1] = c.plan end
    local why = nil
    if #plans == 0 then why = "No spot on this loop fits a link." end
    return { plans = plans, worst = (#plans > 0) and cur or nil, total = total, why = why, ringKey = ring[1].id }
end

-- ---------------------------------------------------------------------------------------------
-- the tool in the editor: hover, click, card, drawing

local function graphKey()
    local n = 0
    if ADGraphManager.getWayPointsCount ~= nil then n = ADGraphManager:getWayPointsCount() or 0 end
    local H = ADEditorHistory
    local stamp = 0
    if H ~= nil and type(H.stack) == "table" then
        stamp = #H.stack * 100000 + ((type(H.redoStack) == "table") and #H.redoStack or 0)
    end
    return n * 7919 + stamp
end

--- Forget the hover plan and the auto plan (the tool was put away, or the network changed under them).
function E:fieldLinkForget()
    self.fieldLinkHover, self.fieldLinkHoverAt = nil, nil
    self.fieldLinkAuto = nil
end

--- Per frame: the plan for the loop spot under the mouse (one link), kept until the mouse moves.
function E:updateFieldLink(overPanel)
    local key = graphKey()
    if self.fieldLinkKey ~= nil and key ~= self.fieldLinkKey then self:fieldLinkForget() end
    self.fieldLinkKey = key
    if self.fieldLinkMode ~= "one" then return end
    local cx, cz = self.cursorX, self.cursorZ
    if overPanel or cx == nil then return end
    local h = self.fieldLinkHoverAt
    if h ~= nil and (h.x - cx) ^ 2 + (h.z - cz) ^ 2 < 0.25 * 0.25 then return end
    self.fieldLinkHoverAt = { x = cx, z = cz }
    local ok, plan = pcall(self.fieldLinkPlan, self, cx, cz)
    if not ok then
        Logging.error("[FlyoverEditor]: field link - the plan failed: %s", tostring(plan))
        plan = nil
    end
    self.fieldLinkHover = plan
end

--- Left click: lay the link under the mouse (one link), or plan a whole loop (auto).
function E:fieldLinkClick()
    if self.fieldLinkMode == "auto" then
        local cx, cz = self.cursorX, self.cursorZ
        if cx == nil then return end
        local at = self:fieldLinkLoopAt(cx, cz)
        if at == nil then
            self:showWarning("Click a field loop to plan its links.")
            return
        end
        local ok, res = pcall(self.fieldLinkAutoPlan, self, at)
        if not ok then
            Logging.error("[FlyoverEditor]: field link - the auto plan failed: %s", tostring(res))
            self:showWarning("The plan hit an error - see log.txt.")
            return
        end
        for _, p in ipairs(res.plans) do p.ticked = true end
        self.fieldLinkAuto = res
        Logging.info("[FlyoverEditor]: field link auto - loop %.0f m round: %d link(s) planned, longest drive %s (want %d m, %d m apart, %d m from junctions).",
            res.total or 0, #res.plans, res.worst and string.format("%.0f m", res.worst) or "-",
            self.fieldLinkDrive, self.fieldLinkApart, self.fieldLinkJunc)
        if res.why ~= nil then self:showWarning(res.why) end
        return
    end
    local plan = self.fieldLinkHover
    if plan == nil then
        self:showWarning("Hover a field loop: the link shows square across to the road.")
        return
    end
    if not plan.ok then
        self:showWarning(plan.why or "No link fits here.")
        return
    end
    local laid, why = self:fieldLinkLay({ plan })
    if laid == 0 then self:showWarning("The link was not laid: " .. tostring(why)) end
    self:fieldLinkForget()
end

--- Lay the ticked auto links, under one undo.
function E:fieldLinkLayAuto()
    local res = self.fieldLinkAuto
    if res == nil then return end
    local list = {}
    for _, p in ipairs(res.plans) do if p.ticked then list[#list + 1] = p end end
    if #list == 0 then return end
    local laid, why = self:fieldLinkLay(list, "field links")
    if laid == 0 then self:showWarning("The links were not laid: " .. tostring(why))
    elseif laid < #list then self:showWarning(string.format("Laid %d of %d links. Not laid: %s", laid, #list, tostring(why))) end
    self:fieldLinkForget()
end

--- Right-click: drop an auto plan. True when there was one.
function E:fieldLinkStop()
    if self.fieldLinkAuto ~= nil then
        self.fieldLinkAuto = nil
        return true
    end
    return false
end

function E:fieldLinkPending()
    return self.fieldLinkAuto ~= nil
end

-- the longest drive with only the ticked links
local function tickedWorst(self, res)
    local ring = nil
    local list = {}
    for _, p in ipairs(res.plans) do if p.ticked then list[#list + 1] = p end end
    if #list == 0 then return nil end
    ring = self:fieldLinkRing(res.plans[1].at.a, res.plans[1].at.b)
    if ring == nil then return nil end
    -- distance along the ring of each ring point, and of each link
    local s, along = 0, {}
    local index = {}
    for i = 1, #ring do
        along[i] = s
        index[ring[i]] = i
        local q = ring[i % #ring + 1]
        s = s + math.sqrt((q.x - ring[i].x) ^ 2 + (q.z - ring[i].z) ^ 2)
    end
    local total = s
    local at = {}
    for _, p in ipairs(list) do
        local ia, ib = index[p.at.a], index[p.at.b]
        if ia ~= nil then
            local la = math.sqrt((p.at.b.x - p.at.a.x) ^ 2 + (p.at.b.z - p.at.a.z) ^ 2)
            local fwd = (ib == ia % #ring + 1)
            at[#at + 1] = fwd and (along[ia] + p.at.t * la) or (along[ia] - p.at.t * la)
        end
    end
    local worst = 0
    for i = 1, #ring do
        local m = math.huge
        for _, a in ipairs(at) do
            local d = math.abs(along[i] - a) % total
            m = math.min(m, d, total - d)
        end
        worst = math.max(worst, m)
    end
    return worst
end

--- The typed numbers on the card (TypedEntry.getEditableNumbers).
function E:fieldLinkNumbers(fieldEntry)
    local editor = self
    local function changed() editor.fieldLinkAuto, editor.fieldLinkHoverAt = nil, nil end
    local list = {}
    if self.fieldLinkMode == "auto" then
        list[#list + 1] = fieldEntry("longest drive", "m", 0, "fieldLinkDrive", 100, 3000, 50, true, changed)
        list[#list + 1] = fieldEntry("links apart", "m", 0, "fieldLinkApart", 30, 1000, 10, true, changed)
    end
    list[#list + 1] = fieldEntry("from junctions", "m", 0, "fieldLinkJunc", 5, 200, 5, true, changed)
    return list
end

--- The tool card (FlyoverHud builds it from the card kit).
function E:fieldLinkCard(kit)
    local editor = self
    kit.segFlip("mode", "one link", "auto", self.fieldLinkMode == "auto", function()
        editor.fieldLinkMode = (editor.fieldLinkMode == "auto") and "one" or "auto"
        editor:fieldLinkForget()
    end)
    if self.fieldLinkMode == "one" then
        local p = self.fieldLinkHover
        kit.add("cursor", "loop to road", (p and p.near) and string.format("%.1f m", p.near) or "-")
        kit.add("cursor", "loop slant", (p and p.slant) and string.format("%d°", math.floor(p.slant + 0.5)) or "-")
        kit.add("cursor", "link", (p and p.ok) and string.format("%.1f m, two-way", p.linkLen) or "-")
        kit.add("cursor", "Y onto the loop", "even, 45° / 45°")
        kit.numberAfter("from junctions")
        if p ~= nil and not p.ok then
            kit.add("note", p.why or "No link fits here.")
        elseif p ~= nil then
            kit.add("note", "Fits. Click lays it.")
        end
        kit.add("hint", "hover the field loop; click lays the link, its Y and the farm-road T; undo takes all of it back")
    else
        kit.numberAfter("longest drive")
        kit.numberAfter("links apart")
        kit.numberAfter("from junctions")
        local res = self.fieldLinkAuto
        if res == nil then
            kit.add("hint", "click a field loop to plan its links (9 to 50 m from a road)")
        else
            for i, p in ipairs(res.plans) do
                kit.tgl(string.format("link %d: %.0f m to the road", i, p.near), p.ticked, function() p.ticked = not p.ticked end)
            end
            local w = tickedWorst(self, res)
            kit.add("cursor", "longest drive now", w and string.format("%.0f m", w) or "-")
            if w ~= nil and w > self.fieldLinkDrive then
                kit.add("note", string.format("Can't get under %d m here: the loop only comes near a road on part of its way round.", self.fieldLinkDrive))
            end
            if res.why ~= nil then kit.add("note", res.why) end
            local n = 0
            for _, p in ipairs(res.plans) do if p.ticked then n = n + 1 end end
            if n > 0 then
                kit.btn(n == 1 and "lay 1 link" or string.format("lay %d links", n), function() editor:fieldLinkLayAuto() end)
            end
            kit.add("hint", "untick a link to leave it out; right-click drops the plan")
        end
    end
    local r = self.fieldLinkResult
    if r ~= nil and r.laid > 0 then
        kit.add("note", r.laid == 1 and "Laid 1 link. Undo takes it back." or string.format("Laid %d links. Undo takes them all back.", r.laid))
    end
    if r ~= nil and (r.failed or 0) > 0 and r.laid > 0 then
        kit.add("note", string.format("%d not laid: %s", r.failed, tostring(r.why)))
    end
end

-- colours: Okabe-Ito orange for a link that fits, vermilion for one that does not, sky blue for the T's spot
local OK_C, NO_C, T_C = { 0.9, 0.62, 0.0 }, { 0.84, 0.37, 0.0 }, { 0.34, 0.71, 0.91 }

local function yAt(w, fallback) return ((w and w.y) or fallback or 0) + 0.6 end

local function drawPlan(plan, lw, faint)
    if plan == nil or plan.P == nil then return end
    local D = ADDrawingManager
    local y0 = yAt(plan.at and plan.at.a)
    local c = plan.ok and OK_C or NO_C
    local w = faint and lw * 0.6 or lw * 1.4
    D:addSphereTask(plan.P.x, y0, plan.P.z, faint and 1.5 or 2.5, c[1], c[2], c[3], 0.15)
    if plan.ok then
        local ty = y0
        local ly = yAt(plan.lane and plan.lane.a, y0)
        D:addLineTask(plan.legA.x, y0, plan.legA.z, plan.tie.x, ty, plan.tie.z, w, c[1], c[2], c[3])
        D:addLineTask(plan.legB.x, y0, plan.legB.z, plan.tie.x, ty, plan.tie.z, w, c[1], c[2], c[3])
        D:addLineTask(plan.tie.x, ty, plan.tie.z, plan.E.x, ly, plan.E.z, w, c[1], c[2], c[3])
        D:addLineTask(plan.E.x, ly, plan.E.z, plan.C.x, ly, plan.C.z, w * 0.6, c[1], c[2], c[3])
        D:addSphereTask(plan.C.x, ly, plan.C.z, faint and 2 or 3, T_C[1], T_C[2], T_C[3], 0.15)
    elseif plan.mx ~= nil and plan.near ~= nil then
        -- the line it tried, square across, as far as the road it found
        local ly = yAt(plan.lane and plan.lane.a, y0)
        local ex, ez = plan.P.x + plan.mx * plan.near, plan.P.z + plan.mz * plan.near
        D:addLineTask(plan.P.x, y0, plan.P.z, ex, ly, ez, lw * 0.6, c[1], c[2], c[3])
    end
end

function E:drawFieldLink(lw)
    if self.fieldLinkMode == "one" then
        drawPlan(self.fieldLinkHover, lw, false)
    elseif self.fieldLinkAuto ~= nil then
        for _, p in ipairs(self.fieldLinkAuto.plans) do drawPlan(p, lw, not p.ticked) end
    end
end

-- MODSPLIT-free: nothing here is shared with other files.
