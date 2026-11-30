--[[
ADFlyoverHud - the docked panel for the flyover editor.

Replaces the line of text that used to be rendered across the top of the screen. That was hard to
read against the world, gave no indication of which editor was in charge, and could not be clicked -
so every tool and every connection option had to be a key you remembered.

This panel is the primary interface: it states plainly which editor owns the input, lists the tools
with the active one marked, exposes the connection options as persistent toggles rather than
modifier keys held during each click, and carries a "next step" line that changes with what the
current tool is waiting for.

Built from the same primitives as the mod's own HUD - Overlay.new(g_baseUIFilename) with
g_colorBgUVs and a tint - so it needs no new textures and matches the rest of the mod visually.
]]

ADFlyoverHud = {
    -- Normalised screen coordinates, anchored BOTTOM left and grown upward. The top of the screen
    -- is where the game puts its own control hints, and this panel changes height as tools add
    -- their own rows - anchoring at the top meant it grew down into that space, while anchoring at
    -- the bottom keeps it clear and keeps the header in the same place whatever the height.
    posX = 0.012,
    topY = 0.965,
    width = 0.185,
    rowHeight = 0.020,
    padding = 0.005,

    -- Drag by the header. Screen real estate is personal and every HUD mod wants a different
    -- corner, so pinning it is the default rather than the rule.
    dragging = false,
    dragOffsetX = 0,
    dragOffsetY = 0,

    rows = {},
    background = nil,
    borderOverlay = nil,
    headerOverlay = nil,
    rowOverlay = nil
}

-- Height of the floating tool card's header strip - its drag handle (see buildRows and
-- isMouseOverToolCardGrab). Declared here, at the top: both users sit far apart in this file, and a
-- `local` is only visible to code compiled after it.
local placeMenuAround   -- defined with the menu helpers below; the tool card uses it too

--- Layout of a segmented selector row: a small caption line, then its options in one or more lines
--- (up to 3 per line; 4 options make 2 x 2, 5 make 3 + 2). Returns capH, perLine, lines, totalH -
--- totalH includes the trailing gap, so rows stack with the same rhythm as buttons.
local function segLayout(row, ctlH, pad, inline)
    local n = #row.options
    local perLine = n <= 3 and n or (n == 4 and 2 or 3)
    if perLine < 1 then perLine = 1 end
    local lines = math.ceil(n / perLine)
    local capH = inline and 0 or ctlH * 0.75
    local vg = pad * 0.4
    return capH, perLine, lines, capH + lines * ctlH + (lines - 1) * vg + vg
end
local placeCardInOpenSpace   -- likewise, defined below

--- The fallback when nowhere is fully clear: exactly what a single point gets - centred just below the
--- cursor, clear of it, clamped on screen. No cleverness, so it always behaves the same way.
local function belowCursor(w, h, curX, curY)
    curX, curY = curX or g_lastMousePosX or 0.5, curY or g_lastMousePosY or 0.5
    local x = math.max(0, math.min(1 - w, curX - w * 0.5))
    local top = math.max(h, math.min(1, curY - 0.07))
    return x, top
end
local CTX_GRAB_H = 0.022

-- Localization shorthand: an English UI string in, its localized form out (or unchanged when there is
-- no translation, or when the locale module is not loaded). Safe on nil and on already-formatted or
-- dynamic values, which simply pass through - so it can wrap any drawn label or value freely.
local function TR(s)
    if ADFlyoverLocale ~= nil then
        return ADFlyoverLocale.t(s)
    end
    return s
end

--- How wide a piece of text renders, or 0 where the engine cannot say. Wrapped so the callers that
--- only want to know whether something fits do not each have to guard getTextWidth themselves.
function ADFlyoverHud:measure(fontSize, text)
    if text == nil or text == "" or getTextWidth == nil then return 0 end
    local ok, w = pcall(getTextWidth, fontSize, text)
    return (ok and w) or 0
end

--- Fit `text` into `maxW`, and say at what size to draw it. Shrunk first, down to three quarters of
--- the size asked for, because a slightly smaller line that can be read beats a full-size one that
--- cannot; only then cut short, with an ellipsis so it is obvious something was cut rather than the
--- reader being left to wonder what the rest of it said.
---
--- Returns the text unchanged and the size unchanged whenever it already fits, which is almost
--- always - nothing is measured twice for the sake of the one row in fifty that overruns.
function ADFlyoverHud:fitToWidth(text, fontSize, maxW)
    if text == nil or text == "" then return text, fontSize end
    if maxW == nil or maxW <= 0 or getTextWidth == nil then return text, fontSize end
    if self:measure(fontSize, text) <= maxW then return text, fontSize end

    local floorSize = fontSize * 0.75
    local size = fontSize
    for _ = 1, 6 do
        size = size - fontSize * 0.05
        if size <= floorSize then break end
        if self:measure(size, text) <= maxW then return text, size end
    end

    size = floorSize
    local cut = text
    while #cut > 1 and self:measure(size, cut .. "...") > maxW do
        -- Drop one whole UTF-8 character: step back over continuation bytes (0x80-0xBF) to the
        -- byte that starts it, so an accent or a Cyrillic letter is never cut in half.
        local i = #cut
        while i > 1 and string.byte(cut, i) >= 128 and string.byte(cut, i) < 192 do i = i - 1 end
        cut = cut:sub(1, i - 1)
    end
    return cut .. "...", size
end

function ADFlyoverHud:ensureOverlays()
    if self.background == nil then
        self.background = Overlay.new(g_baseUIFilename, 0, 0, 1, 1)
        self.background:setUVs(g_colorBgUVs)
    end
    if self.borderOverlay == nil then
        self.borderOverlay = Overlay.new(g_baseUIFilename, 0, 0, 1, 1)
        self.borderOverlay:setUVs(g_colorBgUVs)
    end
    if self.headerOverlay == nil then
        self.headerOverlay = Overlay.new(g_baseUIFilename, 0, 0, 1, 1)
        self.headerOverlay:setUVs(g_colorBgUVs)
    end
    if self.rowOverlay == nil then
        self.rowOverlay = Overlay.new(g_baseUIFilename, 0, 0, 1, 1)
        self.rowOverlay:setUVs(g_colorBgUVs)
    end
    -- The tool-glyph atlas: our own DXT1 texture, loaded once. If it cannot be loaded (or the UV
    -- API differs), the toolbar simply stays label-only - the icons are an enhancement, not load-
    -- bearing. iconTried stops it retrying a failed load every frame.
    if self.iconOverlay == nil and not self.iconTried then
        self.iconTried = true
        local dir = ADFlyoverPrelude ~= nil and ADFlyoverPrelude.MOD_DIRECTORY or nil
        if dir ~= nil and Overlay ~= nil then
            local ok, ov = pcall(function()
                return Overlay.new(Utils.getFilename("textures/tool_icons.dds", dir), 0, 0, 1, 1)
            end)
            if ok and ov ~= nil then
                self.iconOverlay = ov
            else
                Logging.warning("[ADFlyoverHud]: could not load textures/tool_icons.dds; the toolbar stays label-only.")
            end
        end
    end
end

--- Draw one tool glyph from the atlas: row-major in an ICON_GRID x ICON_GRID grid of 128px cells
--- (tools/make_tool_icons.py; 8x8 on 1024 px since 1.0.3.0), tinted to the button. Guarded so an
--- unexpected UV/render API drops to label-only rather than erroring.
local ICON_GRID, ICON_ATLAS = 8, 1024
function ADFlyoverHud:renderIcon(cell, x, y, w, h, r, g, b, a)
    if self.iconOverlay == nil or GuiUtils == nil then
        return
    end
    local col, row = cell % ICON_GRID, math.floor(cell / ICON_GRID)
    local ok = pcall(function()
        self.iconOverlay:setUVs(GuiUtils.getUVs({ col * 128, row * 128, 128, 128 }, { ICON_ATLAS, ICON_ATLAS }))
        self.iconOverlay:setColor(r, g, b, a)
        self.iconOverlay:setPosition(x, y)
        self.iconOverlay:setDimension(w, h)
        self.iconOverlay:render()
    end)
    if not ok then
        self.iconOverlay = nil
    end
end

local function drawQuad(ov, x, y, w, h, r, g, b, a)
    ov:setPosition(x, y)
    ov:setDimension(w, h)
    ov:setColor(r, g, b, a)
    ov:render()
end

-- =============================================================================================
-- THE DRAW-ORDER RULE (every panel the HUD draws follows it - read before adding a panel)
--
-- The game draws ALL text in a pass after ALL overlay quads. A panel's background therefore covers
-- the quads of a panel drawn before it, but never its text: that is how the Smooth card's rows
-- printed straight through the help page (build 720). Draw order alone cannot fix it.
--
-- So every panel has a fixed LAYER, bottom to top:
--   1 corner panel   2 tool card   3 help page   4 Select popup   5 test card   6 warning box
-- (The settings dialog and the manual are modal: they draw ALONE - see draw() - and never mix.)
--   * A panel is drawn after every panel below it, quads included, so its background covers theirs.
--   * Each panel says its rect with hudCover(layer, ...). Text is held until the end of the frame and
--     a line from a lower layer is DROPPED where any higher panel's rect touches it.
--   * Every click row carries its layer; a panel puts one blocker row over its whole rect. A click,
--     wheel notch or drag goes to the TOP panel at that spot (isMouseOver / topLayerAt), never to a
--     panel underneath, and never through to the world.
-- A new panel: pick its layer, call hudLayer(n) before drawing it, hudCover(n, rect) once its rect
-- is known, and add a blocker row (blocker = true). That is all.
-- =============================================================================================
local HUDTEXT = { on = false, layer = 0, items = {}, covers = {} }

local function hudLayer(n) HUDTEXT.layer = n end
local function hudCover(n, x, y, w, h)
    if x == nil or w == nil or w <= 0 then return end
    HUDTEXT.covers[#HUDTEXT.covers + 1] = { n, x, y, w, h }
end

local function label(x, y, size, text, r, g, b, a, align)
    if HUDTEXT.on then
        local q = HUDTEXT.items
        q[#q + 1] = { x, y, size, text, r, g, b, a, align, HUDTEXT.layer }
        return
    end
    setTextAlignment(align or RenderText.ALIGN_LEFT)
    setTextBold(false)
    setTextColor(r, g, b, a)
    renderText(x, y, size, text)
    setTextAlignment(RenderText.ALIGN_LEFT)
    setTextColor(1, 1, 1, 1)
end

-- Draw the held text, dropping each line a higher panel covers. Called once, at the end of draw().
local function hudFlushText()
    HUDTEXT.on = false
    local covers = HUDTEXT.covers
    setTextBold(false)
    for _, it in ipairs(HUDTEXT.items) do
        local x, y, size, text, layer = it[1], it[2], it[3], it[4], it[10]
        local hidden = false
        if #covers > 0 and text ~= nil and text ~= "" then
            local tw = getTextWidth ~= nil and getTextWidth(size, tostring(text)) or #tostring(text) * size * 0.5
            local x0 = x
            if it[9] == RenderText.ALIGN_CENTER then x0 = x - tw * 0.5
            elseif it[9] == RenderText.ALIGN_RIGHT then x0 = x - tw end
            local x1, y0, y1 = x0 + tw, y - size * 0.25, y + size
            for _, c in ipairs(covers) do
                if c[1] > layer and x1 > c[2] and x0 < c[2] + c[4] and y1 > c[3] and y0 < c[3] + c[5] then
                    hidden = true
                    break
                end
            end
        end
        if not hidden then
            label(x, y, size, text, it[5], it[6], it[7], it[8], it[9])
        end
    end
    HUDTEXT.items, HUDTEXT.covers, HUDTEXT.layer = {}, {}, 0
end

-- Fill a quad in a theme role's colour. Alpha stays per-call because the same role is drawn at
-- different opacities in different places (a near-opaque panel, a lighter row plate).
local function fillRole(ov, x, y, w, h, role, a)
    local r, g, b = ADFlyoverTheme:rgb(role)
    drawQuad(ov, x, y, w, h, r, g, b, a or 1)
end

-- Draw text in a theme role's colour.
local function labelRole(x, y, size, text, role, a, align)
    local r, g, b = ADFlyoverTheme:rgb(role)
    label(x, y, size, text, r, g, b, a or 1, align)
end

-- A FULLY opaque fill. The base UI overlay is not quite opaque even at alpha 1, so a single fill lets
-- bright text on a panel underneath bleed through a dark modal. Stacking a few passes builds it solid.
-- Used for the backgrounds of the overlay panels (help, settings dialog, manual) that sit over others.
local function fillRoleSolid(ov, x, y, w, h, role)
    local r, g, b = ADFlyoverTheme:rgb(role)
    for _ = 1, 3 do
        drawQuad(ov, x, y, w, h, r, g, b, 1)
    end
end

-- ---------------------------------------------------------------------------------------------
-- The settings dialog draws in its OWN fixed palette, not the theme's - so it stays readable even
-- when a custom theme has made the editor panel itself unreadable, which is the whole reason it
-- exists. Authored in sRGB and linearised the same way the theme is, since setColor takes linear.
-- ---------------------------------------------------------------------------------------------
local function s2l(v)
    if v <= 0.04045 then return v / 12.92 end
    return ((v + 0.055) / 1.055) ^ 2.4
end
local DLG = {
    backdrop = { 0, 0, 0 },
    bg       = { 0.10, 0.11, 0.14 },
    border   = { 0.34, 0.40, 0.50 },
    header   = { 0.17, 0.21, 0.29 },
    text     = { 0.93, 0.95, 0.98 },
    muted    = { 0.62, 0.66, 0.72 },
    value    = { 0.70, 0.82, 1.00 },
    accent   = { 0.26, 0.53, 0.90 },
    accentTx = { 1, 1, 1 },
    field    = { 0.14, 0.16, 0.21 },
    step     = { 0.22, 0.26, 0.33 },
}
local function fillC(ov, x, y, w, h, c, a)
    drawQuad(ov, x, y, w, h, s2l(c[1]), s2l(c[2]), s2l(c[3]), a or 1)
end
local function labelC(x, y, size, text, c, a, align)
    label(x, y, size, text, s2l(c[1]), s2l(c[2]), s2l(c[3]), a or 1, align)
end

--- Render one adjustable numeric field as "label ........ value (-)(+)" and register the two stepper
--- buttons as their own clickable rows, so a click on either nudges row.stepAction while a click on
--- the value still types (row.action). The buttons sit at the right; the value is right-aligned just
--- left of them. The buttons overlap the field's full-width box, so isMouseOver scans back-to-front:
--- the buttons are appended after the field and therefore win the click that lands on them.
---
--- How wide a piece of text renders, or 0 where the engine cannot say. Wrapped so the callers that
--- only want to know whether something fits do not each have to guard getTextWidth themselves.
function ADFlyoverHud:measure(fontSize, text)
    if text == nil or text == "" or getTextWidth == nil then return 0 end
    local ok, w = pcall(getTextWidth, fontSize, text)
    return (ok and w) or 0
end

--- Fit `text` into `maxW`, and say at what size to draw it. Shrunk first, down to three quarters of
--- the size asked for, because a slightly smaller line that can be read beats a full-size one that
--- cannot; only then cut short, with an ellipsis so it is obvious something was cut rather than the
--- reader being left to wonder what the rest of it said.
---
--- Returns the text unchanged and the size unchanged whenever it already fits, which is almost
--- always - nothing is measured twice for the sake of the one row in fifty that overruns.
function ADFlyoverHud:fitToWidth(text, fontSize, maxW)
    if text == nil or text == "" then return text, fontSize end
    if maxW == nil or maxW <= 0 or getTextWidth == nil then return text, fontSize end
    if self:measure(fontSize, text) <= maxW then return text, fontSize end

    local floorSize = fontSize * 0.75
    local size = fontSize
    for _ = 1, 6 do
        size = size - fontSize * 0.05
        if size <= floorSize then break end
        if self:measure(size, text) <= maxW then return text, size end
    end

    size = floorSize
    local cut = text
    while #cut > 1 and self:measure(size, cut .. "...") > maxW do
        -- Drop one whole UTF-8 character: step back over continuation bytes (0x80-0xBF) to the
        -- byte that starts it, so an accent or a Cyrillic letter is never cut in half.
        local i = #cut
        while i > 1 and string.byte(cut, i) >= 128 and string.byte(cut, i) < 192 do i = i - 1 end
        cut = cut:sub(1, i - 1)
    end
    return cut .. "...", size
end

--- Appends to self.rows, so the caller's render loop MUST freeze its length first (numeric for over
--- a frozen count), or it will walk into the buttons it just added.
function ADFlyoverHud:drawNumberField(row, x, y, w, h, fontSize, mx, my, labelRoleName, valueRoleName)
    local pad = self.padding
    -- Plated like every other control on a card, so a number field reads as part of the same kit.
    fillRole(self.borderOverlay, x - 0.0016, y - 0.0016, w + 0.0032, h + 0.0032, "toolBorder", 0.9)
    fillRole(self.rowOverlay, x, y, w, h, "toolBg", 0.95)
    local aspect = g_screenAspectRatio or (16 / 9)
    local bh = h * 0.80
    local by = y + (h - bh) * 0.5
    local bw = math.max(bh / aspect, 0.011)   -- pixel-square, but never too narrow to click
    local plusX  = x + w - pad - bw
    local minusX = plusX - bw - pad * 0.6
    local textY = y + (h - fontSize) * 0.5

    labelRole(x + pad * 2, textY, fontSize, row.text, labelRoleName or "bodyText")

    local be = 0.0014
    local function button(bx, glyph, dir)
        local hovered = mx ~= nil and mx >= bx and mx <= bx + bw and my >= by and my <= by + bh
        fillRole(self.borderOverlay, bx - be, by - be, bw + be * 2, bh + be * 2, "stepperBorder", 0.7)
        fillRole(self.rowOverlay, bx, by, bw, bh, hovered and "hoverBg" or "stepperBg", 0.98)
        labelRole(bx + bw * 0.5, textY, fontSize, glyph, "stepperText", hovered and 1 or 0.85,
            RenderText.ALIGN_CENTER)
        table.insert(self.rows, { x = bx, y = by, w = bw, h = bh,
            action = function() if row.stepAction ~= nil then row.stepAction(dir) end end })
    end
    button(minusX, "-", -1)
    button(plusX, "+", 1)

    labelRole(minusX - pad * 0.8, textY, fontSize, row.value or "-", valueRoleName or "valueText", 1,
        RenderText.ALIGN_RIGHT)
end

--- Rebuild the row list for the current editor state. Rows are rebuilt every frame rather than
--- cached because almost all of them change with the tool, the selection or the pending action -
--- caching would mean invalidating on nearly every event anyway.
function ADFlyoverHud:buildRows(editor)
    local rows = {}

    local function add(kind, text, value, active, action)
        -- Labels and option values are localized here, at the one place every panel row is built.
        -- Dynamic values (numbers, hex, key caps, the field readout) are not translation keys, so they
        -- pass through TR unchanged; only the fixed UI chrome actually maps to another language.
        table.insert(rows, { kind = kind, text = TR(text), value = TR(value), active = active, action = action })
    end
    -- A read-only numeric field the mouse wheel drives, now also carrying - / + steppers and per-field
    -- wheel: stepAction nudges the ACTIVE tool's setting (there is one such field per tool), which is
    -- exactly what applyWheelToActiveTool changes. The HUD renders the steppers and routes the wheel.
    local function addWheelNumber(text, value)
        add("toggle", text, value)
        rows[#rows].stepAction = function(dir) editor:applyWheelToActiveTool(dir) end
    end

    -- The card control kit. Every tool card is built from these four, in the popup's plated style:
    --   tgl  - toggle button (yes/no, lit in the accent colour when on; two per row)
    --   seg  - segmented selector (a named choice: options side by side, one active)
    --   btn  - action button
    --   number - typed / steppable number field (see numberRow below)
    local function tgl(text, on, action, disabled)
        rows[#rows + 1] = { kind = "tgl", text = TR(text), active = (on and not disabled) and true or false,
            action = (not disabled) and action or nil, disabled = disabled }
    end
    local function btn(text, action, isDanger)
        rows[#rows + 1] = { kind = "btn", text = TR(text), action = action, danger = isDanger }
    end
    -- options: array of { label, active, action, dull }
    local function seg(caption, options, disabled)
        for _, o in ipairs(options) do
            o.label = TR(o.label)
            if disabled then
                o.dull, o.action, o.active = true, nil, false   -- greyed rows show nothing lit
            end
        end
        rows[#rows + 1] = { kind = "seg", text = TR(caption), options = options, disabled = disabled }
    end
    -- A cycling enum as a segmented selector. names[i] is option i; `cycle` advances to the next one,
    -- so picking option i just cycles until it is reached (the editor's cycle functions stay the one
    -- place that knows how to change the value).
    local function segCycle(caption, names, labelOf, current, cycle, disabled)
        local n = #names
        local opts = {}
        for i = 1, n do
            opts[i] = { label = labelOf and labelOf(i) or names[i], active = (i == current),
                action = function()
                    for _ = 1, (i - current) % n do cycle() end
                end }
        end
        seg(caption, opts, disabled)
    end
    -- A two-way flip as a segmented selector: `isB` is whether the second option is current.
    -- The selection-type row: an INDICATOR while auto (lights whatever the last click gesture picked) and
    -- a FILTER once the player clicks a type on purpose (that type is locked, the others dulled and the
    -- other gestures ignored). Clicking the lit, locked type unlocks it again.
    local function pickSeg(types)
        local filter = editor.pickFilter
        local opts = {}
        for i, t in ipairs(types) do
            opts[i] = { label = t == "set" and "selection" or t,
                active = (filter == t) or (filter == nil and editor:pickIsActive() and editor.pickKind == t),
                dull = filter ~= nil and filter ~= t,
                action = function()
                    -- Not `filter == t and nil or t`: in Lua that always yields t, so the lit type could
                    -- never be unlocked.
                    if filter == t then
                        editor:setPickFilter(nil)
                    else
                        editor:setPickFilter(t)
                    end
                end }
        end
        seg("picks", opts)
    end
    local function segFlip(caption, labelA, labelB, isB, flip, disabled)
        isB = isB and true or false
        seg(caption, {
            { label = labelA, active = not isB, action = function() if isB then flip() end end },
            { label = labelB, active = isB, action = function() if not isB then flip() end end },
        }, disabled)
    end

    add("header", "FLYOVER EDITOR")
    -- Build number, dim, right after the title - so a screenshot in a bug report always says which
    -- version it is. Short P.BUILD, not the full stale-warning string.
    rows[#rows].build = "v" .. ((ADFlyoverPrelude ~= nil and ADFlyoverPrelude.BUILD) or "?")
    -- A gear at the header's right edge opens the standalone settings dialog. (Esc still exits.)
    rows[#rows].gear = true
    add("note", "Standard AutoDrive editing suspended")
    if editor.cardHidden and editor.tool ~= editor.TOOL.NONE then
        add("note", "tool card hidden - press H or the button to show")
    end
    -- What the cursor is over. Field numbers are how fields are referred to when working on them,
    -- and in flyover mode there is no vehicle sitting in one to tell you which is which.
    add("cursor", "under cursor", editor.fieldLabel or "-")
    add("gap")

    -- Tools grouped by job. Grouping and display order are cosmetic: the number key and the setTool
    -- id are the tool's enum value, so regrouping never changes which key drives which tool. Select
    -- is TOOL.NONE - the state that puts every tool away.
    local T = editor.TOOL
    local GROUPS = {
        { "MODE", { T.NONE } },
        { "CREATE", { T.DRAW, T.SPLINE, T.FIELDLOOP, T.PARALLEL, T.SIDING, T.ROADRUNS } },
        { "SHAPE", { T.MOVE, T.SMOOTH, T.STRAIGHTEN, T.DIVIDE, T.GROUND } },
        -- the junction tool is a beta (settings dialog: BETA - junction tool); off, it has no button
        -- the field link tool lays the junction tool's farm-road T, so it comes and goes with it (2026-11-15)
        { "CONNECT", ADFlyoverSettings.get("junctionBeta") and { T.CONVERT, T.MERGE, T.JUNCTION, T.FIELDLINK } or { T.CONVERT, T.MERGE } },
        { "UTILITY", { T.NAME, T.DELETE } },
    }
    -- Atlas cell per tool (row-major in tool_icons.dds, see renderIcon), independent of grouping/order.
    local ICON_CELL = {
        [T.NONE] = 0, [T.DRAW] = 1, [T.SPLINE] = 2, [T.FIELDLOOP] = 3,
        [T.PARALLEL] = 4, [T.SIDING] = 5, [T.MOVE] = 6, [T.SMOOTH] = 7,
        [T.STRAIGHTEN] = 8, [T.DIVIDE] = 9, [T.CONVERT] = 10, [T.MERGE] = 11,
        [T.NAME] = 12, [T.DELETE] = 13, [T.GROUND] = 14, [T.ROADRUNS] = 16, [T.JUNCTION] = 17, [T.FIELDLINK] = 18,
    }
    for _, grp in ipairs(GROUPS) do
        add("section", grp[1])
        for _, id in ipairs(grp[2]) do
            local name = (id == T.NONE) and "select" or editor.TOOL_NAMES[id]
            if id == T.JUNCTION then name = "junction BETA" end
            if id == T.FIELDLINK then name = "field link BETA" end
            add("tool", name, editor:toolKeyLabel(id), editor.tool == id, function() editor:setTool(id) end)
            rows[#rows].iconCell = ICON_CELL[id]
        end
    end

    add("gap")
    add("section", "ACTIONS")
    add("action", "undo", "Q", ADEditorHistory:canUndo(), function()
        if ADEditorHistory:undo() ~= nil then
            editor:invalidateIdReferences()
        end
    end)
    add("action", "redo", "E", ADEditorHistory:canRedo(), function()
        if ADEditorHistory:redo() ~= nil then
            editor:invalidateIdReferences()
        end
    end)
    add("action", "settings", editor.settingsOpen and "open" or "", true,
        function() editor:toggleSettings() end)
    -- Hide/show the floating tool card - the panel-button half of it (the H key does the same). Only
    -- offered when a tool is up, since Select mode has no card to hide.
    if editor.tool ~= editor.TOOL.NONE then
        add("action", editor.cardHidden and "show tool card" or "hide tool card", "H", true,
            function() editor:toggleCard() end)
    end

    -- The look-and-feel controls. Kept in the fixed corner block (above the status line) rather than
    -- the floating card so they stay put while you audition scales and colours, which all apply live.
    if editor.settingsOpen then
        add("gap")
        add("section", "SETTINGS")

        local scaleEntry = {
            label = "ui scale", unit = "x",
            get = function() return ADFlyoverTheme.scale end,
            apply = function(v) return editor:applyThemeScale(v) end,
            step = function(d) editor:stepThemeScale(d) end,
        }
        local scaleEditing = editor.editing ~= nil and editor.editing.label == "ui scale"
        local scaleShown = scaleEditing and (editor.editing.buffer .. "_")
            or string.format("%.2f x", ADFlyoverTheme.scale)
        add("number", "ui scale", scaleShown, scaleEditing, function() editor:beginEditNumber(scaleEntry) end)
        rows[#rows].stepAction = function(d) editor:stepThemeScale(d) end

        add("toggle", "theme", ADFlyoverTheme.PRESET_NAMES[ADFlyoverTheme.preset] or ADFlyoverTheme.preset,
            false, function() editor:cycleThemePreset(1) end)
        rows[#rows].stepAction = function(d) editor:cycleThemePreset(d) end

        add("toggle", "accent", ADFlyoverTheme:accentName(), false, function() editor:cycleThemeAccent(1) end)
        rows[#rows].stepAction = function(d) editor:cycleThemeAccent(d) end

        add("action", "reset to default", "", true, function() editor:resetTheme() end)
        add("action", "more settings...", "", true, function() editor:openSettingsDialog() end)
        add("note", "click / scroll / +- to change - saved automatically")
    end

    add("gap")
    add("status", string.format(TR("selected %d   undo %d   placed %d"),
        editor.selectionCount, ADEditorHistory:depth(), editor.placedCount))

    -- The per-tool context (below) becomes the floating tool card, and only exists while a tool is
    -- active, no point/span/run menu is up (an armed tool's menu state does not count), and it has not been hidden
    -- with middle-click. In Select mode the point/span/run menus stand in for it, so there is no card.
    -- The card also auto-hides while a point is being dragged (editor.dragId): it is only ever in the
    -- way during a move, and this takes it away for exactly that gesture, then brings it straight back
    -- on release - no key or button needed for the common case.
    --
    -- Reported live (2026-09-22, field loop): the manual/help popup and settings dialog draw over
    -- the screen but the tool card kept drawing too, visibly overlapping it - manualOpen/dialogOpen
    -- were missing from this guard even though the popups themselves already exclude each other
    -- (see manualOpen = false at line ~9700, "the two modals are mutually exclusive").
    local armedMenu = editor.ctxMenu ~= nil and editor.ctxMenu.kind == "armed"
    if editor.tool ~= editor.TOOL.NONE and (editor.ctxMenu == nil or armedMenu) and not editor.cardHidden
        and editor.dragId == nil and not editor.manualOpen and not editor.dialogOpen then
    -- Everything from here down changes height with the tool, so it all lives BELOW the rows that
    -- do not. The tool buttons, undo/redo and the status line keep a fixed position on screen no
    -- matter what is selected, which is what makes them clickable without looking - a button that
    -- moves when the panel above it grows is a button you have to re-find every time. The per-tool
    -- controls are the things that are meant to come and go, so they are the ones that shift.

    -- Only for the tools that actually CREATE connections. Showing it everywhere put 'direction:
    -- two-way' next to the convert tool's own 'make it: two-way', two controls reading the same
    -- but meaning different things - one describing connections not yet made, the other about to
    -- rewrite the ones already there.
    local makesConnections = editor.tool == editor.TOOL.DRAW
        or editor.tool == editor.TOOL.SPLINE

    -- Typed numbers for whatever the current tool exposes, placed next to the control they belong to
    -- (numberAfter) or, for anything not claimed, after the tool's own controls (remainingNumbers).
    local numbers = editor:getEditableNumbers()
    local numberUsed = {}
    local function numberRow(entry)
        local editing = editor.editing ~= nil and editor.editing.label == entry.label
        local shown
        if editing then
            shown = editor.editing.buffer .. "_"
        else
            local v = entry.get()
            shown = type(v) == "number"
                and string.format("%." .. tostring(entry.decimals or 2) .. "f %s", v, entry.unit or ""):gsub(" $", "")
                or "-"
        end
        add("number", entry.label, shown, editing, function() editor:beginEditNumber(entry) end)
        if entry.step ~= nil then
            rows[#rows].stepAction = function(dir) entry.step(dir) end
            rows[#rows].wheelReach = entry.wheelReach
        end
    end
    local function numberAfter(label)
        for _, e in ipairs(numbers) do
            if e.label == label and not numberUsed[e] then
                numberUsed[e] = true
                numberRow(e)
            end
        end
    end
    local function remainingNumbers()
        for _, e in ipairs(numbers) do
            if not numberUsed[e] then
                numberUsed[e] = true
                numberRow(e)
            end
        end
    end

    if makesConnections then
        add("gap")
        add("section", "NEW CONNECTIONS")
        segCycle("traffic", editor.CONNECTION_NAMES, nil, editor.connectionMode,
            function() editor:cycleConnectionMode() end)
        -- "reverse" is AutoDrive's reverse road: a one-way link vehicles drive in reverse gear (backing up
        -- to a shed or an unloader). It is NOT a way to flip a one-way's direction.
        add("hint", "reverse-way = a road vehicles back along")
        segFlip("priority", "primary", "secondary", editor.subPrio, function() editor:togglePriority() end)
    end

    add("gap")
    add("section", "THIS TOOL")
    if armedMenu then
        add("note", "right-click applies - Esc goes back")
    end

    if editor.tool == editor.TOOL.PARALLEL or editor.tool == editor.TOOL.SIDING then
        -- One-way track: the sides are left | right OF THE RUN (its direction of travel), which does not
        -- change with the camera. Two-way track: no direction of travel, so the sides are named by where
        -- they lie on SCREEN - left | right for a track running up and down the screen, up | down for one
        -- running across it - and follow the camera. If the screen position cannot be worked out, a
        -- two-way track falls back to picked | other side.
        local plusWord, minusWord
        if editor.sideTwoWay then
            plusWord, minusWord = editor:screenSideLabels()
        end
        if plusWord ~= nil then
            local vertical = plusWord == "left" or plusWord == "right"
            local first, second = vertical and "left" or "up", vertical and "right" or "down"
            local signFirst = (plusWord == first) and 1 or -1
            local cur = (editor.offsetSide or 1)
            seg("side", {
                { label = first, active = cur == signFirst,
                    action = function() if cur ~= signFirst then editor:flipOffsetSide() end end },
                { label = second, active = cur ~= signFirst,
                    action = function() if cur == signFirst then editor:flipOffsetSide() end end },
            })
        elseif editor.sideTwoWay then
            -- Two-way, and the screen position cannot be worked out: name the sides by what was done.
            segFlip("side", "picked side", "other side", (editor.offsetSide or 1) ~= (editor.offsetSidePicked or 1),
                function() editor:flipOffsetSide() end)
        else
            segFlip("side", "left", "right", (editor.offsetSide or 1) >= 0, function() editor:flipOffsetSide() end)
        end
    end

    if editor:toolTakesSpanScope() then
        segCycle("covers", editor.OFFSET_SCOPE_NAMES, nil, editor.offsetScope, function() editor:cycleOffsetScope() end)
    end
    if editor.tool == editor.TOOL.PARALLEL then
        -- Which way the new track runs beside a one-way road. Two-way roads are unaffected.
        segCycle("flow", editor.PARALLEL_FLOW_NAMES, nil, editor.parallelFlow, function() editor:cycleParallelFlow() end,
            editor.offsetToId ~= nil and editor.sideTwoWay)
        add("hint", "(only matters beside a one-way track)")
    end
    if editor:toolUsesSpanPick() then
        -- The same few short lines on every span tool's card: how to pick, then how to change the pick
        -- (spanPickClick: later clicks carry the end set last; clicking the other end picks that one up).
        -- A locked "run" pick takes the whole run in one click, so the span lines are left off then.
        if editor.tool == editor.TOOL.GROUND then
            -- Ground needs no path, so it also takes any selection, connected or not.
            pickSeg({ "span", "run", "set" })
        else
            pickSeg({ "span", "run" })
        end
        -- Armed from a Select popup, a click off the popup cancels it: none of these clicks apply there.
        if not armedMenu then
            if editor.pickFilter == nil then
                add("hint", "2 clicks = span, double-click = run")
            end
            if editor.pickFilter ~= "run" then
                add("hint", "more clicks move the last end set")
                add("hint", "click other end, then its new spot")
            end
            if editor.tool == editor.TOOL.GROUND and editor.pickFilter == nil then
                add("hint", "or select points (box, Ctrl-click)")
            end
        end
    end

    if editor.tool == editor.TOOL.MOVE then
        -- One flow, top to bottom: what you pick, the on/off options as a compact grid of toggles, the
        -- numbers of whichever options are on (right under the grid), then the two choices. No
        -- one-control sections - a heading over a single button read as disjointed.
        -- Indicator + filter, like every span tool: click = point, second click = span, double-click = run;
        -- click a type to lock it (the others dull), click it again to unlock.
        pickSeg({ "point", "span", "run" })
        if editor.pickFilter == nil then
            add("hint", "click = point, 2nd click = span, double-click = run")
        end

        -- What a drag does: MOVE the pick, or OFFSET it sideways (a run or span only). A mode, not an option,
        -- because it changes what the other options mean.
        local chainPick = editor.moveSpanIds ~= nil or editor.pickFilter == "run" or editor.pickFilter == "span"
            or editor.moveOffsetChainIds ~= nil
        local offsetting = chainPick and (editor.moveOffsetOn or editor.moveOffsetChainIds ~= nil)
        seg("action", {
            { label = "move", active = not offsetting,
                action = function() if editor.moveOffsetOn then editor:toggleMoveOffset() end end },
            { label = "offset", active = offsetting, dull = not chainPick,
                action = function() if chainPick and not editor.moveOffsetOn then editor:toggleMoveOffset() end end },
        })
        if not chainPick then
            add("hint", "offset needs a picked run or span")
        end

        add("gap")
        add("section", "OPTIONS")
        -- Greyed where a combination does not apply: offset replaces the along-track follow (so falloff
        -- and auto-hookup do nothing there), and a tapered offset stays joined to its track, so it cannot
        -- also be disconnected.
        if offsetting then
            tgl("offset falloff", editor.moveOffsetFalloffOn, function() editor:toggleMoveOffsetFalloff() end,
                editor.moveBreakOn)
            tgl("copy (b)", editor.moveCopyOn, function() editor:toggleMoveCopy() end)
            tgl("disconnect", editor.moveBreakOn, function() editor:toggleMoveBreak() end,
                editor.moveOffsetFalloffOn or editor:moveTargetHasOutsideLinks() == false)
            tgl("falloff", editor.moveFalloffOn, nil, true)
        else
            -- A selection moves rigidly (no falloff); falloff and disconnect exclude each other.
            -- A selection that is one connected run counts as a span (falloff tapers to its ends); only a
            -- scattered selection is forced rigid.
            local hasSelection = editor.selectionCount > 0 and editor:selectionChain() == nil
            tgl("falloff", editor.moveFalloffOn, function() editor:toggleMoveFalloff() end,
                hasSelection or editor.moveBreakOn)
            tgl("auto-hookup", editor.moveAutoHookupOn, function() editor:toggleMoveAutoHookup() end)
            tgl("copy (b)", editor.moveCopyOn, function() editor:toggleMoveCopy() end)
            tgl("disconnect", editor.moveBreakOn, function() editor:toggleMoveBreak() end,
                (editor.moveFalloffOn and not hasSelection) or editor:moveTargetHasOutsideLinks() == false)
            if hasSelection then
                add("hint", "a scattered selection moves rigidly - no falloff")
            elseif editor.selectionCount > 0 then
                add("hint", "selection is one run - falloff tapers to its ends")
            end
        end
        if offsetting then
            numberAfter("sideways offset")
            numberAfter("offset falloff")
        else
            numberAfter("falloff along track")
            numberAfter("hookup distance")
            numberAfter("hookup divergence")
        end

        add("gap")
        segFlip("rotate pivot", "click point", "centroid", editor.moveRotatePivotMode ~= "click",
            function() editor:cycleMoveRotatePivot() end)
        segFlip("snap to", "terrain", "surface", not editor.snapToTerrain, function() editor:toggleSnapToTerrain() end)
    elseif editor.tool == editor.TOOL.DRAW or editor.tool == editor.TOOL.MERGE then
        segFlip("snap to", "terrain", "surface", not editor.snapToTerrain, function() editor:toggleSnapToTerrain() end)
    end

    if editor.tool == editor.TOOL.SPLINE then
        segFlip("curve by", "multi-point", "AutoDrive", not editor:splineIsMultiPoint(), function() editor:toggleSplineMode() end)
    end
    if editor.tool == editor.TOOL.SPLINE and editor:splineIsMultiPoint() then
        segFlip("action", "new", "edit placed", editor.splineEditMode == true, function() editor:toggleSplineEditMode() end)
        if editor.splineEdit ~= nil then
            add("cursor", "editing", string.format("%d waypoints, %d points", #editor.splineEdit.ids, #(editor.splinePoints or {})))
        end
        numberAfter("spacing")
        local pts = editor.splinePoints or {}
        -- The flips only mean something on an end that is joined to a road; on a free end the curve
        -- picks its own heading, so they grey out there.
        local startJoined = pts[1] ~= nil and pts[1].wpId ~= nil
        local endJoined = #pts >= 2 and pts[#pts].wpId ~= nil
        segFlip("start heading", "auto", "flipped", editor.splineFlipStartTangent,
            function() editor:toggleSplineStartTangent() end, not startJoined)
        segFlip("end heading", "auto", "flipped", editor.splineFlipEndTangent,
            function() editor:toggleSplineEndTangent() end, not endJoined)
        if #pts > 0 then
            local laid = editor.splineLaid
            add("cursor", "points", tostring(#pts))
            if laid ~= nil then
                add("cursor", "waypoints", string.format("%d, %.0f m", #laid, editor.splineLength or 0))
            end
        end
    elseif editor.tool == editor.TOOL.SPLINE then
        -- Read-only: the wheel drives this while a preview is up, and the mod clamps it to
        -- 0.49-3.5. Showing the live value beats a list of preset steps.
        local c = AutoDrive.splineInterpolationUserCurvature
        add("cursor", "curvature (wheel)", type(c) == "number" and string.format("%.2f", c) or "-")
        -- Two different things: 'endpoints' changes which end the curve is computed from, so it
        -- reshapes it; 'direction' under NEW CONNECTIONS flips which way traffic runs along it
        -- without touching the shape.
        segFlip("spline direction", "as clicked", "reversed", editor.splineSwapEnds, function() editor:toggleSplineEnds() end)
        add("hint", "reversed builds the curve from the far end")
        -- Which way the curve lies against the track where it arrives. On a two-way track the
        -- automatic choice is a guess between two equally valid tangents.
        segFlip("end tangent", "auto", "flipped", editor.splineFlipEndTangent, function() editor:toggleSplineEndTangent() end)
        segFlip("start tangent", "auto", "flipped", editor.splineFlipStartTangent, function() editor:toggleSplineStartTangent() end)

        -- Spell out which way traffic will run, because 'direction: reverse' is meaningless while
        -- direction is two-way and there is otherwise no way to tell that from the panel.
        if editor.splineResolvedStart ~= nil and editor.splineResolvedEnd ~= nil then
            local a, b = editor.splineResolvedStart, editor.splineResolvedEnd
            local mode = editor.connectionMode
            local flow
            if mode == editor.CONNECTION.TWOWAY then
                flow = string.format("%d <-> %d", a, b)
            elseif mode == editor.CONNECTION.REVERSE then
                flow = string.format("%d -> %d", b, a)
            else
                flow = string.format("%d -> %d", a, b)
            end
            add("cursor", "flow", flow)
        end
    elseif editor.tool == editor.TOOL.SMOOTH then
        segCycle("mode", editor.SMOOTH_MODE_NAMES, function(i) return i == 1 and "relax" or "rebuild" end,
            editor.smoothMode, function() editor:cycleSmoothMode() end)
    elseif editor.tool == editor.TOOL.GROUND then
        -- "level" picks which surface to sit on; snapping to terrain ignores it, so it greys then.
        segCycle("level", editor.GROUND_LEVEL_NAMES, nil, editor.groundLevel, function() editor:cycleGroundLevel() end,
            editor.snapToTerrain)
        segFlip("snap to", "terrain", "surface", not editor.snapToTerrain, function() editor:toggleSnapToTerrain() end)
        if editor.groundPreview ~= nil then
            add("cursor", "off the ground", string.format("%d of %d", #editor.groundPreview, editor.groundChecked or 0))
        end
    elseif editor.tool == editor.TOOL.ROADRUNS then
        -- RoadRunsTool.lua builds its own rows from the same kit
        editor:roadRunsCard({ tgl = tgl, seg = seg, segFlip = segFlip, btn = btn, add = add, numberAfter = numberAfter })
    elseif editor.tool == editor.TOOL.FIELDLINK then
        -- FieldLinkTool.lua builds its own rows from the same kit
        editor:fieldLinkCard({ tgl = tgl, seg = seg, segFlip = segFlip, btn = btn, add = add, numberAfter = numberAfter })
    elseif editor.tool == editor.TOOL.FIELDLOOP then
        segFlip("priority", "primary", "secondary", editor.fieldLoopSubPrio, function() editor:toggleFieldLoopPriority() end)
        segCycle("track", editor.FIELD_LOOP_DIR_NAMES, nil, editor.fieldLoopDirection,
            function() editor:cycleFieldLoopDirection() end)
        -- Off switches back to the map-field-only lookup, which misses ground plowed to connect
        -- two separate map fields into one (the live tilled-ground trace finds that) - here so
        -- that can be isolated per-site without a settings-dialog trip.
        tgl("detect custom field", ADFlyoverSettings.get("fieldLoopDetectCustomField"),
            function() ADFlyoverSettings.cycle("fieldLoopDetectCustomField", 1) end)
        -- Only offered when Courseplay is installed and has published its custom fields; without it
        -- the card is exactly as before.
        if AutoDrive.hasCourseplayCustomFields ~= nil and AutoDrive:hasCourseplayCustomFields() then
            tgl("Courseplay field", ADFlyoverSettings.get("fieldLoopUseCourseplayField"),
                function()
                    ADFlyoverSettings.cycle("fieldLoopUseCourseplayField", 1)
                    Logging.info("[FlyoverEditor]: field loop - Courseplay field turned %s.",
                        ADFlyoverSettings.get("fieldLoopUseCourseplayField") and "on" or "off")
                end)
        end
        -- Off skips the tree/pole/fence/building detour entirely, taking the offset boundary as
        -- laid rather than nudging it clear of whatever the obstacle check is flagging.
        tgl("avoid obstacles", ADFlyoverSettings.get("fieldLoopAvoidObstacles"),
            function() ADFlyoverSettings.cycle("fieldLoopAvoidObstacles", 1) end)
        -- Off follows a field outline into the islands a map cuts into it (issue 31).
        tgl("leave out islands", ADFlyoverSettings.get("fieldLoopLeaveOutIslands"),
            function()
                ADFlyoverSettings.cycle("fieldLoopLeaveOutIslands", 1)
                Logging.info("[FlyoverEditor]: field loop - leave out islands turned %s.",
                    ADFlyoverSettings.get("fieldLoopLeaveOutIslands") and "on" or "off")
            end)
        if editor.fieldLoopLastBoundary ~= nil then
            add("note", "last loop: " .. editor.fieldLoopLastBoundary)
        end
    elseif editor.tool == editor.TOOL.CONVERT then
        -- Two kinds of change, two rows: which way traffic runs, and the road's priority. Configure both;
        -- one click converts to both at once.
        local OP = editor.CONVERT_OP
        local function dirOption(label, op)
            return { label = label, active = editor.convertDirection == op,
                action = function() editor.convertDirection = op end }
        end
        local function prioOption(label, op)
            return { label = label, active = editor.convertPriority == op,
                action = function() editor.convertPriority = op end }
        end
        seg("direction", { dirOption("two-way", OP.TWOWAY), dirOption("one-way", OP.ONEWAY),
            dirOption("other way", OP.REVERSE), dirOption("reverse-way", OP.REVERSEROAD) })
        add("hint", "other way flips a one-way; reverse-way = vehicles back along it")
        seg("priority", { prioOption("primary", OP.PRIMARY), prioOption("secondary", OP.SECONDARY) })
        segCycle("applies to", editor.DELETE_SCOPE_NAMES, nil, editor.convertScope,
            function() editor:cycleConvertScope() end)
    elseif editor.tool == editor.TOOL.DELETE then
        segCycle("removes", editor.DELETE_SCOPE_NAMES, nil, editor.deleteScope,
            function() editor:cycleDeleteScope() end, editor.selectionCount > 0)
        -- A selection wins over "scope" entirely (see deleteAtCursor) - easy to miss since nothing
        -- else on this card says so, so a click can look like it deleted "scope"'s single waypoint
        -- when it actually took out the whole selection (reported 2026-09-21).
        if editor.selectionCount > 0 then
            add("header", string.format("%d selected - right-click deletes them, Esc clears", editor.selectionCount))
        end
    elseif editor.tool == editor.TOOL.JUNCTION then
        -- WHICH JUNCTION: its name, "j39se" once the user has split 39 and the lock is on that part
        -- (jp.junctionName, worked out from where the selection locked it), else the bare number.
        local function junctionLabel(jp)
            if jp.junctionName ~= nil then return jp.junctionName end
            if jp.junctionNumber ~= nil then return string.format("j%02d", jp.junctionNumber) end
            return "unnumbered"
        end
        -- SPLIT OR KEEP WHOLE: the user's call, made here. Only where there is something to decide -
        -- a numbered site the tool thinks may be more than one junction, or one already decided - so
        -- most cards do not change. One selector from the card kit; "not decided" is how a decision
        -- is undone (Q/E stay the undo for the road network). Under it, what the choice means.
        local function junctionDecisionRows(jp)
            local n, d, note = jp.junctionNumber, jp.junctionDecision, jp.junctionPartsNote
            -- The names the parts had when it was split, kept by "keep whole" and "not decided": a
            -- split brings exactly these back.
            local aside = jp.junctionNamesAside
            if n == nil or jp.onSite ~= true or (note == nil and d == nil and aside == nil) then
                -- The suggestion alone, as it has always been shown: no number to save a decision
                -- to, build placing freely (no junction to decide about), or nothing to decide.
                for _, line in ipairs(note or {}) do add("note", line) end
                return
            end
            -- THE BUTTONS ONLY FOR A JUNCTION A CLICK HAS LOCKED. Only pointed at, the site follows
            -- the cursor, and the cursor stays where it last was in the world while the mouse is on
            -- this card - so a button would act on whatever junction the mouse last passed over, and
            -- a decision saves to the savegame at once. Pointed at, the card still says what was
            -- decided.
            local locked = (jp.lockedOnSite == true)
            local offer = jp.junctionOffer
            local canSplit = aside ~= nil or (offer ~= nil and offer.parts ~= nil and #offer.parts >= 2)
            if locked then
                -- The lit choice does nothing when clicked again: picking "split" a second time
                -- would move saved parts, and a saved part is only ever moved on purpose (not
                -- decided, forget the names, then split).
                local splitAction = nil
                if canSplit and d ~= "split" then splitAction = function() editor:junctionDecide(n, "split") end end
                local wholeAction = nil
                if d ~= "whole" then wholeAction = function() editor:junctionDecide(n, "whole") end end
                local undoAction = nil
                if d ~= nil then undoAction = function() editor:junctionDecide(n, nil) end end
                seg("decision", {
                    { label = "not decided", active = (d == nil), action = undoAction },
                    { label = "split", active = (d == "split"), action = splitAction,
                      dull = (d ~= "split" and not canSplit) },
                    { label = "keep whole", active = (d == "whole"), action = wholeAction },
                })
            end
            if d == "split" then
                add("note", "split: " .. table.concat(jp.junctionSplitNames or {}, ", "))
                if jp.junctionNameNote ~= nil then add("note", jp.junctionNameNote) end
            elseif aside ~= nil then
                -- Not the roads' suggestion here: lettered afresh, it can put one of these names on
                -- another place. Forgetting them is its own button, so no other click loses them.
                if d == "whole" then add("note", "kept whole") end
                add("note", "split brings back " .. table.concat(aside, ", "))
                if locked then btn("forget these names", function() editor:junctionForgetParts(n) end, true) end
            elseif d == "whole" then
                add("note", "kept whole")
            else
                for _, line in ipairs(note or {}) do add("note", line) end
                -- what the split button would do, said only where there is a button
                if locked and canSplit then
                    add("note", "split names them " .. table.concat(offer.names or {}, ", "))
                elseif locked then
                    add("note", jp.junctionOfferWhy or "these parts have no names yet - can't split here")
                end
            end
        end
        -- A note row is one line and does not wrap: a longer sentence goes over several.
        local function notes(text)
            local line = ""
            for word in tostring(text):gmatch("%S+") do
                if #line + #word + 1 > 42 and #line > 0 then
                    add("note", line)
                    line = word
                else
                    line = (#line > 0) and (line .. " " .. word) or word
                end
            end
            if #line > 0 then add("note", line) end
        end
        -- THE SHORT CARD (doc 12, agreed 2026-10-11 from two clickable mocks): the action row; straight
        -- under it, the options that belong to the action picked (the user: "through roads kept is a
        -- dependent for clear, must fit is a dependent for clear+build and build", and the shape "needs
        -- to be at this level, not advanced"); then what the tool found and will do; the rest under
        -- "advanced", closed by default. Place is not on the row: build lays the pattern now.
        local action = editor:junctionAction()
        local clears = (action == "clear" or action == "both")
        local builds = (action == "build" or action == "both")
        seg("action", {
            { label = "clear", active = (action == "clear"), action = function() editor:setJunctionAction("clear") end },
            { label = "build", active = (action == "build"), action = function() editor:setJunctionAction("build") end },
            { label = "clear + build", active = (action == "both"), action = function() editor:setJunctionAction("both") end },
        })
        if clears then
            add("toggle", "through roads", (editor.junctionLeaveThrough ~= false) and "kept" or "cleared", false,
                function() editor:toggleJunctionLeaveThrough() end)
            rows[#rows].dep = true
        end
        if builds then
            seg("shape", {
                { label = "mod", active = (editor.junctionPattern ~= "smooth"), action = function() editor:setJunctionPattern("exact") end },
                { label = "smooth", active = (editor.junctionPattern == "smooth"), action = function() editor:setJunctionPattern("smooth") end },
            })
            rows[#rows].dep = true
            -- THE VEHICLE SET: which rigs every turn must fit. Only while the swept check runs.
            if editor.junctionSwept ~= false and editor.junctionDesignRigs ~= nil then
                local opts = {}
                for _, g in ipairs(editor:junctionDesignRigs(true)) do
                    local key = g.key
                    opts[#opts + 1] = { label = g.short or tostring(key), active = editor:junctionRigOn(key),
                        action = function() editor:toggleJunctionRig(key) end }
                end
                if #opts > 0 then
                    seg("must fit", opts)
                    rows[#rows].dep = true
                end
            end
        end

        local jp = editor.junctionPreview
        local leave = editor.junctionLeaveThrough ~= false
        if jp == nil then
            -- A REFUSAL HAS TO SAY SO: with no site the card would otherwise look like the tool had
            -- stopped working, and "that is not a junction" is a useful answer.
            if editor.junctionRefused ~= nil then
                add("toggle", "no junction here", "")
                notes(editor.junctionRefused)
            else
                add("note", "point at a junction")
            end
        else
            -- WHICH junction and WHAT KIND, on rows of their own: together they ran back through
            -- their own label.
            if jp.clearMode or jp.junctionNumber ~= nil or jp.junctionState ~= nil then
                add("toggle", "junction", junctionLabel(jp))
                if jp.junctionType ~= nil then
                    add("toggle", "type", tostring(jp.junctionType))
                elseif jp.junctionState ~= nil then
                    add("toggle", "state", tostring(jp.junctionState))
                end
                junctionDecisionRows(jp)
            elseif jp.patternFit ~= nil and jp.patternFit.ok then
                -- A JUNCTION NOBODY HAS WORKED ON YET (2026-11-03): its side road stops short of the main
                -- road, so the finder counts too few roads and it has no number - but the build lays the
                -- pattern, and it is numbered once its turns are there.
                add("toggle", "junction", "new")
                add("note", "numbered once it is built")
            elseif editor.junctionRefused ~= nil then
                add("toggle", "free placement", "")
                notes(editor.junctionRefused)
            end
            -- WHAT THE RIGHT-CLICK WILL DO.
            if jp.clearMode then
                local doomed = (leave and jp.turnDebris or jp.debris) or {}
                local boxed = (type(jp.boxSweep) == "table") and #jp.boxSweep or 0
                local n = #doomed + boxed
                local cut = (n == 0) and editor:junctionOnePointCut(jp, leave) or 0
                local clearText = "nothing to clear"
                if n > 0 then
                    clearText = string.format("clear %d point(s)", n)
                elseif cut > 0 then
                    clearText = string.format("cut %d track(s) off", cut)
                end
                add("toggle", "will do", clearText)
                if builds then add("toggle", "then", "build") end
                -- Said plainly: without a box the clear cannot empty the middle, and it looks half done.
                if jp._box == nil then
                    add("toggle", "no box here", "")
                    add("note", "its roads do not cross at an angle a box can be made from")
                end
            else
                local fit = jp.patternFit
                local buildText
                if fit == nil then
                    buildText = string.format("%d new turn(s)", jp.nNew or 0)
                elseif fit.ok then
                    local shapeName = "mod's"
                    if fit.shape == "smooth" then shapeName = "smooth" elseif fit.shape == "plain" then shapeName = "plain" end
                    buildText = string.format("lay the %s %s", shapeName, tostring(fit.kind))
                elseif editor.junctionNoFit == "refuse" then
                    buildText = "nothing - no pattern fits"
                else
                    buildText = string.format("%d turn(s), turn by turn", jp.nNew or 0)
                end
                add("toggle", "will do", buildText)
                if jp.nothingToClear then add("note", "nothing to clear here") end
                if fit == nil then
                    add("note", "lock it to see if the pattern fits")
                elseif not fit.ok then
                    notes("the pattern won't fit: " .. tostring(fit.why))
                end
            end
            -- THE TURNS: the radius the solve used (it steps down from the turn radius until a turn
            -- fits), and on a locked site how many of the turns fit each rig.
            if builds then
                if not jp.clearMode and jp.usedMin ~= nil and jp.usedMax ~= nil then
                    local used = string.format("radius %.0f-%.0f m", jp.usedMin, jp.usedMax)
                    if jp.usedMin == jp.usedMax then used = string.format("radius %.0f m", jp.usedMin) end
                    add("toggle", "turns", used)
                else
                    add("toggle", "turns", string.format("from %.0f m, steps down", editor.junctionTurnRadius or 12))
                end
                local fits = nil
                if not jp.clearMode then fits = jp.rigFits end
                if fits ~= nil and editor.junctionDesignRigs ~= nil then
                    local parts = {}
                    for _, g in ipairs(editor:junctionDesignRigs(true)) do
                        local f = fits[g.key]
                        if editor:junctionRigOn(g.key) and f ~= nil and f.total > 0 then
                            parts[#parts + 1] = string.format("%s %d/%d", TR(g.short or tostring(g.key)), f.fit, f.total)
                        end
                    end
                    if #parts > 0 then add("toggle", "fit", table.concat(parts, ", ")) end
                end
                if not jp.clearMode then
                    local refused = (jp.nTight or 0) + (jp.nNoCurve or 0) + (jp.nBlocked or 0)
                        + (jp.nTrailerRoad or 0) + (jp.nTrailerHit or 0)
                    if editor.junctionCheckSurface ~= false then refused = refused + (jp.nOffRoad or 0) end
                    if refused > 0 then
                        add("toggle", "refused", string.format("%d turn(s)", refused))
                        add("note", "advanced says why")
                    end
                end
            end
        end
        -- WHAT THE CHECKS SAID LAST TIME, display only, named by number since the cursor is usually on
        -- the next junction by then; hidden once the network round it is no longer what was left (an
        -- undo), back after a redo.
        if clears then
            local lastCheck = editor:junctionLastCheckShown()
            if lastCheck ~= nil and lastCheck.card ~= nil then
                local name = lastCheck.name
                if name == nil and lastCheck.number ~= nil then name = string.format("j%02d", lastCheck.number) end
                if name == nil then name = string.format("%.0f, %.0f", lastCheck.x or 0, lastCheck.z or 0) end
                add("toggle", "last clear", name)
                for _, line in ipairs(lastCheck.card) do add("note", line) end
            end
        end
        if builds then
            local lastBuild = editor.junctionLastBuildShown and editor:junctionLastBuildShown()
            if lastBuild ~= nil and lastBuild.card ~= nil then
                local name = string.format("%.0f, %.0f", lastBuild.x or 0, lastBuild.z or 0)
                if lastBuild.number ~= nil then name = string.format("j%02d", lastBuild.number) end
                add("toggle", "last build", name)
                for _, line in ipairs(lastBuild.card) do add("note", line) end
            end
        end

        -- ADVANCED: everything else, closed by default.
        add("toggle", "advanced", editor.junctionAdvancedOpen and "hide" or "show", false,
            function() editor:toggleJunctionAdvanced() end)
        if editor.junctionAdvancedOpen then
            if builds then
                -- Typed boxes with steppers (getEditableNumbers), like every other tool's numbers.
                numberAfter("search radius")
                numberAfter("turn radius")
                add("toggle", "pattern won't fit", (editor.junctionNoFit == "refuse") and "refuse" or "turn by turn", false,
                    function() editor:toggleJunctionNoFit() end)
                add("toggle", "road check", (editor.junctionCheckSurface ~= false) and "on" or "off (radius only)", false,
                    function() editor:toggleJunctionCheckSurface() end)
                add("toggle", "obstacles", (editor.junctionCheckObstacles ~= false) and "on" or "off", false,
                    function() editor:toggleJunctionCheckObstacles() end)
                add("toggle", "swept path", (editor.junctionSwept ~= false) and "on" or "off", false,
                    function() editor:toggleJunctionSwept() end)
                add("toggle", "existing turns", (editor.junctionRebuild == true) and "rebuild" or "keep", false,
                    function() editor:toggleJunctionRebuild() end)
                numberAfter("corridor")
                numberAfter("clearance")
            end
            -- It writes a copy of the whole network on every change, so it has to be plain that it is
            -- running; the count says it is actually managing to write.
            do
                local capOn = AutoDrive.FLYOVER_DEBUG_CAPTURE == true
                local where, n = editor:debugCaptureWhere()
                add("toggle", "debug capture", capOn and string.format("on  -  %d saved", n or 0) or "off", false,
                    function() editor:toggleJunctionDebugCapture() end)
                if capOn and where == nil then add("note", "nowhere to write yet - save the game once") end
            end
            -- The numbers over every junction in view (drawJunctionNumbers). Kept between sessions.
            add("toggle", "junction numbers", (ADFlyoverSettings.get("junctionShowNumbers") ~= false) and "on" or "off", false,
                function() ADFlyoverSettings.cycle("junctionShowNumbers", 1) end)
            -- THE COUNTERS, for finding faults.
            if jp ~= nil and jp.clearMode then
                if jp.junctionSituation ~= nil then add("toggle", "situation", tostring(jp.junctionSituation)) end
                add("toggle", "approaches found", tostring(#(jp.approaches or {})))
                if leave and #(jp.throughDebris or {}) > 0 then
                    add("toggle", "through points kept", tostring(#(jp.throughDebris or {})))
                end
                add("toggle", "lane ends to box edge", tostring((type(jp.tidyEnds) == "table") and #jp.tidyEnds or 0))
            elseif jp ~= nil then
                add("toggle", "approaches", string.format("%d  (in %d / out %d)", #jp.approaches, jp.nIn, jp.nOut))
                add("toggle", "new movements", tostring(jp.nNew))
                if (jp.nRebuild or 0) > 0 then add("toggle", "rebuilt existing", tostring(jp.nRebuild)) end
                add("toggle", "already there", tostring(jp.nExisting))
                if jp.debris ~= nil and #jp.debris > 0 then add("toggle", "old points to clear", tostring(#jp.debris)) end
                if (jp.nTight or 0) > 0 then add("toggle", "too tight (refused)", tostring(jp.nTight)) end
                if (editor.junctionCheckSurface ~= false) and (jp.nOffRoad or 0) > 0 then
                    add("toggle", "off road (refused)", tostring(jp.nOffRoad))
                end
                if (jp.nNoCurve or 0) > 0 then add("toggle", "no joinable curve", tostring(jp.nNoCurve)) end
                if (jp.nBlocked or 0) > 0 then add("toggle", "blocked (refused)", tostring(jp.nBlocked)) end
                if (jp.nTrailerRoad or 0) > 0 then add("toggle", "rig off road (refused)", tostring(jp.nTrailerRoad)) end
                if (jp.nTrailerHit or 0) > 0 then add("toggle", "rig hits obstacle (refused)", tostring(jp.nTrailerHit)) end
                if (jp.nUTurn or 0) > 0 then add("toggle", "skipped as U-turn", tostring(jp.nUTurn)) end
                if (jp.nFar or 0) > 0 then add("toggle", "too far apart", tostring(jp.nFar)) end
                if (jp.nLane or 0) > 0 then add("toggle", "redundant lane", tostring(jp.nLane)) end
                if (jp.nSweep or 0) > 0 then
                    add("toggle", "laid wide", string.format("%d  (up to %.0f m)", jp.nSweep, jp.sweepMax or 0))
                end
                if jp.sweptMax ~= nil then
                    add("toggle", "trailer cut-in", string.format("%.1f m", jp.sweptMax))
                    if (jp.nSweptWide or 0) > 0 then add("toggle", "trailer past corridor", tostring(jp.nSweptWide)) end
                end
                add("toggle", "confidence", string.format("%d%%", math.floor((jp.confidence or 0) * 100 + 0.5)))
            end
        end
    end
    -- MERGE's distance and divergence are the typed number fields above (getEditableNumbers), each
    -- with its own steppers, so there is no separate read-only row for them here any more.

    remainingNumbers()

    add("gap")
    add("section", "NEXT")
    -- getNextStepLines now returns one whole (localized) message; wrap it to the card width here so it
    -- breaks correctly whatever the language.
    local nextMsg = editor:getNextStepLines()
    local nextLines = ADFlyoverLocale ~= nil and ADFlyoverLocale.wrap(nextMsg, 34) or { nextMsg }
    for _, line in ipairs(nextLines) do
        add("hint", line)
    end
    end

    return rows
end

--- One frame of the HUD. Text is held while the panels draw and put out at the end, minus what a
--- higher panel covers (the draw-order rule at the top of this file). The flush runs even when a
--- panel faults, so a fault never leaves text held into the next frame; the fault is passed on.
function ADFlyoverHud:draw(editor)
    HUDTEXT.on, HUDTEXT.items, HUDTEXT.covers, HUDTEXT.layer = true, {}, {}, 0
    local ok, err = pcall(self.drawPanels, self, editor)
    hudFlushText()
    if not ok then
        error(err, 0)
    end
end

--- Stamp every click row added since index `from` with a layer (rows that already have one keep it).
function ADFlyoverHud:tagRows(from, layer)
    for i = from, #self.rows do
        if self.rows[i].layer == nil then self.rows[i].layer = layer end
    end
end

function ADFlyoverHud:drawPanels(editor)
    self:ensureOverlays()
    -- Cleared each frame; the panels that are up set them again as they draw. A stale rect would keep
    -- taking wheel and drags where nothing is drawn any more. (testRect is NOT cleared here: the tool
    -- card reads last frame's to keep clear of the test card, and drawTestPanel resets it itself.)
    self.ctxFrameW, self.warnRect = 0, nil
    self.menuRect, self.menuHeadRect = nil, nil

    -- A modal owns the screen: draw it ALONE. The panel is skipped on purpose, not just covered - its
    -- own rows are text (the wide "under cursor" field readout reaches under the modal's left edge and
    -- shows straight through it), and engine text composites in a pass an overlay background cannot
    -- hide. The world network and its labels are already suppressed for the same reason (see
    -- ADFlyoverEditor:draw and ADFlyoverProxy.run), so the manual/dialog is the only thing on screen.
    if editor.dialogOpen then
        self.rows, self.helpRect = {}, nil
        self:drawSettingsDialog(editor)
        return
    end
    if editor.manualOpen then
        self.rows, self.helpRect = {}, nil
        self:drawManual(editor)
        return
    end

    -- Cleared each frame; drawHelp sets it again only when the help card is actually up. Otherwise a
    -- stale rect would keep suppressing world labels over an area with no help panel on it. Last
    -- frame's rect is kept while the help is open: the tool card has to keep clear of it (below).
    local helpWas = editor.helpOpen and self.helpRect or nil
    self.helpRect = nil

    local rows = self:buildRows(editor)
    self.rows = rows

    -- The panel scales with the game's own UI scale, times the mod's own scale setting so the editor
    -- can be enlarged for low vision or a high-res display without blowing up the rest of the HUD.
    local modScale = (ADFlyoverTheme ~= nil and ADFlyoverTheme.scale) or 1
    local uiScale = ((g_gameSettings ~= nil and g_gameSettings:getValue("uiScale")) or 1) * modScale
    local rowH = self.rowHeight * uiScale
    local width = self.width * uiScale
    local pad = self.padding
    local fontSize = 0.0110 * uiScale
    local toolGap = 0.002

    -- The fixed block (header .. status) stays in the corner. Everything after it is the per-tool
    -- context, which now moves to a floating card near where you are working, so a tool's controls
    -- come to the cursor instead of living in the far corner.
    local split = #rows
    for i, row in ipairs(rows) do
        if row.kind == "status" then
            split = i
            break
        end
    end

    -- Lay rows[first..last] as one column from (x, top); tools pair two to a row. Returns the height.
    local vg = pad * 0.4   -- gap under each plated control
    local inset = pad      -- plated controls keep a margin inside the card, like the popup's buttons
    local ctlH = rowH * 0.9  -- plated controls are a little shorter than a text row, to keep cards compact
    -- A segmented selector puts its caption on the SAME line when caption and every option fit
    -- side by side (saves a whole line per selector); otherwise the caption sits above.
    -- Every inline caption on a card shares ONE column width (the widest caption), so all the option
    -- buttons start at the same x and the card reads as aligned rather than staggered.
    local sharedCapW = 0
    local function segInline(row)
        if #row.options > 3 or getTextWidth == nil then return false, 0 end
        local capW = math.max(sharedCapW, getTextWidth(fontSize, row.text) + pad * 2)
        local need = capW
        for _, o in ipairs(row.options) do need = need + getTextWidth(fontSize, o.label) + pad * 2.5 end
        return need <= width - inset * 2, capW
    end
    local function place(first, last, x, top)
        local y = top - pad
        local leftTaken = false
        -- The widest caption among the selectors that fit inline on their own, for the shared column.
        sharedCapW = 0
        local widest = 0
        for k = first, last do
            local r = rows[k]
            if r.kind == "seg" then
                local inline, capW = segInline(r)
                if inline then widest = math.max(widest, capW) end
            end
        end
        sharedCapW = widest
        local i = first
        while i <= last do
            local row = rows[i]
            if row.kind == "tool" then
                if leftTaken then
                    row.x, row.y, row.w, row.h = x + width * 0.5 + toolGap, y, width * 0.5 - toolGap, rowH
                    leftTaken = false
                else
                    y = y - rowH
                    row.x, row.y, row.w, row.h = x, y, width * 0.5 - toolGap, rowH
                    leftTaken = true
                end
                i = i + 1
            elseif row.kind == "tgl" then
                leftTaken = false
                local nxt = rows[i + 1]
                y = y - ctlH
                if i + 1 <= last and nxt ~= nil and nxt.kind == "tgl" then
                    local cw = (width - inset * 2 - toolGap) * 0.5
                    row.x, row.y, row.w, row.h = x + inset, y, cw, ctlH
                    nxt.x, nxt.y, nxt.w, nxt.h = x + inset + cw + toolGap, y, cw, ctlH
                    i = i + 2
                else
                    row.x, row.y, row.w, row.h = x + inset, y, width - inset * 2, ctlH
                    i = i + 1
                end
                y = y - vg
            elseif row.kind == "seg" then
                leftTaken = false
                row.inline, row.capW = segInline(row)
                local _, _, _, th = segLayout(row, ctlH, pad, row.inline)
                y = y - th
                row.x, row.y, row.w, row.h = x + inset, y + vg, width - inset * 2, th - vg
                i = i + 1
            else
                leftTaken = false
                local plated = row.kind == "btn" or row.kind == "number" or (row.kind == "toggle" and row.stepAction ~= nil)
                local h = rowH
                if row.kind == "gap" then h = rowH * 0.25
                elseif row.kind == "section" then h = rowH * 0.8
                elseif plated then h = ctlH end
                y = y - h
                if plated then
                    row.x, row.y, row.w, row.h = x + inset, y, width - inset * 2, h
                    y = y - vg
                else
                    row.x, row.y, row.w, row.h = x, y, width, h
                end
                i = i + 1
            end
        end
        -- A row that depends on the one above it (row.dep: the junction card's options under the action
        -- they belong to) sits indented, with an accent bar down its left edge (drawn below).
        for di = first, last do
            local row = rows[di]
            if row.dep and row.x ~= nil then
                row.x, row.w = row.x + pad * 1.2, row.w - pad * 1.2
            end
        end
        return (top - y) + pad
    end

    -- Corner block, anchored top-left and grown down. Its frame is what the header drag clamps.
    local top = self.topY
    local fixedH = place(1, split, self.posX, top)
    self.frameX, self.frameY, self.frameW, self.frameH = self.posX, top - fixedH, width, fixedH

    -- The per-tool context, as a floating card near where you are working - the last world click, or
    -- a default beside the toolbar - grown down, clamped fully on screen.
    local hasContext = split < #rows
    self.ctxFrameW = 0
    if hasContext then
        -- The card carries a VISIBLE header strip along its TOP - the drag handle, styled like the
        -- corner panel's own draggable header so it reads as the same affordance. (The first grab
        -- zone was an invisible strip, and - in this bottom-origin coordinate system - accidentally
        -- along the BOTTOM edge. Nobody found it, reasonably.)
        local grabH = CTX_GRAB_H
        -- The card's height is whatever laying its rows out takes (pairs, segmented selectors and the
        -- gaps under plated controls all change it), so measure by placing them once.
        local ch = place(split + 1, #rows, 0, 1) + grabH
        local T = ADFlyoverTheme
        local cardX = editor.toolCardX or (T ~= nil and T.cardX) or (self.posX + width + 0.02)
        local cardY = editor.toolCardY or (T ~= nil and T.cardY) or top
        -- Picked from a menu: the card takes the menu's place, where the player was already looking.
        -- Held only until they drag the card themselves (that clears it), and never saved.
        local staticCard = ADFlyoverSettings.get("toolCardStatic") == true
        if editor.cardSpawnX ~= nil and not staticCard then
            -- The menu was small; the card is not. Reusing the menu's corner let the card run off the
            -- bottom, get clamped back up and land ON the selection. So work out its real spot once per
            -- pick: the menu's own spot if the whole card fits clear there, otherwise the best clear one.
            if self.spawnFor ~= editor.cardSpawnToken then
                self.spawnFor = editor.cardSpawnToken
                local bx0, by0, bx1, by1, _, _, tpts, tsegs = self:actionTargetsBox(editor, 0, 0, 0, 0, true)
                local sx, sy = editor.cardSpawnX, editor.cardSpawnY
                if bx0 ~= nil then
                    local avoid = {}
                    if self.frameW ~= nil and self.frameW > 0 then
                        avoid[1] = { self.frameX, self.frameY, self.frameW, self.frameH }
                    end
                    local tr = self.testRect   -- a test build's plan card, at the right edge
                    if tr ~= nil then avoid[#avoid + 1] = { tr.x, tr.y, tr.w, tr.h } end
                    local found
                    sx, sy, found = placeCardInOpenSpace(tpts, width, ch, avoid, editor.cardSpawnCX, editor.cardSpawnCY, nil, nil, tsegs)
                end
                self.spawnPos = { sx, sy }
            end
            cardX, cardY = self.spawnPos[1], self.spawnPos[2]
        end
        cardX = math.max(0, math.min(1 - width, cardX))
        cardY = math.max(ch, math.min(1, cardY))
        -- Home is where the player left it. When a NEW thing becomes the work (a selection, a picked
        -- span end, a drag), and the card would cover it, the card steps aside ONCE and then holds
        -- that spot - so it does not chase points as the camera pans. It goes home when the work
        -- ends or changes, and never moves while the player is dragging it.
        if self.ctxDragging or staticCard then
            self.cardShift, self.cardKey = nil, nil
        else
            local bx0, by0, bx1, by1, homeCovered, key, tpts, tsegs = self:actionTargetsBox(editor, cardX, cardY - ch, width, ch)
            if key ~= self.cardKey then
                self.cardKey = key
                if not homeCovered then
                    -- Nothing is under the card's home any more: go back to it.
                    self.cardShift = nil
                else
                    -- Something is under home. Judge the spot the card is actually SHOWN at (home, or
                    -- where it already stepped to): a point dropped under a card that had already
                    -- stepped aside must move it again, from where it is now.
                    local shownX, shownY = cardX, cardY
                    if self.cardShift ~= nil then
                        shownX = math.max(0, math.min(1 - width, self.cardShift[1]))
                        shownY = math.max(ch, math.min(1, self.cardShift[2]))
                    end
                    local _, _, _, _, shownCovered = self:actionTargetsBox(editor, shownX, shownY - ch, width, ch)
                    if shownCovered or self.cardShift == nil then
                        local avoid = {}
                        if self.frameW ~= nil and self.frameW > 0 then
                            avoid[1] = { self.frameX, self.frameY, self.frameW, self.frameH }
                        end
                        local tr = self.testRect   -- a test build's plan card, at the right edge
                        if tr ~= nil then avoid[#avoid + 1] = { tr.x, tr.y, tr.w, tr.h } end
                        local sx, sy, found = placeCardInOpenSpace(tpts, width, ch, avoid, nil, nil, shownX, shownY, tsegs)
                        if not found then
                            -- Nothing clear close by: it is sitting on the work, so go as far as it takes.
                            sx, sy = placeCardInOpenSpace(tpts, width, ch, avoid, nil, nil, shownX, shownY, tsegs, true)
                        end
                        self.cardShift = { sx, sy }
                    end
                end
            end
            if self.cardShift ~= nil then
                cardX = math.max(0, math.min(1 - width, self.cardShift[1]))
                cardY = math.max(ch, math.min(1, self.cardShift[2]))
            end
        end
        -- The help card sits where the tool card's home is (both beside the corner panel), and engine
        -- text draws in a pass above every overlay, so the help's background cannot hide the card's
        -- text: it read straight through the help page (2026-11-03). While the help is open the card
        -- steps clear of it - right of it, else left, else below - and only if none fits is it left
        -- out until the help closes. Not saved: it goes back to its own spot when the help closes.
        local hideCard = false
        if helpWas ~= nil and not self.ctxDragging then
            local function overlaps(x, y, w, h, r)
                return r ~= nil and x < r.x + r.w and x + w > r.x and y < r.y + r.h and y + h > r.y
            end
            local hr, gap = helpWas, 0.012
            local tr = self.testRect
            local function clear(x, y)
                return x >= 0 and x + width <= 1 and y - ch >= 0 and y <= 1
                    and not overlaps(x, y - ch, width, ch, hr) and not overlaps(x, y - ch, width, ch, tr)
                    and not overlaps(x, y - ch, width, ch, { x = self.frameX or 0, y = self.frameY or 0,
                        w = self.frameW or 0, h = self.frameH or 0 })
            end
            if overlaps(cardX, cardY - ch, width, ch, hr) then
                local tries = {
                    { hr.x + hr.w + gap, cardY },
                    { hr.x - width - gap, cardY },
                    { cardX, hr.y - gap },
                    { hr.x + hr.w + gap, math.min(1, hr.y + hr.h) },
                }
                local moved = false
                for _, p in ipairs(tries) do
                    if clear(p[1], p[2]) then
                        cardX, cardY, moved = p[1], p[2], true
                        break
                    end
                end
                hideCard = not moved
            end
        end
        if hideCard then
            -- Its rows go too, so no button of a card that is not drawn can be clicked.
            for k = #rows, split + 1, -1 do
                table.remove(rows, k)
            end
            hasContext = false
        else
            local hC = place(split + 1, #rows, cardX, cardY - grabH) + grabH
            self.ctxFrameX, self.ctxFrameY, self.ctxFrameW, self.ctxFrameH = cardX, cardY - hC, width, hC
        end
    end

    -- Layer 1 = corner panel (rows up to the status line), layer 2 = the tool card (the rest). Tagged
    -- here, after placement, so it counts the rows actually drawn. The count is frozen: the row passes
    -- below append stepper and option buttons to the same table.
    local nRows = #rows
    for i = 1, nRows do rows[i].layer = (i <= split) and 1 or 2 end

    local edge = 0.0025
    -- Corner panel: near-opaque so the world does not read through the text, with a defined edge.
    hudLayer(1)
    hudCover(1, self.frameX - edge, self.frameY - edge, self.frameW + edge * 2, self.frameH + edge * 2)
    fillRole(self.borderOverlay, self.frameX - edge, self.frameY - edge,
        self.frameW + edge * 2, self.frameH + edge * 2, "panelBorder", 0.95)
    fillRole(self.background, self.frameX, self.frameY, self.frameW, self.frameH, "panelBg", 0.98)
    table.insert(self.rows, { x = self.frameX - edge, y = self.frameY - edge, w = self.frameW + edge * 2,
        h = self.frameH + edge * 2, blocker = true, layer = 1 })
    -- Floating tool card, accent-tinted border so it reads as the active tool's own controls. Drawn
    -- AFTER the corner panel's rows (drawCardFrame is called below), so a card dragged over the panel
    -- covers the panel's buttons instead of having them show through its background.
    local function drawCardFrame()
    if hasContext then
        hudLayer(2)
        hudCover(2, self.ctxFrameX - edge, self.ctxFrameY - edge, self.ctxFrameW + edge * 2, self.ctxFrameH + edge * 2)
        table.insert(self.rows, { x = self.ctxFrameX - edge, y = self.ctxFrameY - edge, w = self.ctxFrameW + edge * 2,
            h = self.ctxFrameH + edge * 2, blocker = true, layer = 2 })
        fillRole(self.borderOverlay, self.ctxFrameX - edge, self.ctxFrameY - edge,
            self.ctxFrameW + edge * 2, self.ctxFrameH + edge * 2, "cardBorder", 0.96)
        fillRoleSolid(self.background, self.ctxFrameX, self.ctxFrameY, self.ctxFrameW, self.ctxFrameH, "cardBg")
        -- The header strip: the card's drag handle, styled like the corner panel's own draggable
        -- header so it reads as the same affordance, titled with the active tool's name.
        local gy = self.ctxFrameY + self.ctxFrameH - CTX_GRAB_H
        fillRole(self.headerOverlay, self.ctxFrameX, gy, self.ctxFrameW, CTX_GRAB_H, "headerBg", 1)
        local gTitle = TR(editor.TOOL_NAMES[editor.tool] or "tool")
        labelRole(self.ctxFrameX + pad * 2, gy + (CTX_GRAB_H - fontSize * 0.85) * 0.5,
            fontSize * 0.85, gTitle, "headerText")

        -- Pin: one click makes the card static - it stays exactly where it is now and never moves by
        -- itself (the same setting as the settings dialog's "tool card" row). Not a drag handle.
        local pinned = ADFlyoverSettings.get("toolCardStatic") == true
        local pinText = TR(pinned and "pinned" or "pin")
        local pinSize = fontSize * 0.85
        local pinW = (getTextWidth ~= nil and getTextWidth(pinSize, pinText) or 0) + pad * 3
        local pinX = self.ctxFrameX + self.ctxFrameW - pinW - pad * 0.5
        local pmx, pmy = editor.mouseX, editor.mouseY
        local pinHover = pmx ~= nil and pmx >= pinX and pmx <= pinX + pinW and pmy >= gy and pmy <= gy + CTX_GRAB_H
        labelRole(pinX + pinW * 0.5, gy + (CTX_GRAB_H - pinSize) * 0.5, pinSize, pinText,
            pinned and "accent" or (pinHover and "headerText" or "mutedText"), 1, RenderText.ALIGN_CENTER)
        self.pinRect = { x = pinX, y = gy, w = pinW, h = CTX_GRAB_H }
        table.insert(self.rows, { x = pinX, y = gy, w = pinW, h = CTX_GRAB_H, action = function()
            local nowPinned = not (ADFlyoverSettings.get("toolCardStatic") == true)
            if nowPinned then
                -- Pin HERE: whatever spot it is shown at becomes its home.
                editor.toolCardX = self.ctxFrameX
                editor.toolCardY = self.ctxFrameY + self.ctxFrameH
                if ADFlyoverTheme ~= nil then
                    ADFlyoverTheme:setCardPos(editor.toolCardX, editor.toolCardY)
                end
            end
            ADFlyoverSettings.cycle("toolCardStatic", 1)
        end, layer = 2 })
    else
        self.pinRect = nil
    end
    end

    -- Normalised coords are square only on a 1:1 screen; on 16:9 a shape with equal w and h renders
    -- wider than tall. Icons must be pixel-square, so their width is divided by the aspect ratio.
    local aspect = g_screenAspectRatio or (16 / 9)
    local mx, my = editor.mouseX, editor.mouseY
    -- Numeric for over a frozen count (nRows): drawNumberField appends the stepper buttons to `rows`
    -- as it draws, and this must not then iterate into the buttons it just added.
    local function drawRowRange(firstRow, lastRow)
    for ri = firstRow, lastRow do
        local row = rows[ri]
        local x, y, width, h = row.x, row.y, row.w, row.h
        local textY = y + (h - fontSize) * 0.5
        local textX = x + self.padding * 2
        if row.dep then
            -- Tall enough to meet the next one, so a run of dependent rows reads as one block.
            fillRole(self.rowOverlay, x - self.padding * 0.8, y - self.padding * 0.4, 0.0018, h + self.padding * 0.4, "accent", 0.9)
        end

        if row.kind == "header" then
            fillRole(self.headerOverlay, x, y, width, h, "headerBg", 1)
            labelRole(textX, textY, fontSize, row.text, "headerText")
            if row.build ~= nil then
                -- Dim, small, tucked just after the title. Positioned by the title's measured width
                -- so it sits right against it whatever the label or scale.
                local titleW = getTextWidth ~= nil and getTextWidth(fontSize, row.text) or 0
                local vSize = fontSize * 0.72
                labelRole(textX + titleW + self.padding * 1.5, y + (h - vSize) * 0.5, vSize,
                    row.build, "mutedText")
            end
            if row.value ~= nil then
                labelRole(x + width - self.padding * 2, textY, fontSize * 0.8, row.value,
                    "mutedText", 1, RenderText.ALIGN_RIGHT)
            end
            if row.gear then
                local gh = h * 0.66
                local gw = gh / aspect
                local gx = x + width - self.padding * 1.5 - gw
                local gy = y + (h - gh) * 0.5
                local hovered = mx ~= nil and mx >= gx - self.padding and mx <= x + width
                    and my >= y and my <= y + h
                local gr, gg, gb = ADFlyoverTheme:rgb(hovered and "headerText" or "mutedText")
                self:renderIcon(15, gx, gy, gw, gh, gr, gg, gb, 1)
                -- Remembered so the header DRAG can exclude it: the header is the drag handle, so
                -- without this a click on the gear starts a panel drag and never reaches its action.
                self.gearRect = { x = gx - self.padding, y = y, w = gw + self.padding * 2.5, h = h }
                table.insert(self.rows, { x = self.gearRect.x, y = y, w = self.gearRect.w, h = h,
                    action = function() editor:openSettingsDialog() end })

                -- Help "?" toggle, just left of the gear (accent-tinted while help is open). Also
                -- excluded from the header drag, same as the gear.
                local hbw = gw + self.padding
                local hbx = self.gearRect.x - self.padding * 0.5 - hbw
                local hbHov = mx ~= nil and mx >= hbx and mx <= hbx + hbw and my >= y and my <= y + h
                local hbRole = editor.helpOpen and "accent" or (hbHov and "headerText" or "mutedText")
                labelRole(hbx + hbw * 0.5, textY, fontSize, "?", hbRole, 1, RenderText.ALIGN_CENTER)
                self.helpBtnRect = { x = hbx, y = y, w = hbw, h = h }
                table.insert(self.rows, { x = hbx, y = y, w = hbw, h = h,
                    action = function() editor:toggleHelp() end })
            end
        elseif row.kind == "note" then
            labelRole(textX, textY, fontSize * 0.86, row.text, "mutedText")
        elseif row.kind == "section" then
            labelRole(textX, textY, fontSize * 0.86, row.text, "headerText")
        elseif row.kind == "tool" then
            -- A plated, bordered button: a hairline outline behind the fill gives it a defined edge
            -- (the "button feel"), the glyph on the left carries the tool, the label names it, and the
            -- number key sits as a dim cap on the right so the labels line up.
            local hovered = mx ~= nil and mx >= x and mx <= x + width and my >= y and my <= y + h
            local fillR, borderR, textR
            if row.active then
                fillR, borderR, textR = "accent", "accentBorder", "accentText"
            elseif hovered then
                fillR, borderR, textR = "hoverBg", "hoverBorder", "bodyText"
            else
                fillR, borderR, textR = "toolBg", "toolBorder", "bodyText"
            end
            local be = 0.0016
            fillRole(self.borderOverlay, x - be, y - be, width + be * 2, h + be * 2, borderR, 0.9)
            fillRole(self.rowOverlay, x, y, width, h, fillR, row.active and 0.96 or 0.95)
            local tr, tg, tb = ADFlyoverTheme:rgb(textR)
            local iconH = h * 0.72
            local iconW = iconH / aspect
            local labelX = textX
            if row.iconCell ~= nil then
                local iconX = x + self.padding * 1.2
                self:renderIcon(row.iconCell, iconX, y + (h - iconH) * 0.5, iconW, iconH, tr, tg, tb, 1)
                labelX = iconX + iconW + self.padding * 1.1
            end
            label(labelX, textY, fontSize, row.text, tr, tg, tb, 1)
            if row.value ~= nil and row.value ~= "" then
                label(x + width - self.padding * 1.5, textY, fontSize * 0.78, row.value,
                    tr * 0.72, tg * 0.72, tb * 0.78, 1, RenderText.ALIGN_RIGHT)
            end
        elseif row.kind == "tgl" or row.kind == "btn" then
            -- Plated button: a toggle is lit in the accent colour while on, an action is plain, a
            -- destructive one is red on hover. Same treatment as the selection popup's buttons.
            local hovered = mx ~= nil and mx >= x and mx <= x + width and my >= y and my <= y + h
            local be = 0.0016
            local fillR, borderR, textR
            if row.disabled then
                hovered = false
                fillR, borderR, textR = "toolBg", "toolBorder", "mutedText"
            elseif row.danger then
                fillR, borderR, textR = (hovered and "danger" or "toolBg"), "danger", "danger"
            elseif row.active then
                fillR, borderR, textR = "accent", "accentBorder", "accentText"
            elseif hovered then
                fillR, borderR, textR = "hoverBg", "hoverBorder", "bodyText"
            else
                fillR, borderR, textR = "toolBg", "toolBorder", "bodyText"
            end
            fillRole(self.borderOverlay, x - be, y - be, width + be * 2, h + be * 2, borderR,
                row.danger and (hovered and 0.9 or 0.45) or 0.9)
            fillRole(self.rowOverlay, x, y, width, h, fillR,
                row.danger and (hovered and 0.30 or 0.9) or (row.active and 0.96 or 0.95))
            local tw = getTextWidth ~= nil and getTextWidth(fontSize, row.text) or 0
            local size = (tw > width - self.padding * 2 and tw > 0) and fontSize * (width - self.padding * 2) / tw or fontSize
            labelRole(x + width * 0.5, y + (h - size) * 0.5, size, row.text, textR, 1, RenderText.ALIGN_CENTER)
        elseif row.kind == "seg" then
            -- Segmented selector: the caption (on the same line when it fits, else above), then the
            -- options side by side. The active option is lit; an option marked `dull` (a type filter is
            -- locked to another) is greyed but still clickable, so choosing it moves the lock.
            local ctlH = rowH * 0.9
            local capH, perLine, lines = segLayout(row, ctlH, self.padding, row.inline)
            local vgap = self.padding * 0.4
            local gapX = self.padding * 0.5
            local areaX, areaW = x, width
            if row.inline then
                labelRole(x + self.padding, y + (ctlH - fontSize) * 0.5, fontSize, row.text, "bodyText")
                areaX = x + (row.capW or 0)
                areaW = width - (row.capW or 0)
            else
                labelRole(x + self.padding, y + h - capH + (capH - fontSize) * 0.5 + fontSize * 0.2, fontSize, row.text, "bodyText")
            end
            local n = #row.options
            for oi, o in ipairs(row.options) do
                local li = math.ceil(oi / perLine)
                local inLine = math.min(perLine, n - (li - 1) * perLine)
                local ci = (oi - 1) % perLine
                local cw = (areaW - gapX * (inLine - 1)) / inLine
                local bx = areaX + ci * (cw + gapX)
                local by = y + h - capH - li * ctlH - (li - 1) * vgap
                local hovered = mx ~= nil and mx >= bx and mx <= bx + cw and my >= by and my <= by + ctlH
                local be = 0.0016
                local fillR, borderR, textR, fa
                if o.active then
                    fillR, borderR, textR, fa = "accent", "accentBorder", "accentText", 0.96
                elseif o.dull then
                    fillR, borderR, textR, fa = "toolBg", "toolBorder", "mutedText", 0.55
                elseif hovered then
                    fillR, borderR, textR, fa = "hoverBg", "hoverBorder", "bodyText", 0.95
                else
                    fillR, borderR, textR, fa = "toolBg", "toolBorder", "bodyText", 0.95
                end
                fillRole(self.borderOverlay, bx - be, by - be, cw + be * 2, ctlH + be * 2, borderR, o.dull and 0.5 or 0.9)
                fillRole(self.rowOverlay, bx, by, cw, ctlH, fillR, fa)
                local tw = getTextWidth ~= nil and getTextWidth(fontSize, o.label) or 0
                local size = (tw > cw - self.padding * 2 and tw > 0) and fontSize * (cw - self.padding * 2) / tw or fontSize
                if o.active then
                    -- Text on the accent fill: the theme's own contrast colour, darkened when it is a dark
                    -- one so the lit option reads as strongly as the unlit ones.
                    local r, g, b = ADFlyoverTheme:rgb("accentText")
                    if (r + g + b) / 3 < 0.5 then r, g, b = r * 0.45, g * 0.45, b * 0.45 end
                    label(bx + cw * 0.5, by + (ctlH - size) * 0.5, size, o.label, r, g, b, 1, RenderText.ALIGN_CENTER)
                else
                    labelRole(bx + cw * 0.5, by + (ctlH - size) * 0.5, size, o.label, textR, o.dull and 0.7 or 1,
                        RenderText.ALIGN_CENTER)
                end
                -- Registered after the seg row itself, so isMouseOver (which scans back to front)
                -- finds the option first.
                table.insert(self.rows, { x = bx, y = by, w = cw, h = ctlH, action = o.action })
            end
        elseif row.kind == "number" then
            if row.active then
                -- Being typed into: show the buffer, no steppers (they would fight the half-typed value).
                fillRole(self.rowOverlay, x, y, width, h, "editBg", 0.95)
                labelRole(textX, textY, fontSize, row.text, "bodyText")
                labelRole(x + width - self.padding * 2, textY, fontSize, row.value, "headerText", 1,
                    RenderText.ALIGN_RIGHT)
            elseif row.stepAction ~= nil then
                self:drawNumberField(row, x, y, width, h, fontSize, mx, my, "bodyText", "valueText")
            else
                labelRole(textX, textY, fontSize, row.text, "bodyText")
                labelRole(x + width - self.padding * 2, textY, fontSize, row.value, "valueText", 1,
                    RenderText.ALIGN_RIGHT)
            end
        elseif row.kind == "toggle" then
            if row.stepAction ~= nil then
                -- A wheel-driven number dressed as a toggle: give it steppers and per-field wheel too.
                self:drawNumberField(row, x, y, width, h, fontSize, mx, my, "bodyText", "valueText")
            else
                -- A ROW HOLDS WHAT IT HOLDS. The label is drawn from the left and the value from the
                -- right, and until now nothing checked that the two did not meet: a value of "on"
                -- always fitted, and a value like "j60  -  4W offset (14 m stagger)" printed straight
                -- through its own label, leaving both unreadable. Fitted here rather than by
                -- shortening each value at the point it is built, because every row is one long
                -- value away from the same fault.
                labelRole(textX, textY, fontSize, row.text, "bodyText")
                local vText, vSize = self:fitToWidth(row.value, fontSize,
                    (x + width - self.padding * 2) - textX - self:measure(fontSize, row.text) - self.padding * 2)
                labelRole(x + width - self.padding * 2, textY, vSize, vText, "valueText", 1,
                    RenderText.ALIGN_RIGHT)
            end
        elseif row.kind == "action" then
            -- Dimmed when the action would currently do nothing, so the panel says what is
            -- available rather than only what exists.
            if row.active then
                labelRole(textX, textY, fontSize, row.text, "bodyText")
            else
                labelRole(textX, textY, fontSize, row.text, "mutedText", 0.7)
            end
            labelRole(x + width - self.padding * 2, textY, fontSize * 0.85, row.value, "mutedText", 0.85,
                RenderText.ALIGN_RIGHT)
        elseif row.kind == "cursor" then
            labelRole(textX, textY, fontSize * 0.90, row.text, "mutedText")
            labelRole(x + width - self.padding * 2, textY, fontSize * 0.90, row.value, "valueText", 1,
                RenderText.ALIGN_RIGHT)
        elseif row.kind == "status" then
            labelRole(textX, textY, fontSize * 0.9, row.text, "mutedText")
        elseif row.kind == "hint" then
            -- NEXT lines are wrapped by character count; shrink one that still overruns the card.
            local t, s = self:fitToWidth(row.text, fontSize * 0.92, x + width - textX - self.padding)
            labelRole(textX, textY, s, t, "hintText")
        elseif row.kind == "swatch" then
            -- A colour chip of the edited role plus its hex, so you can see the exact colour you are
            -- tuning even when the role only shows up in a small corner of the panel.
            local chip = h * 0.78
            local chipW = chip / aspect
            local cx = x + self.padding * 2
            local cy = y + (h - chip) * 0.5
            fillRole(self.borderOverlay, cx - 0.0012, cy - 0.0012, chipW + 0.0024, chip + 0.0024, "panelBorder", 0.9)
            if row.swatchRole ~= nil then
                fillRole(self.rowOverlay, cx, cy, chipW, chip, row.swatchRole, 1)
            end
            labelRole(cx + chipW + self.padding * 1.6, textY, fontSize * 0.86, row.text, "mutedText")
            if row.value ~= nil and row.value ~= "" then
                labelRole(x + width - self.padding * 2, textY, fontSize * 0.86, row.value, "valueText", 1,
                    RenderText.ALIGN_RIGHT)
            end
        end
    end
    end

    -- Corner panel rows first, then (below, after its grip) the tool card over it.
    local rowsFrom = #self.rows + 1
    drawRowRange(1, split)

    -- Resize grip in the panel's bottom-right corner: a triangle of dots, drawn last so no row fill
    -- covers it. Dragging it sets the mod's ui scale (see handleDrag); the typed field stays the exact
    -- route. Only the corner panel gets one - the card and menus follow its scale.
    do
        local gh = rowH * 0.62
        local gw = gh / aspect
        local gx = self.frameX + self.frameW - gw - self.padding * 0.6
        local gy = self.frameY + self.padding * 0.6
        self.gripRect = { x = gx - self.padding * 0.6, y = gy - self.padding * 0.6,
            w = gw + self.padding * 1.6, h = gh + self.padding * 1.6 }
        local hov = self.gripDragging or (mx ~= nil and mx >= self.gripRect.x
            and mx <= self.gripRect.x + self.gripRect.w and my >= self.gripRect.y
            and my <= self.gripRect.y + self.gripRect.h)
        local role = hov and "headerText" or "mutedText"
        local dw, dh = gw * 0.2, gh * 0.2
        for row = 0, 2 do
            for col = 0, 2 - row do
                -- col counts leftward from the right edge, row upward from the bottom.
                fillRole(self.rowOverlay, gx + gw - dw - col * gw * 0.4, gy + row * gh * 0.4,
                    dw, dh, role, hov and 1 or 0.75)
            end
        end
    end
    self:tagRows(rowsFrom, 1)

    -- Layer 2: the tool card, over the corner panel.
    rowsFrom = #self.rows + 1
    drawCardFrame()
    drawRowRange(split + 1, nRows)
    self:tagRows(rowsFrom, 2)

    -- Layer 3: contextual help sits beside the panel and is non-modal, so you can read it while
    -- working. The modals (settings dialog, manual) never reach here - they return at the top of
    -- drawPanels(), drawn alone over a cleared screen - so help and a modal can never render at once.
    hudLayer(3)
    rowsFrom = #self.rows + 1
    if editor.helpOpen and not editor.dialogOpen and not editor.manualOpen then
        self:drawHelp(editor)
    end
    self:tagRows(rowsFrom, 3)

    -- Layer 4: the Select popup, over the help: it opens from a click on the map, so it is the thing
    -- being worked on right now.
    hudLayer(4)
    rowsFrom = #self.rows + 1
    self:drawContextMenu(editor)
    self:tagRows(rowsFrom, 4)

    -- Layer 5: a test build's plan (TestPanel.lua), at the right edge. Guarded: a fault in the test
    -- card must never take the editor's own screen down with it - it is said once in the log instead.
    hudLayer(5)
    rowsFrom = #self.rows + 1
    local tpOk, tpErr = pcall(self.drawTestPanel, self, editor)
    if not tpOk and not self.testPanelFaultSaid then
        self.testPanelFaultSaid = true
        Logging.warning("[FlyoverEditor]: test panel - the card could not be drawn: %s", tostring(tpErr))
    end
    self:tagRows(rowsFrom, 5)

    -- Layer 6, last: the warning box sits on top of whatever it hangs off, and takes its click first.
    hudLayer(6)
    rowsFrom = #self.rows + 1
    self:drawWarning(editor)
    self:tagRows(rowsFrom, 6)
end

--- Greedy word-wrap to a measured width, so the breaks follow the real glyph widths at the size the
--- text is drawn (the character-count wrap in the locale module assumes the panel's own text size).
--- A word longer than a whole line keeps a line to itself rather than being split.
local function wrapToWidth(text, size, maxW)
    local measure = getTextWidth or function(s, t) return #t * s * 0.3 end
    local out = {}
    for para in string.gmatch(text, "[^\n]+") do
        local line = ""
        for word in string.gmatch(para, "%S+") do
            local candidate = line == "" and word or (line .. " " .. word)
            if line ~= "" and measure(size, candidate) > maxW then
                out[#out + 1] = line
                line = word
            else
                line = candidate
            end
        end
        if line ~= "" then out[#out + 1] = line end
    end
    return out
end

--- The editor's own warning box (see ADFlyoverEditor:showWarning). Bigger text than the game's red
--- blinking warning, and attached to whichever card is in front - the tool card, else the Select-mode
--- menu, else the corner panel - so the message shows up where the player is already looking instead
--- of mid-screen. It hangs below that card, or above it when below would run into the game's HUD map.
--- It fades over its last moments; a click on it closes it, and like any panel row never reaches the world.
function ADFlyoverHud:drawWarning(editor)
    local warning = editor.warning
    if warning == nil then
        return
    end
    local left = warning.untilMs - editor:nowMs()
    if left <= 0 then
        editor.warning = nil
        return
    end
    local alpha = math.min(1, left / 400)

    local modScale = (ADFlyoverTheme ~= nil and ADFlyoverTheme.scale) or 1
    local uiScale = ((g_gameSettings ~= nil and g_gameSettings:getValue("uiScale")) or 1) * modScale
    local pad = self.padding
    -- About 1.5x the cards' own text, and a touch larger than the game's warning it stands in for.
    local fontSize = 0.0160 * uiScale
    local lineH = fontSize * 1.25

    -- The card in front. The tool card and the Select-mode menu never show together (see buildRows).
    local ax, ay, aw, ah
    if self.ctxFrameW ~= nil and self.ctxFrameW > 0 then
        ax, ay, aw, ah = self.ctxFrameX, self.ctxFrameY, self.ctxFrameW, self.ctxFrameH
    elseif self.menuRect ~= nil then
        local r = self.menuRect
        ax, ay, aw, ah = r.x, r.y, r.w, r.h
    else
        ax, ay, aw, ah = self.frameX, self.frameY, self.frameW, self.frameH
    end
    if ax == nil then
        return
    end
    -- The menu is narrower than the cards; at this text size it would wrap into a tall thin column.
    local w = math.max(aw, self.width * uiScale)
    local x = math.max(0, math.min(1 - w, ax))

    -- getTextWidth measures in the current bold state, which the game's own HUD may have left on.
    setTextBold(false)
    local closeSize = fontSize * 0.7
    local closeW = (getTextWidth ~= nil and getTextWidth(closeSize, "x") or closeSize * 0.3) + pad * 2
    local lines = wrapToWidth(warning.text, fontSize, w - pad * 4 - closeW)
    local h = #lines * lineH + pad * 2

    local edge = 0.0025
    local gap = edge * 2 + pad * 0.6
    local y = ay - gap - h
    if y < self:mapFloorFor(x, w) and ay + ah + gap + h <= 1 then
        y = ay + ah + gap
    end
    y = math.max(0, math.min(1 - h, y))

    self.warnRect = { x = x - edge, y = y - edge, w = w + edge * 2, h = h + edge * 2 }
    hudCover(6, x - edge, y - edge, w + edge * 2, h + edge * 2)
    fillRole(self.borderOverlay, x - edge, y - edge, w + edge * 2, h + edge * 2, "danger", 0.9 * alpha)
    fillRole(self.background, x, y, w, h, "cardBg", 0.99 * alpha)
    for i, text in ipairs(lines) do
        local lineY = y + h - pad - i * lineH
        labelRole(x + pad * 2, lineY + (lineH - fontSize) * 0.5, fontSize, text, "danger", alpha)
    end
    labelRole(x + w - pad * 1.5, y + h - pad - lineH + (lineH - closeSize) * 0.5, closeSize, "x",
        "mutedText", alpha, RenderText.ALIGN_RIGHT)

    table.insert(self.rows, { x = x - edge, y = y - edge, w = w + edge * 2, h = h + edge * 2,
        action = function() editor.warning = nil end })
end

-- Pass / fail / skip in fixed colours (sRGB): the themes have no "good" or "caution" role, and the
-- three must read the same whichever theme is on.
local TEST_COL = { pass = { 0.24, 0.80, 0.47 }, fail = { 1.00, 0.42, 0.42 }, skip = { 0.96, 0.65, 0.14 } }

--- THE IN-GAME TEST PANEL (TestPanel.lua): a test build's plan as a card at the right edge. One row
--- per test with pass / fail / skip buttons; the first test not yet done shows what to do; an
--- automatic tick shows what it saw; the editor's last log lines below. The header folds it to one
--- line. Only drawn when the build carries a plan (test builds) and FlyoverTestPanel has not hidden it.
function ADFlyoverHud:drawTestPanel(editor)
    local TP = ADFlyoverTestPanel
    self.testRect = nil
    if TP == nil or TP.plan == nil or not TP.shown then return end
    pcall(TP.poll)

    local modScale = (ADFlyoverTheme ~= nil and ADFlyoverTheme.scale) or 1
    local uiScale = ((g_gameSettings ~= nil and g_gameSettings:getValue("uiScale")) or 1) * modScale
    local W = 0.28 * uiScale
    local rowH = 0.020 * uiScale
    local smallH = rowH * 0.78
    local pad = 0.005 * uiScale
    local fontSize = 0.0102 * uiScale
    local small = fontSize * 0.84
    local btnW = 0.030 * uiScale
    local chipW = (rowH * 0.5) / (g_screenAspectRatio or (16 / 9))
    local mx, my = editor.mouseX, editor.mouseY
    local edge = 0.0025
    setTextBold(false)

    -- Lay the lines out first (the background needs the height), then draw them.
    local items = {}
    local function item(kind, h, data) data = data or {}; data.kind, data.h = kind, h; items[#items + 1] = data end
    item("head", rowH * 1.25)
    local nextT = TP.nextTest()
    if not TP.folded then
        for _, t in ipairs(TP.plan.tests) do
            item("test", rowH, { t = t })
            local s = TP.state[t.id]
            if t == nextT and t.hint ~= "" then
                item("hint", smallH, { text = TP.stepLabel(t) })
                for _, l in ipairs(wrapToWidth(TR(t.hint), small, W - pad * 6 - chipW)) do item("hint", smallH, { text = l }) end
            elseif s ~= nil and s.auto and s.evidence ~= nil and s.evidence ~= "" then
                item("hint", smallH, { text = TR("seen") .. ": " .. s.evidence, muted = true })
            end
        end
        local progress = TP.progressText()
        if progress ~= "" then item("hint", smallH, { text = progress }) end
        item("section", rowH, { text = TR("log") })
        local first = math.max(1, #TP.log - 5)
        if #TP.log == 0 then item("log", smallH, { text = TR("(no editor lines yet)") }) end
        for i = first, #TP.log do item("log", smallH, { text = TP.log[i].text }) end
        item("foot", smallH, { text = TR("results") .. ": modSettings/FS25_ADFlyoverEditor/" .. TP.FILE })
    end
    local h = pad * 2
    for _, it in ipairs(items) do h = h + it.h end
    local x = 1 - W - 0.008
    local top = 0.975
    local y0 = top - h

    fillRole(self.borderOverlay, x - edge, y0 - edge, W + edge * 2, h + edge * 2, "cardBorder", 0.96)
    fillRoleSolid(self.background, x, y0, W, h, "cardBg")
    self.testRect = { x = x - edge, y = y0 - edge, w = W + edge * 2, h = h + edge * 2 }
    hudCover(5, x - edge, y0 - edge, W + edge * 2, h + edge * 2)
    -- Whole-card blocker first: a click on a label never reaches the world behind.
    table.insert(self.rows, { x = x - edge, y = y0 - edge, w = W + edge * 2, h = h + edge * 2, blocker = true })

    local y = top - pad
    for _, it in ipairs(items) do
        y = y - it.h
        local ty = y + (it.h - fontSize) * 0.5
        local sty = y + (it.h - small) * 0.5
        if it.kind == "head" then
            fillRole(self.headerOverlay, x, y, W, it.h, "headerBg", 1)
            local done, total, _, fails = TP.counts()
            local right = string.format("%d/%d%s  %s", done, total, fails > 0 and string.format(", %d %s", fails, TR("failed")) or "",
                TP.folded and "+" or "-")
            local rw = self:measure(fontSize, right)
            local title, tsize = self:fitToWidth(TR("Test plan") .. ": " .. TR(TP.plan.title), fontSize, W - pad * 6 - rw)
            labelRole(x + pad * 1.5, y + (it.h - tsize) * 0.5, tsize, title, "headerText")
            labelRole(x + W - pad * 1.5, ty, fontSize, right, fails > 0 and "danger" or "mutedText", 1, RenderText.ALIGN_RIGHT)
            table.insert(self.rows, { x = x, y = y, w = W, h = it.h, action = function() TP.folded = not TP.folded end })
        elseif it.kind == "test" then
            local t = it.t
            local s = TP.state[t.id]
            local status = s and s.status
            local cy = y + (it.h - rowH * 0.5) * 0.5
            if status ~= nil and TEST_COL[status] ~= nil then
                fillC(self.rowOverlay, x + pad * 1.5, cy, chipW, rowH * 0.5, TEST_COL[status], 1)
            else
                fillRole(self.rowOverlay, x + pad * 1.5, cy, chipW, rowH * 0.5, "toolBorder", 1)
            end
            local bx0 = x + W - pad - btnW * 3 - pad
            local tx = x + pad * 3 + chipW
            local text, tsize = self:fitToWidth(TR(t.title), fontSize, bx0 - tx - pad)
            labelRole(tx, y + (it.h - tsize) * 0.5, tsize, text, t == nextT and "headerText" or "bodyText")
            for bi, v in ipairs({ "pass", "fail", "skip" }) do
                local bx = bx0 + (bi - 1) * (btnW + pad * 0.5)
                local by, bh = y + it.h * 0.12, it.h * 0.76
                local on = status == v
                local hov = mx ~= nil and mx >= bx and mx <= bx + btnW and my >= by and my <= by + bh
                if on then
                    fillC(self.rowOverlay, bx, by, btnW, bh, TEST_COL[v], 0.95)
                    label(bx + btnW * 0.5, by + (bh - small) * 0.5, small, TR(v), 0.02, 0.02, 0.02, 1, RenderText.ALIGN_CENTER)
                else
                    fillRole(self.rowOverlay, bx, by, btnW, bh, hov and "hoverBg" or "toolBg", 0.95)
                    labelRole(bx + btnW * 0.5, by + (bh - small) * 0.5, small, TR(v), hov and "bodyText" or "mutedText", 1,
                        RenderText.ALIGN_CENTER)
                end
                local id = t.id
                table.insert(self.rows, { x = bx, y = by, w = btnW, h = bh, action = function() TP.set(id, v, false) end })
            end
        elseif it.kind == "hint" then
            local text, tsize = self:fitToWidth(it.text, small, W - pad * 6 - chipW)
            labelRole(x + pad * 3 + chipW, y + (it.h - tsize) * 0.5, tsize, text, it.muted and "mutedText" or "hintText")
        elseif it.kind == "section" then
            fillRole(self.rowOverlay, x + pad, y + it.h - 0.0012, W - pad * 2, 0.0012, "toolBorder", 1)
            labelRole(x + pad * 1.5, ty, small, it.text, "sectionText")
        elseif it.kind == "log" then
            local text, tsize = self:fitToWidth(it.text, small, W - pad * 3)
            labelRole(x + pad * 1.5, y + (it.h - tsize) * 0.5, tsize, text,
                (it.text:sub(1, 1) == "!") and "danger" or "mutedText")
        elseif it.kind == "foot" then
            local text, tsize = self:fitToWidth(it.text, small, W - pad * 3)
            labelRole(x + pad * 1.5, y + (it.h - tsize) * 0.5, tsize, text, "mutedText", 0.8)
        end
    end
end

--- Screen-space bounding box of what a Select-mode menu is about to act on (point / span / run), or
--- nil when none of it is in front of the camera. Same projection the amber highlights use.
local function menuSelectionBox(m)
    if project == nil then return nil end
    local ids = {}
    if m.kind == "point" then
        ids[1] = m.id
    elseif m.kind == "span" and m.ids ~= nil then
        ids = m.ids
    elseif m.kind == "run" and m.runSet ~= nil then
        for id in pairs(m.runSet) do ids[#ids + 1] = id end
    elseif m.kind == "set" and ADFlyoverEditor ~= nil and ADFlyoverEditor.selection ~= nil then
        for id in pairs(ADFlyoverEditor.selection) do
            ids[#ids + 1] = id
            if #ids >= 400 then break end
        end
    end
    local x0, y0, x1, y1
    local pts, screenOf, inSet = {}, {}, {}
    for _, id in ipairs(ids) do inSet[id] = true end
    for _, id in ipairs(ids) do
        local wp = ADGraphManager:getWayPointById(id)
        if wp ~= nil then
            local ok, sx, sy, depth = pcall(project, wp.x, wp.y + 0.7, wp.z)
            if ok and sx ~= nil and ADFlyoverEditor.inFrontDepth(depth) then
                x0 = x0 and math.min(x0, sx) or sx
                x1 = x1 and math.max(x1, sx) or sx
                y0 = y0 and math.min(y0, sy) or sy
                y1 = y1 and math.max(y1, sy) or sy
                pts[#pts + 1] = { sx, sy }
                screenOf[id] = { sx, sy }
            end
        end
    end
    if x0 == nil then return nil end
    -- Segments between connected selected points, so the drawn line between two far-apart points
    -- counts as covered too, not only the dots.
    local segs = {}
    for _, id in ipairs(ids) do
        local wp, a = ADGraphManager:getWayPointById(id), screenOf[id]
        if wp ~= nil and a ~= nil and wp.out ~= nil then
            for _, otherId in pairs(wp.out) do
                local b = inSet[otherId] and screenOf[otherId] or nil
                if b ~= nil then
                    segs[#segs + 1] = { a[1], a[2], b[1], b[2] }
                end
            end
        end
    end
    return x0, y0, x1, y1, pts, segs
end

--- Where a w x h card goes so it does not cover what is selected. "What is selected" is the actual
--- points (and the lines between them) in `pts`, NOT their bounding box: a long curved run has a huge
--- box that is mostly empty ground, and keeping clear of that pushed the card far from the work. So a
--- candidate is fine as long as no selected point falls under it; it may sit inside the box's empty
--- space. Candidates are tried near the cursor first (below it, then to its sides), then around the
--- box. Every one must stay on screen and clear of the `avoid` rects (panel, tool card) and of a
--- keep-out around the cursor (curX, curY). Returns the card's left and top edge; if nothing is fully
--- clear it takes the candidate covering the fewest points.
function placeMenuAround(x0, y0, x1, y1, w, h, avoid, curX, curY, pts, prefer)
    local gap, pm = 0.012, 0.010
    pts = pts or {}
    local function overlap(ax, ay, aw, ah, bx, by, bw, bh)
        local ox = math.min(ax + aw, bx + bw) - math.max(ax, bx)
        local oy = math.min(ay + ah, by + bh) - math.max(ay, by)
        if ox <= 0 or oy <= 0 then return 0 end
        return ox * oy
    end
    local midY = (y0 + y1) * 0.5 + h * 0.5
    local midX = (x0 + x1) * 0.5 - w * 0.5
    local cursorKeep = nil
    if curX ~= nil and curY ~= nil then
        cursorKeep = { curX - 0.04, curY - 0.07, 0.08, 0.14 }
        avoid = { unpack(avoid) }
        avoid[#avoid + 1] = cursorKeep
    end
    -- The top edge that puts a card at column x just below the lowest selected point in that column,
    -- and below the cursor's keep-out - "drop below what is above it".
    local function columnBelow(cx)
        local top = nil
        for _, p in ipairs(pts) do
            if p[1] >= cx - pm and p[1] <= cx + w + pm then
                top = top and math.min(top, p[2] - gap) or (p[2] - gap)
            end
        end
        if cursorKeep ~= nil then
            top = top and math.min(top, curY - 0.07) or (curY - 0.07)
        end
        return top or (y0 - gap)
    end
    local cands = {}
    if prefer ~= nil then
        cands[#cands + 1] = { prefer[1], prefer[2] }                  -- where the menu it replaces sat
    end
    cands[#cands + 1] = { midX, columnBelow(midX) }                   -- below, centred on the selection
    if curX ~= nil then
        cands[#cands + 1] = { curX - w * 0.5, columnBelow(curX - w * 0.5) }   -- below the cursor
        cands[#cands + 1] = { curX + 0.03, curY + h * 0.5 }                  -- right of the cursor
        cands[#cands + 1] = { curX - 0.03 - w, curY + h * 0.5 }              -- left of the cursor
    end
    local below = y0 - gap
    cands[#cands + 1] = { x1 + gap, below }              -- below-right of the box
    cands[#cands + 1] = { x0 - gap - w, below }          -- below-left
    cands[#cands + 1] = { midX, y1 + gap + h }           -- above, centred
    cands[#cands + 1] = { x1 + gap, y1 + gap + h }       -- top-right
    cands[#cands + 1] = { x0 - gap - w, y1 + gap + h }   -- top-left
    cands[#cands + 1] = { x1 + gap, midY }               -- right
    cands[#cands + 1] = { x0 - gap - w, midY }           -- left

    local best, bestScore
    for _, c in ipairs(cands) do
        local cx, ct = c[1], c[2]
        local fits = cx >= 0 and cx + w <= 1 and ct <= 1 and ct - h >= 0
        local ux = math.max(0, math.min(1 - w, cx))
        local ut = math.max(h, math.min(1, ct))
        local covered = 0
        for _, p in ipairs(pts) do
            if p[1] >= ux - pm and p[1] <= ux + w + pm and p[2] >= ut - h - pm and p[2] <= ut + pm then
                covered = covered + 1
            end
        end
        local score = covered * 0.001
        for _, r in ipairs(avoid) do
            score = score + overlap(ux, ut - h, w, h, r[1], r[2], r[3], r[4])
        end
        if not fits then score = score + 0.0001 end
        if score == 0 and fits then
            return ux, ut
        end
        if bestScore == nil or score < bestScore then
            best, bestScore = { ux, ut }, score
        end
    end
    -- Nothing fully clear: fall back to the single-point placement (below the cursor) rather than the
    -- least-bad edge spot.
    if curX ~= nil and curY ~= nil then
        return belowCursor(w, h, curX, curY)
    end
    return best[1], best[2]
end

--- Does the segment (ax,ay)-(bx,by) touch the rectangle [x0,x1] x [y0,y1]? (Liang-Barsky clipping.)
local function segmentHitsRect(ax, ay, bx, by, x0, y0, x1, y1)
    local dx, dy = bx - ax, by - ay
    local t0, t1 = 0, 1
    local function clip(p, q)
        if p == 0 then return q >= 0 end
        local r = q / p
        if p < 0 then
            if r > t1 then return false end
            if r > t0 then t0 = r end
        else
            if r < t0 then return false end
            if r < t1 then t1 = r end
        end
        return true
    end
    return clip(-dx, ax - x0) and clip(dx, x1 - ax) and clip(-dy, ay - y0) and clip(dy, y1 - ay)
end

--- Offsets for the card walk, nearest first, out to CARD_WALK_RADIUS in steps of CARD_WALK_STEP. Built
--- once: the walk tries them in order and the first clear one wins, so it always finds the closest.
-- Two reaches: the normal one (a card OPENING near the click stays close to it) and a wide one for a
-- card that is being pushed off something it is sitting ON - better to travel across the screen than to
-- stay on top of the work.
local CARD_WALK_STEP, CARD_WALK_RADIUS = 0.01, 0.22
local CARD_WALK_WIDE_STEP, CARD_WALK_WIDE_RADIUS = 0.02, 0.70
local CARD_WALK_OFFSETS = {}
local function cardWalkOffsets(wide)
    local key = wide and "wide" or "near"
    if CARD_WALK_OFFSETS[key] ~= nil then return CARD_WALK_OFFSETS[key] end
    local step = wide and CARD_WALK_WIDE_STEP or CARD_WALK_STEP
    local radius = wide and CARD_WALK_WIDE_RADIUS or CARD_WALK_RADIUS
    local list, n = {}, math.floor(radius / step + 0.5)
    for ix = -n, n do
        for iy = -n, n do
            local dx, dy = ix * step, iy * step
            list[#list + 1] = { dx, dy, dx * dx + dy * dy }
        end
    end
    table.sort(list, function(a, b) return a[3] < b[3] end)
    CARD_WALK_OFFSETS[key] = list
    return list
end

--- Find open ground for a w x h card. Start where a single point would put it (centred just below the
--- cursor) and walk the card outward in small steps, nearest first, out to about a fifth of the
--- screen, taking the first spot with no selected point under it (plus a margin), off the `avoid`
--- rects and off a keep-out around the cursor. Nothing clear within that reach: stay at the start
--- rather than wander off across the screen. Always returns a position.
function placeCardInOpenSpace(pts, w, h, avoid, curX, curY, fromX, fromTop, segs, wide)
    -- `fromX/fromTop` starts the walk at the card's own home instead of below the cursor, so a card
    -- that only needs to step aside moves the least it can - never teleporting to the cursor.
    local startX, startTop
    if fromX ~= nil and fromTop ~= nil then
        startX, startTop = fromX, fromTop
    else
        startX, startTop = belowCursor(w, h, curX, curY)
    end
    if pts == nil or #pts == 0 then return startX, startTop, true end
    local pm = 0.012
    -- Sampled: a 400-point selection does not need every point tested against every step.
    local use, stride = {}, math.max(1, math.floor(#pts / 200))
    for i = 1, #pts, stride do use[#use + 1] = pts[i] end
    local rects = {}
    for _, r in ipairs(avoid or {}) do rects[#rects + 1] = r end
    local cx, cy = curX or g_lastMousePosX, curY or g_lastMousePosY
    if cx ~= nil and cy ~= nil then
        rects[#rects + 1] = { cx - 0.04, cy - 0.07, 0.08, 0.14 }
    end
    local function clearAt(x, top)
        if x < 0 or x + w > 1 or top > 1 or top - h < 0 then return false end
        for _, r in ipairs(rects) do
            if x < r[1] + r[3] and x + w > r[1] and top - h < r[2] + r[4] and top > r[2] then return false end
        end
        for _, p in ipairs(use) do
            if p[1] >= x - pm and p[1] <= x + w + pm and p[2] >= top - h - pm and p[2] <= top + pm then
                return false
            end
        end
        -- The drawn LINES between selected points too: on a sparse run a segment can cross the whole
        -- card without a single point landing inside it.
        if segs ~= nil then
            for _, sg in ipairs(segs) do
                if segmentHitsRect(sg[1], sg[2], sg[3], sg[4], x - pm, top - h - pm, x + w + pm, top + pm) then
                    return false
                end
            end
        end
        return true
    end
    for _, o in ipairs(cardWalkOffsets(wide)) do
        local x, top = startX + o[1], startTop + o[2]
        if clearAt(x, top) then
            return x, top, true
        end
    end
    return startX, startTop, false
end

--- Screen box of the points the active tool is working on (selection, a picked span end, the point
--- being dragged), and whether any of them sits under the given rect (x, y = bottom-left). Returns
--- x0, y0, x1, y1, covered. Sampled, so a huge box selection stays cheap.
function ADFlyoverHud:actionTargetsBox(editor, rx, ry, rw, rh, includeSpan)
    if project == nil then return nil, nil, nil, nil, nil, "" end
    local ids, n = {}, 0
    local function add(id)
        if id ~= nil and n < 400 then n = n + 1; ids[n] = id end
    end
    for _, key in ipairs({ "dragId", "moveSpanFromId", "moveSpanToId", "straightenFromId", "smoothFromId",
        "divideFromId", "groundFromId", "offsetFromId", "sidingAnchorId", "splineFromId", "mergeFromId",
        "lastWaypointId" }) do
        add(editor[key])
    end
    if editor.selection ~= nil then
        for id in pairs(editor.selection) do add(id) end
    end
    -- Move: the points that actually travel - the picked span, the falloff followers while a drag is
    -- live, and the last point moved - so the card also steps clear of where they END UP, not just
    -- of the point that was clicked.
    if type(editor.moveSpanIds) == "table" then
        for id in pairs(editor.moveSpanIds) do add(id) end
    end
    for _, nb in ipairs(editor.dragNeighbours or {}) do add(nb.id) end
    -- (Not moveFocusId: that just follows whichever point the mouse hovers over, so counting it made
    -- the card dodge every point the pointer passed over.)
    for _, id in ipairs(editor.lastMovedIds or {}) do add(id) end
    if includeSpan and editor.spanIds ~= nil then
        for _, id in ipairs(editor.spanIds) do add(id) end
    end
    if includeSpan then add(editor.cardSpawnPointId) end
    -- What the work IS, not where it is on screen: count and a cheap sum of the ids, so the key only
    -- changes when the target set does (panning never changes it).
    local sum = 0
    for i = 1, n do sum = sum + ids[i] * i end
    -- moveDropCount: every drop is new work even when it re-drops the SAME point (same ids, so the
    -- id sum alone would look unchanged and the card would never re-check).
    local key = n .. ":" .. sum .. ":" .. (editor.selectionCount or 0) .. ":" .. (editor.moveDropCount or 0)
    local x0, y0, x1, y1, covered
    local tpts, tsegs, screenOf, inSet = {}, {}, {}, {}
    for i = 1, n do inSet[ids[i]] = true end
    local m = 0.012
    for i = 1, n do
        local wp = ADGraphManager:getWayPointById(ids[i])
        if wp ~= nil then
            local ok, sx, sy, depth = pcall(project, wp.x, wp.y + 0.7, wp.z)
            if ok and sx ~= nil and ADFlyoverEditor.inFrontDepth(depth) and sx >= 0 and sx <= 1 and sy >= 0 and sy <= 1 then
                x0 = x0 and math.min(x0, sx) or sx
                x1 = x1 and math.max(x1, sx) or sx
                y0 = y0 and math.min(y0, sy) or sy
                y1 = y1 and math.max(y1, sy) or sy
                tpts[#tpts + 1] = { sx, sy }
                screenOf[ids[i]] = { sx, sy }
                if sx >= rx - m and sx <= rx + rw + m and sy >= ry - m and sy <= ry + rh + m then
                    covered = true
                end
            end
        end
    end
    -- Line segments between connected selected points, for the card's clearance test.
    for i = 1, n do
        local a, wp = screenOf[ids[i]], ADGraphManager:getWayPointById(ids[i])
        if a ~= nil and wp ~= nil and wp.out ~= nil then
            for _, otherId in pairs(wp.out) do
                local b = inSet[otherId] and screenOf[otherId] or nil
                if b ~= nil then tsegs[#tsegs + 1] = { a[1], a[2], b[1], b[2] } end
            end
        end
    end
    -- Covered also when a drawn LINE crosses the rect, not only when a point lands in it: a moved span
    -- can pass under the card with every one of its points clear of it.
    if not covered and rw > 0 then
        for _, sg in ipairs(tsegs) do
            if segmentHitsRect(sg[1], sg[2], sg[3], sg[4], rx - m, ry - m, rx + rw + m, ry + rh + m) then
                covered = true
                break
            end
        end
    end
    return x0, y0, x1, y1, covered, key, tpts, tsegs
end

--- The Select-mode context menu: a small panel of actions for the clicked point, span, or run,
--- anchored just right of the click so the clicked point stays clear for a second/double click. Its
--- rows are appended to self.rows so the panel's own click routing (isMouseOver / onClick) consumes
--- and dispatches them exactly like the main panel's buttons, and they light up on hover.
function ADFlyoverHud:drawContextMenu(editor)
    -- Cleared each frame; set again only when a menu is actually drawn, so a stale header rect never
    -- keeps capturing drags after the menu is gone.
    self.menuHeadRect, self.menuRect = nil, nil
    local m = editor.ctxMenu
    if m == nil then
        return
    end
    -- Point / span / run menus show only in Select mode. A tool armed from one of them (kind "armed")
    -- keeps the menu state so right-click applies and Esc goes back to it, but its options are on the tool
    -- card, which opens where the menu was - so there is nothing to draw for it here.
    if m.kind == "armed" or editor.tool ~= editor.TOOL.NONE then
        return
    end
    self:ensureOverlays()

    local T = editor.TOOL
    local OP = editor.CONVERT_OP
    local modScale = (ADFlyoverTheme ~= nil and ADFlyoverTheme.scale) or 1
    local uiScale = ((g_gameSettings ~= nil and g_gameSettings:getValue("uiScale")) or 1) * modScale
    local aspect = g_screenAspectRatio or (16 / 9)
    local rowH = self.rowHeight * uiScale * 1.1
    local pad = self.padding
    local colGap = pad * 0.7
    local vGap = pad * 0.4
    -- Sized to the text: two short labels per row.
    local pw = 0.14 * uiScale
    -- Same size as the main panel's text, so the two read as one UI.
    local fontSize = 0.0110 * uiScale

    -- Items. "mbtn" buttons pair into two columns (an unpaired last one spans the row); the rest are
    -- full width. Groups are separated by an "mgap".
    local items = {}
    local function btn(text, action, icon)
        items[#items + 1] = { kind = "mbtn", text = text, action = action, iconCell = icon }
    end
    local function danger(text, action)
        items[#items + 1] = { kind = "mdanger", text = text, action = action }
    end
    local function gap() items[#items + 1] = { kind = "mgap" } end
    local function head(text) items[#items + 1] = { kind = "mhead", text = text } end
    -- Direction and priority each get one button naming the opposite of what is there now, so a
    -- click flips the label; a mix (or nothing to judge) offers both ways.
    local function convertButtons(ids, apply, flipLabel)
        local dir, prio = editor:menuConvertState(ids)
        -- dir nil = no connections among them at all: nothing for a direction button to act on.
        if dir == "two" or dir == "mixed" then btn("make one-way", function() apply(OP.ONEWAY) end) end
        if dir == "one" or dir == "mixed" then btn("make two-way", function() apply(OP.TWOWAY) end) end
        if flipLabel ~= nil and (dir == "one" or dir == "mixed") then btn(flipLabel, function() apply(OP.REVERSE) end) end
        if prio == "primary" or prio == "mixed" then btn("make secondary", function() apply(OP.SECONDARY) end) end
        if prio == "secondary" or prio == "mixed" then btn("make primary", function() apply(OP.PRIMARY) end) end
    end
    if m.kind == "point" then
        head(string.format(TR("point %d"), m.id))
        btn("name...", function() editor:menuName() end, 12)
        btn("move", function() editor:menuArmMove() end, 6)
        btn("connect", function() editor:menuArmDraw() end, 1)
        btn("spline", function() editor:menuArmSpline() end, 2)
        gap()
        convertButtons({ m.id }, function(op) editor:menuConvert(op) end, nil)
        gap()
        danger("delete point", function() editor:menuDelete() end)
    elseif m.kind == "span" then
        head(string.format(TR("span  %d pts"), m.ids ~= nil and #m.ids or 0))
        btn("move", function() editor:menuArmMoveSpan() end, 6)
        btn("straighten", function() editor:menuArmStraighten() end, 8)
        btn("smooth", function() editor:menuArmSmooth() end, 7)
        btn("divide", function() editor:menuArmDivide() end, 9)
        btn("ground", function() editor:menuArmGround() end, 14)
        gap()
        convertButtons(m.ids, function(op) editor:menuConvertSpan(op) end, "flip direction")
        gap()
        danger("delete span", function() editor:menuDeleteSpan() end)
    elseif m.kind == "set" then
        head(string.format(TR("selection  %d pts"), editor.selectionCount))
        btn("move", function() editor:menuArmMoveSelection() end, 6)
        btn("clear", function() editor:menuClearSelection() end)
        gap()
        convertButtons(editor.selection, function(op) editor:menuConvertSelection(op) end, "flip direction")
        gap()
        danger("delete selection", function() editor:menuDeleteSelection() end)
    elseif m.kind == "run" then
        head(string.format(TR("run  %s pts"), tostring(m.count or "?")))
        btn("move", function() editor:menuArmMoveSpan() end, 6)
        btn("straighten", function() editor:menuArmStraighten() end, 8)
        btn("smooth", function() editor:menuArmSmooth() end, 7)
        btn("divide", function() editor:menuArmDivide() end, 9)
        btn("parallel", function() editor:menuArmParallel() end, 4)
        btn("ground", function() editor:menuArmGround() end, 14)
        gap()
        convertButtons(m.ids or m.runSet, function(op) editor:menuConvertRun(op) end, "flip direction")
        gap()
        danger("delete run", function() editor:menuDeleteRun() end)
    end

    -- Localize every label and toggle value in one place, before layout so widths measure the text
    -- that is actually drawn. The headers were already localized as they were built (they carry
    -- formatted ids), so TR passes them through unchanged; dynamic values (the numbers) are not keys.
    for _, item in ipairs(items) do
        if item.text ~= nil then item.text = TR(item.text) end
        if item.value ~= nil then item.value = TR(item.value) end
    end

    -- Lines: a header, a gap, a full-width row, or a pair of half-width buttons.
    local lines = {}
    do
        local i = 1
        while i <= #items do
            local it = items[i]
            if it.kind == "mbtn" then
                local nxt = items[i + 1]
                if nxt ~= nil and nxt.kind == "mbtn" then
                    lines[#lines + 1] = { cells = { it, nxt }, h = rowH + vGap }
                    i = i + 2
                else
                    lines[#lines + 1] = { cells = { it }, full = true, h = rowH + vGap }
                    i = i + 1
                end
            elseif it.kind == "mhead" then
                lines[#lines + 1] = { cells = { it }, bleed = true, h = rowH * 0.9 + vGap }
                i = i + 1
            elseif it.kind == "mgap" then
                lines[#lines + 1] = { gap = true, h = vGap * 1.5 }
                i = i + 1
            else
                lines[#lines + 1] = { cells = { it }, full = true, h = rowH + vGap }
                i = i + 1
            end
        end
    end
    local ph = pad
    for _, ln in ipairs(lines) do ph = ph + ln.h end

    -- Position. Armed opens beside the click; point/span/run below the selection they act on. Either
    -- is then held (m.placeX) - including wherever the player drags it by the header - and dropped with
    -- the menu, never saved: a menu belongs to one selection.
    local menuGapX, menuGapY = 0.014, 0.02
    local x = math.max(0, math.min(1 - pw, (m.sx or 0.5) + menuGapX))
    local top = math.max(ph, math.min(1, (m.sy or 0.5) + menuGapY + ph))
    if m.placeX == nil then
        local bx0, by0, bx1, by1, bpts, bsegs = menuSelectionBox(m)
        if bx0 ~= nil then
            local avoid = {}
            if self.frameW ~= nil and self.frameW > 0 then
                avoid[#avoid + 1] = { self.frameX, self.frameY, self.frameW, self.frameH }
            end
            -- Not the tool card: a selection menu only exists in Select mode, where there is no card.
            -- Same walk as the tool card: start just below the cursor and step outward to the nearest
            -- spot with no selected point under it, so the menu lands in the open ground inside a
            -- curve rather than hugging the line.
            local wx, wy, found = placeCardInOpenSpace(bpts, pw, ph, avoid, m.sx, m.sy, nil, nil, bsegs)
            m.placeX, m.placeTop = wx, wy
        end
    end
    if m.placeX ~= nil then
        x, top = m.placeX, m.placeTop
    end
    x = math.max(0, math.min(1 - pw, x))
    top = math.max(ph, math.min(1, top))
    self.menuRect = { x = x, y = top - ph, w = pw, h = ph }
    local mx, my = editor.mouseX, editor.mouseY

    local edge = 0.0025
    -- Layer 4 (the draw-order rule): covers what is under it, and the gaps between its buttons take
    -- the click instead of passing it to the corner panel or the world underneath.
    hudCover(4, x - edge, top - ph - edge, pw + edge * 2, ph + edge * 2)
    table.insert(self.rows, { x = x - edge, y = top - ph - edge, w = pw + edge * 2, h = ph + edge * 2, blocker = true })
    fillRole(self.borderOverlay, x - edge, top - ph - edge, pw + edge * 2, ph + edge * 2,
        "cardBorder", 0.98)
    fillRoleSolid(self.background, x, top - ph, pw, ph, "cardBg")

    local halfW = (pw - pad * 2 - colGap) * 0.5
    local function inside(cx, cy, cw, ch)
        return mx ~= nil and mx >= cx and mx <= cx + cw and my >= cy and my <= cy + ch
    end

    local y = top - pad * 0.5
    for _, ln in ipairs(lines) do
        if not ln.gap then
            for ci, item in ipairs(ln.cells) do
                local cx, cw, ch
                if ln.bleed then
                    cx, cw, ch = x, pw, rowH * 0.9
                elseif ln.full then
                    cx, cw, ch = x + pad, pw - pad * 2, rowH
                else
                    cw, ch = halfW, rowH
                    cx = x + pad + (ci - 1) * (halfW + colGap)
                end
                local cy = y - ch
                item.x, item.y, item.w, item.h = cx, cy, cw, ch
                -- Registered up front so any stepper buttons drawn for it land AFTER it in self.rows;
                -- isMouseOver scans back-to-front, so the buttons on top then win the click over the row.
                table.insert(self.rows, item)
                local hovered = inside(cx, cy, cw, ch)
                local textY = cy + (ch - fontSize) * 0.5
                local be = 0.0016

                if item.kind == "mhead" then
                    -- The drag handle, styled like the card's own header strip.
                    fillRole(self.headerOverlay, cx, cy, cw, ch, "headerBg", 1)
                    labelRole(cx + pad * 2, cy + (ch - fontSize * 0.95) * 0.5, fontSize * 0.95, item.text, "headerText")
                    self.menuHeadRect = { x = cx, y = cy, w = cw, h = ch }
                elseif item.kind == "mdanger" then
                    -- A translucent red wash on hover keeps the "this deletes" cue without a dedicated role.
                    fillRole(self.borderOverlay, cx - be, cy - be, cw + be * 2, ch + be * 2, "danger", hovered and 0.9 or 0.45)
                    fillRole(self.rowOverlay, cx, cy, cw, ch, hovered and "danger" or "toolBg", hovered and 0.30 or 0.9)
                    -- Translated labels can run longer than a half-width button: shrink to fit.
                    local t, s = self:fitToWidth(item.text, fontSize, cw - pad * 2)
                    labelRole(cx + cw * 0.5, textY + (fontSize - s) * 0.5, s, t, "danger", 1, RenderText.ALIGN_CENTER)
                else
                    -- mbtn / mfull: a plated, bordered button like the toolbar's, icon on the left when
                    -- the action is a tool, label centred otherwise.
                    fillRole(self.borderOverlay, cx - be, cy - be, cw + be * 2, ch + be * 2, hovered and "hoverBorder" or "toolBorder", 0.9)
                    fillRole(self.rowOverlay, cx, cy, cw, ch, hovered and "hoverBg" or "toolBg", 0.95)
                    if item.iconCell ~= nil then
                        local ih = ch * 0.66
                        local iw = ih / aspect
                        local tr, tg, tb = ADFlyoverTheme:rgb("bodyText")
                        self:renderIcon(item.iconCell, cx + pad * 1.2, cy + (ch - ih) * 0.5, iw, ih, tr, tg, tb, 1)
                        local t, s = self:fitToWidth(item.text, fontSize, cw - iw - pad * 3)
                        labelRole(cx + cw * 0.5 + iw * 0.5, textY + (fontSize - s) * 0.5, s, t, "bodyText", 1, RenderText.ALIGN_CENTER)
                    else
                        local t, s = self:fitToWidth(item.text, fontSize, cw - pad * 2)
                        labelRole(cx + cw * 0.5, textY + (fontSize - s) * 0.5, s, t, "bodyText", 1, RenderText.ALIGN_CENTER)
                    end
                end
            end
        end
        y = y - ln.h
    end
end

-- ---------------------------------------------------------------------------------------------
-- The standalone settings dialog: a modal popup for scale + theme + accent + per-role colour, with
-- reset and close. It draws over the editor, dims everything behind it, and owns every click and
-- wheel notch while it is up (the editor routes input to dialogClick/dialogWheel). It matches the
-- panel - the theme's own palette, at the theme's scale; the reset key/FlyoverResetTheme command are
-- the theme-independent recovery path if a colour ever makes things unreadable.
-- ---------------------------------------------------------------------------------------------

--- One numeric/cycle field: "label ........ value (-)(+)", themed, hit-rows into dialogRows.
function ADFlyoverHud:drawDialogField(item, x, y, w, h, fontSize, pad, mx, my)
    local aspect = g_screenAspectRatio or (16 / 9)
    local textY = y + (h - fontSize) * 0.5
    fillRole(self.rowOverlay, x, y, w, h, "toolBg", 0.95)
    labelRole(x + pad * 1.5, textY, fontSize, TR(item.text), "bodyText")

    if item.editing then
        labelRole(x + w - pad * 1.5, textY, fontSize, item.value or "", "headerText", 1, RenderText.ALIGN_RIGHT)
        table.insert(self.dialogRows, { x = x, y = y, w = w, h = h, action = item.action })
        return
    end

    local bh = h * 0.74
    local by = y + (h - bh) * 0.5
    local bw = math.max(bh / aspect, 0.016)
    local plusX = x + w - pad - bw
    local minusX = plusX - bw - pad * 0.6

    local function button(bx, glyph, dir)
        local hov = mx ~= nil and mx >= bx and mx <= bx + bw and my >= by and my <= by + bh
        fillRole(self.borderOverlay, bx - 0.0016, by - 0.0016, bw + 0.0032, bh + 0.0032, "stepperBorder", 0.7)
        fillRole(self.rowOverlay, bx, by, bw, bh, hov and "hoverBg" or "stepperBg", 1)
        labelRole(bx + bw * 0.5, textY, fontSize, glyph, "stepperText", hov and 1 or 0.85, RenderText.ALIGN_CENTER)
        table.insert(self.dialogRows, { x = bx, y = by, w = bw, h = bh,
            action = function() if item.stepAction then item.stepAction(dir) end end })
    end
    button(minusX, "-", -1)
    button(plusX, "+", 1)
    labelRole(minusX - pad * 0.8, textY, fontSize, TR(item.value or "-"), "valueText", 1, RenderText.ALIGN_RIGHT)

    -- The label/value area: click cycles/edits, wheel over it steps. Shrunk so it does not swallow the
    -- stepper clicks (dialogRows is scanned back-to-front, and this row is added after the buttons).
    table.insert(self.dialogRows, { x = x, y = y, w = math.max(0, minusX - x - pad * 0.4), h = h,
        action = item.action, stepAction = item.stepAction })
end

function ADFlyoverHud:drawSettingsDialog(editor)
    self:ensureOverlays()
    self.dialogRows = {}
    local T = ADFlyoverTheme

    -- Matches the panel: the game UI scale times the mod scale, and (below) the theme's own colours.
    local uiScale = (((g_gameSettings ~= nil and g_gameSettings:getValue("uiScale")) or 1)) * ((T.scale) or 1)
    local W = 0.34 * uiScale
    local rowH = 0.030 * uiScale
    local pad = 0.008 * uiScale
    local fontSize = 0.013 * uiScale
    local headH = rowH * 1.4
    local mx, my = editor.mouseX, editor.mouseY

    -- Backdrop over the whole screen: dims the world/panel and (via dialogClick) eats stray clicks.
    fillC(self.background, 0, 0, 1, 1, DLG.backdrop, 0.5)
    fillC(self.background, 0, 0, 1, 1, DLG.backdrop, 0.5)

    local items = {}
    local function push(t) items[#items + 1] = t end
    push({ kind = "title" })
    push({ kind = "section", text = "DISPLAY" })
    do
        local editing = editor.editing ~= nil and editor.editing.label == "ui scale"
        push({ kind = "field", text = "ui scale",
            value = editing and (editor.editing.buffer .. "_") or string.format("%.2f x", T.scale),
            editing = editing,
            action = function()
                editor:beginEditNumber({ label = "ui scale", unit = "x",
                    get = function() return T.scale end,
                    apply = function(v) return editor:applyThemeScale(v) end,
                    step = function(d) editor:stepThemeScale(d) end })
            end,
            stepAction = function(d) editor:stepThemeScale(d) end })
    end
    do
        local editing = editor.editing ~= nil and editor.editing.label == "line weight"
        push({ kind = "field", text = "line weight",
            value = editing and (editor.editing.buffer .. "_") or string.format("%.1f", T.lineWeight),
            editing = editing,
            action = function()
                editor:beginEditNumber({ label = "line weight", unit = "",
                    get = function() return T.lineWeight end,
                    apply = function(v) return editor:applyLineWeight(v) end,
                    step = function(d) editor:stepLineWeight(d) end })
            end,
            stepAction = function(d) editor:stepLineWeight(d) end })
    end
    push({ kind = "field", text = "tool card",
        value = ADFlyoverSettings.get("toolCardStatic") and "stays put" or "follows work",
        action = function() ADFlyoverSettings.cycle("toolCardStatic", 1) end,
        stepAction = function(d) ADFlyoverSettings.cycle("toolCardStatic", d) end })
    push({ kind = "field", text = "camera through buildings",
        value = TR(ADFlyoverSettings.get("cameraThroughBuildings") and "on" or "off"),
        action = function() editor:toggleCameraThroughBuildings() end,
        stepAction = function() editor:toggleCameraThroughBuildings() end })
    push({ kind = "note", text = "on: the camera flies under roofs, to place points inside sheds" })
    push({ kind = "field", text = "height slice (G)",
        value = TR(ADFlyoverSettings.get("heightSlice") and "on" or "off"),
        action = function() editor:toggleHeightSlice() end,
        stepAction = function() editor:toggleHeightSlice() end })
    do
        local editing = editor.editing ~= nil and editor.editing.label == "slice on foot"
        local function set(v)
            ADFlyoverSettings.setValue("heightSliceOnFoot", v)
            editor.sliceVehicleMs = nil
            return true
        end
        push({ kind = "field", text = "slice height on foot",
            value = editing and (editor.editing.buffer .. "_") or string.format("%.1f m", ADFlyoverSettings.get("heightSliceOnFoot")),
            editing = editing,
            action = function()
                editor:beginEditNumber({ label = "slice on foot", unit = "m",
                    get = function() return ADFlyoverSettings.get("heightSliceOnFoot") end, apply = set,
                    step = function(d) set(ADFlyoverSettings.get("heightSliceOnFoot") + d * 0.5) end })
            end,
            stepAction = function(d) set(ADFlyoverSettings.get("heightSliceOnFoot") + d * 0.5) end })
    end
    push({ kind = "note", text = "slice: looks straight down and hides roofs and trees over your vehicle's height" })
    push({ kind = "section", text = "THEME" })
    push({ kind = "field", text = "theme", value = (T.PRESET_NAMES[T.preset] or T.preset),
        action = function() editor:cycleThemePreset(1) end,
        stepAction = function(d) editor:cycleThemePreset(d) end })
    push({ kind = "field", text = "accent", value = T:accentName(),
        action = function() editor:cycleThemeAccent(1) end,
        stepAction = function(d) editor:cycleThemeAccent(d) end })

    -- Advanced: hand-tune one role's R/G/B - the same controls as the in-panel advanced editor.
    push({ kind = "section", text = "ADVANCED - PER-ROLE COLOUR" })
    local roleKey, roleLabel = editor:currentEditRole()
    local overridden = roleKey ~= nil and T.overrides[roleKey] ~= nil
    push({ kind = "field", text = "role", value = roleLabel or "-",
        action = function() editor:cycleEditRole(1) end,
        stepAction = function(d) editor:cycleEditRole(d) end })
    push({ kind = "swatch", role = roleKey, value = roleKey ~= nil and T:hexOf(roleKey) or "",
        text = overridden and "current (custom)" or "current" })
    for _, cc in ipairs({ { "R", 1 }, { "G", 2 }, { "B", 3 } }) do
        local chLabel, idx = cc[1], cc[2]
        local editingCh = editor.editing ~= nil and editor.editing.label == ("dlg colour " .. chLabel)
        push({ kind = "field", text = chLabel,
            value = editingCh and (editor.editing.buffer .. "_") or tostring(editor:roleChannel255(idx)),
            editing = editingCh,
            action = function()
                editor:beginEditNumber({ label = "dlg colour " .. chLabel, unit = "",
                    get = function() return editor:roleChannel255(idx) end,
                    apply = function(v) return editor:setRoleChannel255(idx, v) end,
                    step = function(d) editor:stepRoleChannel(idx, d) end })
            end,
            stepAction = function(d) editor:stepRoleChannel(idx, d) end })
    end
    if overridden then
        push({ kind = "button", text = "clear this colour", action = function() editor:clearEditRole() end })
    end

    push({ kind = "section", text = "LAUNCH BUTTON" })
    push({ kind = "field", text = "on AutoDrive HUD",
        value = ADFlyoverSettings.get("launchButtonHidden") and "hidden" or "shown",
        action = function() ADFlyoverSettings.cycle("launchButtonHidden", 1) end,
        stepAction = function(d) ADFlyoverSettings.cycle("launchButtonHidden", d) end })
    push({ kind = "field", text = "position", value = tostring(ADFlyoverSettings.get("launchButtonPosition")),
        action = function() ADFlyoverSettings.cycle("launchButtonPosition", 1) end,
        stepAction = function(d) ADFlyoverSettings.cycle("launchButtonPosition", d) end })

    if editor.roadRunsSettingsItems ~= nil then editor:roadRunsSettingsItems(push) end

    push({ kind = "section", text = "BETA" })
    push({ kind = "field", text = "junction tool",
        value = ADFlyoverSettings.get("junctionBeta") and "on" or "off",
        action = function() editor:toggleJunctionBeta() end,
        stepAction = function() editor:toggleJunctionBeta() end })
    push({ kind = "note", text = "still being finished: clear and build plain X and T road junctions" })

    push({ kind = "section", text = "DEBUG" })
    push({ kind = "field", text = "verbose logging",
        value = ADFlyoverSettings.get("flyoverDebugLogging") and "on" or "off",
        action = function() ADFlyoverSettings.cycle("flyoverDebugLogging", 1) end,
        stepAction = function(d) ADFlyoverSettings.cycle("flyoverDebugLogging", d) end })
    push({ kind = "note", text = "off by default - routine click/action lines bloat log.txt over a "
        .. "long session; warnings and errors always log regardless" })

    push({ kind = "gap" })
    push({ kind = "button", text = "reset all to default", action = function() editor:resetTheme() end })
    push({ kind = "button", text = "close", style = "accent", action = function() editor:closeSettingsDialog() end })
    push({ kind = "note", text = "changes apply live and save automatically  -  Esc to close" })

    local function itemH(it)
        if it.kind == "title" then return headH
        elseif it.kind == "gap" then return rowH * 0.4
        elseif it.kind == "section" or it.kind == "note" then return rowH * 0.85
        else return rowH end
    end
    -- The title stays put; everything under it scrolls. The height is CAPPED to the screen so a big
    -- UI scale (the game's times ours) cannot push the top or bottom off it (issue 28); the wheel
    -- then scrolls the page instead of stepping the field under the cursor, so reaching the bottom
    -- does not quietly change settings on the way.
    local titleH = itemH(items[1])
    local contentH = 0
    for i = 2, #items do contentH = contentH + itemH(items[i]) end
    local margin = 0.02
    local visibleH = math.min(contentH, math.max(rowH * 3, 1 - margin * 2 - pad * 2 - titleH))
    local maxScroll = math.max(0, contentH - visibleH)
    local scroll = math.max(0, math.min(editor.settingsScroll or 0, maxScroll))
    editor.settingsScroll = scroll
    self.dialogMaxScroll = maxScroll
    local h = pad * 2 + titleH + visibleH

    local x = 0.5 - W * 0.5
    local top = 0.5 + h * 0.5
    -- Backdrop stays a fixed dark dim (not a theme colour) so it darkens the world behind whatever
    -- the theme; everything else below is the theme's own palette, at the theme's scale.
    local edge = 0.0028
    fillRole(self.borderOverlay, x - edge, top - h - edge, W + edge * 2, h + edge * 2, "cardBorder", 1)
    fillRoleSolid(self.background, x, top - h, W, h, "panelBg")

    -- Rows fully outside the viewport are skipped (no partial clipping, same as the help card), and
    -- so are their click targets.
    local viewTop = top - pad - titleH
    local viewBottom = viewTop - visibleH
    local cursor = -titleH
    for i, it in ipairs(items) do
        local ih = itemH(it)
        local y
        if i == 1 then
            y = top - pad - ih
        else
            y = viewTop - (cursor - scroll) - ih
        end
        cursor = cursor + ih
        local visible = i == 1 or (y >= viewBottom - 0.0002 and y + ih <= viewTop + 0.0002)
        local textY = y + (ih - fontSize) * 0.5
        if not visible then
            -- scrolled out of view
        elseif it.kind == "title" then
            fillRole(self.headerOverlay, x, y, W, ih, "headerBg", 1)
            local titleText = TR("FLYOVER EDITOR")
            labelRole(x + pad * 2, textY, fontSize, titleText, "headerText")
            local tw = getTextWidth ~= nil and getTextWidth(fontSize, titleText) or 0
            local ver = TR("settings") .. "  v" .. ((ADFlyoverPrelude ~= nil and ADFlyoverPrelude.BUILD) or "?")
            labelRole(x + pad * 2 + tw + pad * 1.5, y + (ih - fontSize * 0.72) * 0.5, fontSize * 0.72, ver, "mutedText")
            local xw = ih
            local xbx = x + W - xw
            local hov = mx ~= nil and mx >= xbx and mx <= xbx + xw and my >= y and my <= y + ih
            labelRole(xbx + xw * 0.5, textY, fontSize, "X", hov and "headerText" or "mutedText", 1, RenderText.ALIGN_CENTER)
            table.insert(self.dialogRows, { x = xbx, y = y, w = xw, h = ih,
                action = function() editor:closeSettingsDialog() end })
        elseif it.kind == "section" then
            labelRole(x + pad * 2, y + (ih - fontSize * 0.82) * 0.5, fontSize * 0.82, TR(it.text), "sectionText")
        elseif it.kind == "note" then
            labelRole(x + pad * 2, y + (ih - fontSize * 0.8) * 0.5, fontSize * 0.8, TR(it.text), "mutedText")
        elseif it.kind == "gap" then
            -- spacer only
        elseif it.kind == "swatch" then
            local chip = ih * 0.7
            local chipW = chip / (g_screenAspectRatio or (16 / 9))
            local cx = x + pad * 2
            local cy = y + (ih - chip) * 0.5
            fillRole(self.borderOverlay, cx - 0.0014, cy - 0.0014, chipW + 0.0028, chip + 0.0028, "cardBorder", 0.9)
            if it.role ~= nil then fillRole(self.rowOverlay, cx, cy, chipW, chip, it.role, 1) end
            labelRole(cx + chipW + pad * 1.6, textY, fontSize * 0.9, TR(it.text), "mutedText")
            if it.value ~= nil and it.value ~= "" then
                labelRole(x + W - pad * 2, textY, fontSize * 0.9, it.value, "valueText", 1, RenderText.ALIGN_RIGHT)
            end
        elseif it.kind == "field" then
            self:drawDialogField(it, x + pad, y, W - pad * 2, ih, fontSize, pad, mx, my)
        elseif it.kind == "button" then
            local bx0, bw0 = x + pad, W - pad * 2
            local hov = mx ~= nil and mx >= bx0 and mx <= bx0 + bw0 and my >= y and my <= y + ih
            local accent = it.style == "accent"
            fillRole(self.rowOverlay, bx0, y, bw0, ih, accent and "accent" or (hov and "hoverBg" or "toolBg"), 1)
            labelRole(x + W * 0.5, textY, fontSize, TR(it.text), accent and "accentText" or "bodyText", 1, RenderText.ALIGN_CENTER)
            table.insert(self.dialogRows, { x = bx0, y = y, w = bw0, h = ih, action = it.action })
        end
    end

    -- scrollbar on the right edge of the viewport when there is more than fits
    if maxScroll > 0 then
        local sbW = 0.003 * uiScale
        local sbX = x + W - sbW - pad * 0.3
        fillRole(self.rowOverlay, sbX, viewBottom, sbW, visibleH, "toolBg", 0.9)
        local thumbH = math.max(rowH * 0.8, visibleH * (visibleH / contentH))
        local thumbTopY = viewTop - (scroll / maxScroll) * (visibleH - thumbH)
        fillRole(self.rowOverlay, sbX, thumbTopY - thumbH, sbW, thumbH, "accent", 0.9)
    end
end

--- Modal click: back-to-front over dialogRows so a stepper on top wins over the field beneath it.
--- Always returns true - the dialog swallows every click, including ones that miss (the backdrop).
function ADFlyoverHud:dialogClick(mx, my)
    if self.dialogRows ~= nil then
        for i = #self.dialogRows, 1, -1 do
            local r = self.dialogRows[i]
            if mx >= r.x and mx <= r.x + r.w and my >= r.y and my <= r.y + r.h then
                if r.action ~= nil then r.action() end
                return true
            end
        end
    end
    return true
end

--- Modal wheel: scrolls the settings page when it is taller than fits, otherwise steps whichever
--- field the cursor is over. Always consumes, so nothing zooms behind.
function ADFlyoverHud:dialogWheel(mx, my, step, editor)
    if editor ~= nil and editor.dialogOpen and (self.dialogMaxScroll or 0) > 0 then
        editor.settingsScroll = math.max(0, (editor.settingsScroll or 0) - step * 0.06)
        return true
    end
    if self.dialogRows ~= nil and mx ~= nil then
        for i = #self.dialogRows, 1, -1 do
            local r = self.dialogRows[i]
            if r.stepAction ~= nil and mx >= r.x and mx <= r.x + r.w and my >= r.y and my <= r.y + r.h then
                r.stepAction(step)
                return true
            end
        end
    end
    return true
end

-- ---------------------------------------------------------------------------------------------
-- Contextual help: a themed panel beside the editor showing the current tool's help (from Help.lua),
-- following the tool as you switch. Non-modal - it takes no input; a full-frame blocker row just
-- stops a click on it reaching the world underneath. Toggled by the "?" header button and the / key.
-- ---------------------------------------------------------------------------------------------
function ADFlyoverHud:drawHelp(editor)
    if ADFlyoverHelp == nil or ADFlyoverHelp.tools == nil then return end
    self:ensureOverlays()
    local T = ADFlyoverTheme

    local key = (editor.tool == editor.TOOL.NONE) and "select" or editor.TOOL_NAMES[editor.tool]
    local help = ADFlyoverHelp.tools[key]
    if help == nil then return end

    local uiScale = (((g_gameSettings ~= nil and g_gameSettings:getValue("uiScale")) or 1)) * ((T.scale) or 1)
    local W = 0.30 * uiScale
    local rowH = 0.019 * uiScale
    local pad = 0.006 * uiScale
    local fontSize = 0.0105 * uiScale
    local headH = rowH * 1.5
    local footH = rowH * 1.35

    -- Reset the scroll to the top when the page (tool) changes, so switching tools does not leave the
    -- new page opened part way down.
    if self.helpToolShown ~= key then
        self.helpToolShown = key
        editor.helpScroll = 0
    end

    local lines = {}
    local function line(kind, text) lines[#lines + 1] = { kind = kind, text = text } end
    -- Localized when a translation exists, English otherwise. The summary comes from one localized
    -- string, the what / how / controls prose from the locale's help sections; all are wrapped to this
    -- (narrower) panel's width so German breaks to fit. Headers localize too.
    local sumLines = ADFlyoverLocale ~= nil and ADFlyoverLocale.summaryLines(key, help.summary, 42) or help.summary
    for _, l in ipairs(sumLines) do line("summary", l) end
    local function section(header, skey, src)
        if src == nil then return end
        local body = ADFlyoverLocale ~= nil and ADFlyoverLocale.helpSection(key, skey, src, 42) or src
        if #body == 0 then return end
        line("gap", "")
        line("section", TR(header))
        for _, l in ipairs(body) do line("body", l) end
    end
    section("WHAT IT DOES", "what", help.what)
    section("HOW TO USE IT", "how", help.how)
    section("CONTROLS", "controls", help.controls)

    local mx, my = editor.mouseX, editor.mouseY

    local contentH = 0
    for _, l in ipairs(lines) do
        contentH = contentH + ((l.kind == "gap") and rowH * 0.4 or rowH)
    end

    -- To the right of the editor panel (so it does not cover the tools), top aligned with the panel,
    -- grown down. The height is CAPPED so the whole card - header, body and footer - fits on screen and
    -- the "browse the full manual" button is always reachable; the body scrolls (wheel over it) when
    -- the page is longer than fits. This is what stopped the long pages (Select's) from pushing the
    -- footer button off the bottom where it could not be clicked.
    local panelW = self.width * uiScale
    local x = math.max(0.006, math.min(self.posX + panelW + 0.015, 1 - W - 0.006))
    local top = math.min(1, math.max(0.30, self.topY))
    local maxContentH = math.max(rowH * 3, top - 0.02 - headH - footH - pad * 4)
    local visibleH = math.min(contentH, maxContentH)
    local maxScroll = math.max(0, contentH - visibleH)
    local scroll = math.max(0, math.min(editor.helpScroll or 0, maxScroll))
    editor.helpScroll = scroll

    local h = headH + pad + visibleH + pad + footH + pad

    local edge = 0.0025
    fillRole(self.borderOverlay, x - edge, top - h - edge, W + edge * 2, h + edge * 2, "cardBorder", 0.96)
    fillRoleSolid(self.background, x, top - h, W, h, "cardBg")
    -- Whole-card blocker (stops a click reaching the world) and the wheel target for scrolling.
    self.helpRect = { x = x, y = top - h, w = W, h = h }
    hudCover(3, x - edge, top - h - edge, W + edge * 2, h + edge * 2)
    table.insert(self.rows, { x = x - edge, y = top - h - edge, w = W + edge * 2, h = h + edge * 2, blocker = true })

    local y = top - pad - headH
    fillRole(self.headerOverlay, x, y, W, headH, "headerBg", 1)
    labelRole(x + pad * 1.5, y + (headH - fontSize) * 0.5, fontSize, TR(help.name or "?") .. "  -  " .. TR("help"), "headerText")
    local cap = editor:toolKeyLabel(editor.tool)
    if cap ~= nil and cap ~= "" then
        labelRole(x + W - pad * 1.5, y + (headH - fontSize * 0.8) * 0.5, fontSize * 0.8, "key " .. cap,
            "mutedText", 1, RenderText.ALIGN_RIGHT)
    end

    -- content viewport [viewBottom, viewTop], scrolled; lines fully outside it are skipped (same as the
    -- manual, so the edges stay clean with no partial clipping).
    local viewTop = y - pad
    local viewBottom = viewTop - visibleH
    local cursor = 0
    for _, l in ipairs(lines) do
        local ih = (l.kind == "gap") and rowH * 0.4 or rowH
        local lineTopY = viewTop - (cursor - scroll)
        local lineBottomY = lineTopY - ih
        if lineBottomY >= viewBottom - 0.0002 and lineTopY <= viewTop + 0.0002 then
            local ty = lineBottomY + (ih - fontSize) * 0.5
            -- Translated lines are wrapped by character count; a language with wider letters
            -- (Cyrillic) can still come out a little wide, so shrink any line that would overrun.
            local textW = W - pad * 3.5
            if l.kind == "summary" then
                local t, s = self:fitToWidth(l.text, fontSize, textW)
                labelRole(x + pad * 1.5, ty, s, t, "bodyText")
            elseif l.kind == "section" then
                labelRole(x + pad * 1.5, ty, fontSize * 0.82, l.text, "sectionText")
            elseif l.kind == "body" then
                local t, s = self:fitToWidth(l.text, fontSize * 0.92, textW)
                labelRole(x + pad * 1.5, ty, s, t, "mutedText")
            end
        end
        cursor = cursor + ih
    end

    -- scrollbar on the right edge of the viewport when there is more than fits
    if maxScroll > 0 then
        local sbW = 0.003 * uiScale
        local sbX = x + W - sbW - pad * 0.4
        fillRole(self.rowOverlay, sbX, viewBottom, sbW, visibleH, "toolBg", 0.9)
        local thumbH = math.max(rowH * 0.8, visibleH * (visibleH / contentH))
        local frac = maxScroll > 0 and (scroll / maxScroll) or 0
        local thumbTopY = viewTop - frac * (visibleH - thumbH)
        fillRole(self.rowOverlay, sbX, thumbTopY - thumbH, sbW, thumbH, "accent", 0.9)
    end

    -- Footer: open the full browsable manual. Fixed below the viewport (not the scrolled content), so
    -- it is always on screen and clickable. Added to self.rows after the blocker so the back-to-front
    -- scan finds this button first over its area.
    y = viewBottom - pad - footH
    local fhov = mx ~= nil and mx >= x + pad and mx <= x + W - pad and my >= y and my <= y + footH
    fillRole(self.rowOverlay, x + pad, y + footH * 0.14, W - pad * 2, footH * 0.72, fhov and "hoverBg" or "toolBg", 1)
    labelRole(x + W * 0.5, y + (footH - fontSize) * 0.5, fontSize * 0.92, TR("browse the full manual  >"),
        "bodyText", 1, RenderText.ALIGN_CENTER)
    table.insert(self.rows, { x = x + pad, y = y, w = W - pad * 2, h = footH,
        action = function() editor:openManual() end })
end

-- ---------------------------------------------------------------------------------------------
-- The browsable manual: a modal that pages through the General reference (page 1) and every tool
-- (ADFlyoverHelp.ORDER). Reuses the modal input path - it populates self.dialogRows, so dialogClick
-- and dialogWheel handle its buttons. Prev / Next buttons, the arrow keys, the X, and Esc navigate.
-- ---------------------------------------------------------------------------------------------
function ADFlyoverHud:drawManual(editor)
    if ADFlyoverHelp == nil or ADFlyoverHelp.tools == nil then return end
    self:ensureOverlays()
    self.dialogRows = {}
    local T = ADFlyoverTheme

    local order = ADFlyoverHelp.ORDER or {}
    local pageCount = #order + 1
    local idx = editor.manualIndex or 1
    if idx < 1 then idx = 1 elseif idx > pageCount then idx = pageCount end
    editor.manualIndex = idx

    local uiScale = (((g_gameSettings ~= nil and g_gameSettings:getValue("uiScale")) or 1)) * ((T.scale) or 1)
    local W = 0.42 * uiScale
    local rowH = 0.019 * uiScale
    local pad = 0.008 * uiScale
    local fontSize = 0.0115 * uiScale
    local headH = rowH * 1.5
    local footH = rowH * 1.4
    local mx, my = editor.mouseX, editor.mouseY

    fillC(self.background, 0, 0, 1, 1, DLG.backdrop, 0.5)
    fillC(self.background, 0, 0, 1, 1, DLG.backdrop, 0.5)

    local title
    local lines = {}
    local function line(kind, text) lines[#lines + 1] = { kind = kind, text = text } end
    if idx == 1 then
        title = TR("General reference")
        local g = ADFlyoverHelp.general
        if g ~= nil then
            local gSum = ADFlyoverLocale ~= nil and ADFlyoverLocale.generalSummary(g.summary) or g.summary
            if gSum ~= nil then
                for _, l in ipairs(ADFlyoverLocale ~= nil and ADFlyoverLocale.wrap(gSum, 46) or { gSum }) do
                    line("summary", l)
                end
            end
            local secs
            if ADFlyoverLocale ~= nil then
                secs = ADFlyoverLocale.generalSections(g.sections, 46)
            else
                secs = {}
                for _, sec in ipairs(g.sections or {}) do
                    secs[#secs + 1] = { title = string.upper(sec.title or ""), lines = sec.lines or {} }
                end
            end
            for _, sec in ipairs(secs) do
                line("gap", "")
                line("section", sec.title)
                for _, l in ipairs(sec.lines) do line("body", l) end
            end
        end
    else
        local toolKey = order[idx - 1]
        local help = ADFlyoverHelp.tools[toolKey]
        if help == nil then return end
        title = TR(help.name or "?") .. "  -  " .. TR(help.group or "")
        local sumLines = ADFlyoverLocale ~= nil and ADFlyoverLocale.summaryLines(toolKey, help.summary, 48) or (help.summary or {})
        for _, l in ipairs(sumLines) do line("summary", l) end
        -- what / how / controls: localized (wrapped to width in the section's style) when a German
        -- translation exists, else the bundled English lines. Headers localize too.
        local function section(header, key, src)
            if src == nil then return end
            local body = ADFlyoverLocale ~= nil and ADFlyoverLocale.helpSection(toolKey, key, src, 46) or src
            if #body == 0 then return end
            line("gap", "")
            line("section", TR(header))
            for _, l in ipairs(body) do line("body", l) end
        end
        section("WHAT IT DOES", "what", help.what)
        section("HOW TO USE IT", "how", help.how)
        section("CONTROLS", "controls", help.controls)
    end

    local contentH = 0
    for _, l in ipairs(lines) do
        contentH = contentH + ((l.kind == "gap") and rowH * 0.4 or rowH)
    end

    -- Cap the panel to the screen and scroll the body if it does not fit. maxContentH is what is left
    -- for the body after the title bar, footer and paddings, in a panel at most ~0.9 of the screen.
    local maxContentH = math.max(rowH * 3, 0.9 - headH - footH - pad * 4)
    local visibleH = math.min(contentH, maxContentH)
    local maxScroll = math.max(0, contentH - visibleH)
    local scroll = math.max(0, math.min(editor.manualScroll or 0, maxScroll))
    editor.manualScroll = scroll

    local h = headH + pad + visibleH + pad + footH + pad
    local x = 0.5 - W * 0.5
    local top = math.min(1, math.max(h, 0.5 + h * 0.5))

    local edge = 0.0028
    fillRole(self.borderOverlay, x - edge, top - h - edge, W + edge * 2, h + edge * 2, "cardBorder", 1)
    fillRoleSolid(self.background, x, top - h, W, h, "panelBg")

    -- title bar: title (left), page indicator, close X (right)
    local y = top - pad - headH
    local textY = y + (headH - fontSize) * 0.5
    fillRole(self.headerOverlay, x, y, W, headH, "headerBg", 1)
    labelRole(x + pad * 2, textY, fontSize, title, "headerText")
    local xw = headH
    labelRole(x + W - xw - pad, textY, fontSize * 0.8, string.format("%d / %d", idx, pageCount),
        "mutedText", 1, RenderText.ALIGN_RIGHT)
    local xbx = x + W - xw
    local xhov = mx ~= nil and mx >= xbx and mx <= xbx + xw and my >= y and my <= y + headH
    labelRole(xbx + xw * 0.5, textY, fontSize, "X", xhov and "headerText" or "mutedText", 1, RenderText.ALIGN_CENTER)
    table.insert(self.dialogRows, { x = xbx, y = y, w = xw, h = headH, action = function() editor:closeManual() end })

    -- content viewport [viewBottom, viewTop], scrolled. Lines fully outside it are skipped (no partial
    -- clipping, so the edges stay clean); the scroll step is small enough that nothing is skipped over.
    local viewTop = y - pad
    local viewBottom = viewTop - visibleH
    local cursor = 0   -- distance of the current line's top from the content start
    for _, l in ipairs(lines) do
        local ih = (l.kind == "gap") and rowH * 0.4 or rowH
        local lineTopY = viewTop - (cursor - scroll)
        local lineBottomY = lineTopY - ih
        if lineBottomY >= viewBottom - 0.0002 and lineTopY <= viewTop + 0.0002 then
            local ty = lineBottomY + (ih - fontSize) * 0.5
            local textW = W - pad * 4.5   -- shrink a line that would overrun (see the help panel)
            if l.kind == "summary" then
                local t, s = self:fitToWidth(l.text, fontSize, textW)
                labelRole(x + pad * 2, ty, s, t, "bodyText")
            elseif l.kind == "section" then
                labelRole(x + pad * 2, ty, fontSize * 0.82, l.text, "sectionText")
            elseif l.kind == "body" then
                local t, s = self:fitToWidth(l.text, fontSize * 0.92, textW)
                labelRole(x + pad * 2, ty, s, t, "mutedText")
            end
        end
        cursor = cursor + ih
    end

    -- scrollbar on the right edge of the viewport when there is more than fits
    if maxScroll > 0 then
        local sbW = 0.003 * uiScale
        local sbX = x + W - sbW - pad * 0.4
        fillRole(self.rowOverlay, sbX, viewBottom, sbW, visibleH, "toolBg", 0.9)
        local thumbH = math.max(rowH * 0.8, visibleH * (visibleH / contentH))
        local frac = scroll / maxScroll
        local thumbTopY = viewTop - frac * (visibleH - thumbH)
        fillRole(self.rowOverlay, sbX, thumbTopY - thumbH, sbW, thumbH, "accent", 0.9)
    end

    -- footer sits below the fixed viewport, not below the (possibly scrolled) content.
    y = viewBottom - pad - footH
    local halfW = (W - pad * 3) * 0.5
    local function navBtn(bx, label, dir)
        local hov = mx ~= nil and mx >= bx and mx <= bx + halfW and my >= y and my <= y + footH
        fillRole(self.rowOverlay, bx, y, halfW, footH, hov and "hoverBg" or "toolBg", 1)
        labelRole(bx + halfW * 0.5, y + (footH - fontSize) * 0.5, fontSize, label, "bodyText", 1,
            RenderText.ALIGN_CENTER)
        table.insert(self.dialogRows, { x = bx, y = y, w = halfW, h = footH,
            action = function() editor:manualStep(dir) end })
    end
    navBtn(x + pad, TR("<  prev"), -1)
    navBtn(x + pad * 2 + halfW, TR("next  >"), 1)
end

--- Is the mouse over the floating tool card? The wheel handler asks this so scrolling over the card
--- adjusts the active tool's setting even with nothing selected yet (move's falloff, a tolerance).
function ADFlyoverHud:isMouseOverToolCard(mx, my)
    if mx == nil or self.ctxFrameW == nil or self.ctxFrameW <= 0 then
        return false
    end
    return mx >= self.ctxFrameX and mx <= self.ctxFrameX + self.ctxFrameW
        and my >= self.ctxFrameY and my <= self.ctxFrameY + self.ctxFrameH
        and self:topLayerAt(mx, my) == 2   -- not where a panel on top of the card covers it
end

--- Is the point over the contextual help card? The wheel handler asks this so a scroll over the help
--- pages its body rather than zooming the camera. Only meaningful while the help is open (the rect is
--- from the last help draw); callers gate on editor.helpOpen.
function ADFlyoverHud:isMouseOverHelp(mx, my)
    local r = self.helpRect
    if mx == nil or r == nil then
        return false
    end
    return mx >= r.x and mx <= r.x + r.w and my >= r.y and my <= r.y + r.h
        and self:topLayerAt(mx, my) == 3   -- not where a popup, the test card or a warning sits on it
end

--- Does a screen point (normalised, y up - the same space as project() and the mouse) fall on one of
--- the editor's solid UI surfaces: the corner panel, the floating tool card, or the help card? The
--- world-label wrap uses this to drop AutoDrive's marker names where they would otherwise draw as text
--- straight through the panel (the engine composites text over overlays, so hiding them is the only
--- way). The help card is covered by the frame test only while it is open; its rect persists between
--- draws, so this also folds in isMouseOver for the panel/card rows and any open context menu.
function ADFlyoverHud:coversPoint(x, y)
    if x == nil or y == nil then
        return false
    end
    local function inRect(rx, ry, rw, rh)
        return rw ~= nil and rw > 0 and x >= rx and x <= rx + rw and y >= ry and y <= ry + rh
    end
    if inRect(self.frameX, self.frameY, self.frameW, self.frameH) then return true end
    if inRect(self.ctxFrameX, self.ctxFrameY, self.ctxFrameW, self.ctxFrameH) then return true end
    local r = self.helpRect
    if r ~= nil and inRect(r.x, r.y, r.w, r.h) then return true end
    local tr = self.testRect
    if tr ~= nil and inRect(tr.x, tr.y, tr.w, tr.h) then return true end
    return (self:isMouseOver(x, y))
end

--- The lowest the panel may reach without covering the game's HUD map, for a panel spanning x..x+w.
---
--- Read from hud.ingameMap's live layout (mapPosX/Y, mapSizeX/Y), which the base game swaps as the
--- map cycles through its states - so this follows small, large and rotating without knowing which
--- is which. State 1 is the map switched off. Measured in game: the large map reaches y = 0.51, the
--- small ones about 0.20.
function ADFlyoverHud:mapFloorFor(x, w)
    local margin = 0.02
    local hud = g_currentMission ~= nil and g_currentMission.hud or nil
    local map = hud ~= nil and hud.ingameMap or nil
    if map == nil or map.isVisible == false or map.state == 1 then
        return margin
    end
    local l = map.layout
    if l == nil or l.mapPosX == nil or l.mapSizeX == nil or l.mapPosY == nil or l.mapSizeY == nil then
        return margin
    end
    -- A panel that has been dragged clear of the map sideways owes it nothing.
    if x > l.mapPosX + l.mapSizeX or x + w < l.mapPosX then
        return margin
    end
    return l.mapPosY + l.mapSizeY + 0.012
end

--- Is the mouse over the panel's header row? That is the drag handle.
function ADFlyoverHud:isMouseOverHeader(mouseX, mouseY)
    -- The gear and the "?" help button sit in the header but are NOT drag handles - a click on either
    -- must reach its own action, not start a panel drag.
    local function overRect(r)
        return r ~= nil and mouseX >= r.x and mouseX <= r.x + r.w and mouseY >= r.y and mouseY <= r.y + r.h
    end
    if overRect(self.gearRect) or overRect(self.helpBtnRect) then
        return false
    end
    for _, row in ipairs(self.rows) do
        if row.kind == "header" and row.x ~= nil then
            return mouseX >= row.x and mouseX <= row.x + row.w
                and mouseY >= row.y and mouseY <= row.y + row.h
        end
    end
    return false
end

--- Is the mouse over the floating tool card's header strip - its drag handle? The strip is the TOP
--- of the card: in this bottom-origin coordinate system that is the ctxFrame's HIGH y end (the first
--- version tested the low end, i.e. the card's bottom edge, and was invisible besides - nobody found
--- it, reasonably).
function ADFlyoverHud:isMouseOverToolCardGrab(mouseX, mouseY)
    if self.ctxFrameW == nil or self.ctxFrameW <= 0 then
        return false
    end
    local pr = self.pinRect
    if pr ~= nil and mouseX >= pr.x and mouseX <= pr.x + pr.w and mouseY >= pr.y and mouseY <= pr.y + pr.h then
        return false   -- the pin is a button, not part of the drag handle
    end
    return mouseX >= self.ctxFrameX and mouseX <= self.ctxFrameX + self.ctxFrameW
        and mouseY >= self.ctxFrameY + self.ctxFrameH - CTX_GRAB_H
        and mouseY <= self.ctxFrameY + self.ctxFrameH
end

--- Drag handling for the corner panel AND the floating tool card - two independent drags, each
--- claiming the whole gesture so it never also pans the camera or clicks through to the world.
--- `editor` is needed to write the card's position back (editor.toolCardX/Y), and to remember that
--- the player has taken control of it (editor.toolCardDragged) so the next click of the same action
--- does not jump it back - see ADFlyoverEditor:onLeftPress.
function ADFlyoverHud:handleDrag(editor, mouseX, mouseY, isDown, isUp, button)
    -- The point/span/run menu's header is its drag handle. The position lives on the menu
    -- itself (editor.ctxMenu.placeX/placeTop), so it is held while the menu is open and gone with it.
    local hr, mr, menu = self.menuHeadRect, self.menuRect, editor ~= nil and editor.ctxMenu or nil
    -- A press starts a drag only on the TOP panel at that spot (the draw-order rule): a press on the
    -- help page over the card's header strip must not pick the card up from underneath.
    local topLayer = isDown and self:topLayerAt(mouseX, mouseY) or 0
    if button == 1 and isDown and topLayer == 4 and menu ~= nil and hr ~= nil and mr ~= nil
        and mouseX >= hr.x and mouseX <= hr.x + hr.w and mouseY >= hr.y and mouseY <= hr.y + hr.h then
        self.menuDragging = true
        self.menuDragDX = mouseX - mr.x
        self.menuDragDY = mouseY - (mr.y + mr.h)
        return true
    end
    if self.menuDragging then
        if (button == 1 and isUp) or menu == nil or mr == nil then
            self.menuDragging = false
            return true
        end
        menu.placeX = math.max(0, math.min(1 - mr.w, mouseX - self.menuDragDX))
        menu.placeTop = math.max(mr.h, math.min(1, mouseY - self.menuDragDY))
        return true
    end

    if button == 1 and isDown and topLayer == 2 and self:isMouseOverToolCardGrab(mouseX, mouseY) then
        if editor ~= nil then
            -- Pin the card where it is DRAWN right now before the spawn/step-aside positions are dropped.
            -- Otherwise, until the first mouse move writes a drag position, the card falls back to its
            -- saved home for a frame or more - the jump on first click.
            editor.toolCardX = self.ctxFrameX
            editor.toolCardY = self.ctxFrameY + self.ctxFrameH
            editor.cardSpawnX, editor.cardSpawnY = nil, nil
            self.cardShift = nil
        end
        self.ctxDragging = true
        self.ctxDragOffsetX = mouseX - self.ctxFrameX
        self.ctxDragOffsetY = mouseY - self.ctxFrameY
        return true
    end
    if self.ctxDragging then
        if button == 1 and isUp then
            self.ctxDragging = false
            -- Remember where it was left, once, on release (not per mouse-move: saving writes a file).
            if editor ~= nil and ADFlyoverTheme ~= nil then
                ADFlyoverTheme:setCardPos(editor.toolCardX, editor.toolCardY)
            end
            return true
        end
        if editor ~= nil then
            editor.toolCardDragged = true
            editor.toolCardX = math.max(0, math.min(1 - self.ctxFrameW, mouseX - self.ctxDragOffsetX))
            editor.toolCardY = math.max(self.ctxFrameH or 0, math.min(1, mouseY - self.ctxDragOffsetY + (self.ctxFrameH or 0)))
        end
        return true
    end

    -- Corner grip: resizes the whole editor UI by scale. The panel is anchored top-left, so the
    -- bottom-right corner follows the cursor: the new width is the cursor's distance from the left
    -- edge, and the scale is the grabbed scale times new width over grabbed width. Clamped by the
    -- theme's own limits, and so the right edge cannot leave the screen.
    local gr = self.gripRect
    if button == 1 and isDown and topLayer == 1 and gr ~= nil and ADFlyoverTheme ~= nil
        and mouseX >= gr.x and mouseX <= gr.x + gr.w and mouseY >= gr.y and mouseY <= gr.y + gr.h then
        self.gripDragging = true
        self.gripStartScale = ADFlyoverTheme.scale
        self.gripStartW = self.frameW
        self.gripOffsetX = (self.frameX + self.frameW) - mouseX
        return true
    end
    if self.gripDragging then
        if button == 1 and isUp then
            self.gripDragging = false
            return true
        end
        local w = math.min(mouseX + self.gripOffsetX, 1) - self.posX
        if w > 0 and self.gripStartW > 0 then
            -- setScale() persists each call; only call when the snapped step actually changes so a
            -- drag does not rewrite the settings file on every mouse event.
            local want = self.gripStartScale * w / self.gripStartW
            if math.abs(want - ADFlyoverTheme.scale) >= ADFlyoverTheme.SCALE_STEP * 0.5 then
                ADFlyoverTheme:setScale(want)
            end
        end
        return true
    end

    if button == 1 and isDown and topLayer == 1 and self:isMouseOverHeader(mouseX, mouseY) then
        self.dragging = true
        -- Remember the grab point within the panel so it does not jump to align a corner with
        -- the cursor on the first frame.
        self.dragOffsetX = mouseX - self.posX
        self.dragOffsetY = mouseY - self.topY
        return true
    end

    if self.dragging then
        if button == 1 and isUp then
            self.dragging = false
            return true
        end
        self.posX = mouseX - self.dragOffsetX
        self.topY = mouseY - self.dragOffsetY
        -- Keep the panel entirely on screen. Leaving only a sliver visible is not enough: the
        -- drag handle is the header at the TOP of the panel, so a panel pushed off the bottom
        -- would still be visible but no longer grabbable, and could not be recovered.
        local maxX = 1 - self.frameW
        self.posX = math.max(0, math.min(math.max(0, maxX), self.posX))
        -- The top edge is what is stored now, so the limits are the other way round: it may not go
        -- above the screen, and may not sit so low that the panel hangs off the bottom.
        self.topY = math.max(math.min(self.frameH, 1), math.min(1, self.topY))
        return true
    end

    return false
end

--- True if the mouse is over the panel. The world tools have to know this so a click on a button
--- does not also place a waypoint on the terrain underneath it.
---
--- Scanned back-to-front so the most recently drawn (topmost) row wins where rows overlap: the
--- stepper buttons sit inside a numeric field's full-width box, and a menu can sit over the corner
--- block. Later in the list means drawn on top, so it takes the click.
---
--- The draw-order rule (top of this file): the row in the HIGHEST layer wins, so a panel on top takes
--- the click even where a panel underneath has a button. Within one layer a real row beats that
--- panel's blocker, and a later row beats an earlier one.
function ADFlyoverHud:isMouseOver(mouseX, mouseY)
    if mouseX == nil or mouseY == nil then
        return false, nil
    end
    local best, bestLayer, bestBlocker
    for i = #self.rows, 1, -1 do
        local row = self.rows[i]
        if row.x ~= nil and mouseX >= row.x and mouseX <= row.x + row.w
            and mouseY >= row.y and mouseY <= row.y + row.h then
            local layer = row.layer or 0
            local blocker = row.blocker == true
            if best == nil or layer > bestLayer or (layer == bestLayer and bestBlocker and not blocker) then
                best, bestLayer, bestBlocker = row, layer, blocker
            end
        end
    end
    return best ~= nil, best
end

--- The layer of the top panel at a screen point (1 corner panel ... 6 warning box), or 0 for none.
function ADFlyoverHud:topLayerAt(mouseX, mouseY)
    local over, row = self:isMouseOver(mouseX, mouseY)
    return (over and row ~= nil and row.layer) or 0
end

--- The numeric field (if any) under the cursor - the one the wheel should drive when scrolling over
--- the card, so scrolling a specific field adjusts THAT field rather than only the tool's default.
--- Uses each field's full-width box (steppers included); the button rows carry no stepAction, so the
--- field row is what matches.
function ADFlyoverHud:numberFieldAt(mouseX, mouseY)
    if mouseX == nil then
        return nil
    end
    -- Only a field in the TOP panel there: a scroll over the help page or the test card must not step
    -- a card field hidden underneath.
    local top = self:topLayerAt(mouseX, mouseY)
    for i = #self.rows, 1, -1 do
        local row = self.rows[i]
        if row.stepAction ~= nil and row.x ~= nil and (row.layer or 0) == top
            and mouseX >= row.x and mouseX <= row.x + row.w
            and mouseY >= row.y and mouseY <= row.y + row.h then
            return row
        end
    end
    return nil
end

--- Handle a click on the panel. Returns true if the panel consumed it.
function ADFlyoverHud:onClick(mouseX, mouseY)
    local over, row = self:isMouseOver(mouseX, mouseY)
    if over and row ~= nil and row.action ~= nil then
        row.action()
        return true
    end
    -- A click anywhere on the panel is consumed even if that row does nothing, so clicking a
    -- label never leaks through and edits the world behind the panel.
    return over
end
