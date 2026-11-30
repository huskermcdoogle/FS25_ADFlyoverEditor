# Changelog

## 1.0.3.5 — Steady network, field links

### Camera and screen

- **The network no longer flickers in the editor** (issue #33). It was redrawn round the mouse cursor on
  every frame, so moving the mouse made lines and arrows pop on and off, worst when zoomed out. Now it is
  drawn round the middle of the view, reaches further when you zoom out (up to 300 m), and only moves
  after the camera has moved a fair way. Console command `FlyoverArrowTest` switches the old way back on
  for a side-by-side look.
- **The editor shows AutoDrive's points** (the balls) even when AutoDrive's own editor is off.

### Keys

- **Alt+F no longer drops out of the vehicle's keys** (issue #34). With AutoDrive or Courseplay helpers
  working, the game rebuilds a vehicle's key list often, and each rebuild threw out the editor's key. The
  editor put it back twice a second and wrote two log lines each time, thousands per session. Now the
  key is added inside the game's own rebuild, so it stays and nothing is logged.

### Junction tool (beta)

- **A road passing by no longer stops the mod's T.** A field loop or other road running alongside, but not
  joining, no longer counts as more roads, so the T is laid instead of turn-by-turn pieces.

### Field link (beta, new)

- **Joins an AutoDrive field loop to the main road**, so trucks going into and out of a field take turns
  with road traffic. It lays one two-way link square to the road, an even Y onto the loop and the
  junction tool's farm-road T where the link meets the road. One undo takes it all back.
- **Auto** plans links round a whole loop by the longest drive along it. Untick any you don't want, then
  lay. A link whose T would break routes nearby is taken back on its own.
- Under Connect, and it comes and goes with the junction tool (BETA section of the settings dialog).

### Languages

- **French and Russian.** First drafts of the whole editor and its help, made with Claude's help and
  waiting for native speakers to fix them (translations/README.md). The game's language picks them;
  Canadian French uses the French. Newer text, like the field link card, still shows in English.
- **Help text wraps by letters, not bytes**, so Russian lines are no longer cut at half width, and a cut
  label never splits a letter in half.

### Help

- **German and Portuguese help** caught up with the English help of 1.0.3.4.

## 1.0.3.4 — Inside sheds, floors, span picks on loops

### Camera and screen

- **The camera flies under roofs** (issue #30), so you can place points inside sheds. Settings >
  DISPLAY, "camera through buildings", on by default.
- **Height slice: G.** The camera looks straight down and hides roofs and trees above your vehicle's
  height (on foot: a height you set, 4 m to start). Points under the slice can be clicked as usual.
  Also in settings > DISPLAY.
- **Panels no longer show through each other.** The tool card, help, menus, the warning box and the
  panel each have their own layer. Text under a panel is hidden, and a click goes to the panel on top.
- **The tool card moves beside the help page** instead of showing through it.
- **`FlyoverResetInput`** no longer leaves you with no controls when you run it on foot.
- **The editor wheel keeps zooming** (issue #18). If the game stops sending the mouse wheel to the
  camera zoom, the editor zooms from the wheel itself. New console command `FlyoverInputDump` writes the
  input state to the log.

### Points on floors

- **One ground rule for every tool.** Points now land on shed floors, concrete pads and other floors just
  above the terrain, not on the terrain under them. Roofs, poles, fence rails and kerbs are left out.
  Placing, moving and grounding points use it, and so do Divide, Smooth, Straighten, the spline, road
  runs, the junction build and the field loop.
- **Ground flags a point under a floor**, even by a few centimetres. Its tolerance now goes down to 0.

### Spline

- **Both ends join the road more easily.** The first and last point join a waypoint within about 1.5 m
  (further when zoomed out), lane ends first. Right-click snaps a loose last point the same way. Hold Alt
  for no snap. A last click near the start is no longer swallowed by the start point.

### Span picks (Smooth, Straighten, Divide, Ground, Parallel, Merge, Move)

- **Smooth's rebuild works on the stretch you picked.** On a loop it could rebuild the other side.
- **Picks on a loop work.** Two clicks take the shorter way round, and are no longer refused as "the long
  way round". Click on past the far end to carry it along the track, round the loop too. The first click
  stays put: click it, then where it should go, to move it.
- **Every span tool acts on the span you picked**, and the card's hint and NEXT line say how to change it.

### Field loop

- **Uses a Courseplay custom field as the boundary** when the cursor is inside one. Card toggle
  "Courseplay field", on by default; it shows only when Courseplay is installed.
- **Leaves out islands** (issue #31). A pylon or tree patch cut into a field no longer pulls the loop in
  and out of it. Card toggle "leave out islands", on by default.

### Junction tool (beta)

- **A fresh T gets the full pattern.** A T nobody has worked on yet (lanes stop short, no turns) is
  built in one go instead of turn by turn.
- **Farm-road T.** A two-way farm road meeting a two-lane road gets its own pattern; a one-way side road
  gets the same pattern, pruned.
- **Junction numbers follow undo and redo**, and are written only when the game saves. A number with no
  junction left is dropped at the save. New console command `FlyoverForgetJunction <n>`.

### Help

- Help and hint text fixed to match the tools (about 15 places), including the new span picks.

## 1.0.3.3 — Settings page fits, wheel zoom check

- **The settings page fits the screen** (issue #28). With a large ui scale the page could run off the
  screen. It is now never taller than the screen, and everything below the title scrolls, with a scroll
  bar. While the page is taller than the screen the wheel scrolls it instead of changing a setting.
- **The launch button stays on screen.** When the side you chose has no room next to AutoDrive's box,
  the button moves to the other side, and it is kept on screen for every position.
- **Leaving the editor puts the screen back on the vehicle you are in** (issue #18). Before, it went back
  to the camera from when you opened the editor.
- **New console command `FlyoverWheelReport`** (issue #18). It prints one line about the mouse wheel
  zoom in a vehicle. If the wheel zoom stops working, run it and paste the line into the issue.

## 1.0.3.2 — Undo keeps destinations

- **Undo and redo keep vehicle destinations after a smooth** (issue #26). Smoothing, dividing or
  straightening a stretch of road could send a vehicle back to the first marker (Main Farm) when you
  undid or redid it. Undo and redo now keep each vehicle's destinations.
- **Smoothing a road a vehicle is driving on.** Road points the vehicle still has ahead are kept until
  it has passed them, so its current trip does not change. The new road is used from its next trip.
- **Undoing a name a vehicle is heading to.** The vehicle's current destination moves to a marker that
  still exists. It finishes its current trip and stops at the old point; AutoDrive may switch off there.
- **A vehicle AutoDrive has stopped for 60 seconds next to a kept point** is restarted, the way
  AutoDrive restarts a stuck one.

Known limits in this version:

- Kept points stay visible and clickable until they are removed.
- The delete, merge and junction tools still remove points at once, which can still disturb a vehicle
  that is driving on them.
- Multiplayer is not included.

## 1.0.3.1 — Parking spots stay put

- **Undo no longer moves AutoDrive parking spots** (issue #24). Deleting a name, or a point with a
  name on it, and then undoing it left every vehicle parked at a later name pointing one name earlier
  in the list - and each delete + undo moved them one further. Parking spots now stay on their name
  through undo and redo. A vehicle parked at the deleted name itself stays cleared, as AutoDrive
  clears it.
- **Alt+F / Alt+V keep working in a vehicle.** The key could drop out of a vehicle's controls a little
  after getting in, leaving only the HUD button until you got out and back in. The editor now notices
  and puts the key back.

## 1.0.3.0 — Road runs, multi-point spline, junction tool (beta)

### Road runs (new tool, CREATE group)

- **Lays AutoDrive runs along map roads and farm tracks that have no path yet.** It reads the ground
  paint round the mouse - asphalt and concrete, gravel, dirt tracks - and lights up the roads with no
  path. A click follows the road on through junctions where it carries straight on and stops at T's,
  real ends and existing paths; double-click carries it on through forks too. It lays one-way, one
  two-way line, or two lanes keeping right, stops short at forks for the junction tool, and runs a
  track that meets a road right to the asphalt.
- **Shape before you build:** click a pick for handles - drag one, click the line to add one,
  Ctrl-click one to remove it; an end dragged onto a waypoint joins it (Alt: no snap).
- **Reshape roads already built:** click any AutoDrive road and shape it the same way. A two-lane road
  is shaped by its middle, both lanes together. The selection carries on through junctions (card
  toggle); junction points move with it, short turns bend and stay joined, side roads ease back into
  place within about 20 m. Right-click applies; one undo.
- Card: lay as, priority, roads to find, lane gap. Light up, side check, rig width and fork gap are in
  the settings dialog's ROAD RUNS section.

### Spline: a multi-point curve of the editor's own

- **Click any number of points** - on the ground, or on a waypoint to join the road there. Drag a point
  to move it, click the curve to add one, Ctrl-click to remove one, Alt places without snapping.
  Spacing sets how far apart the waypoints are laid. Right-click lays it as one undo step.
- AutoDrive's own two-point spline is still there: "curve by: AutoDrive" on the card.
- **Edit a placed run:** set "action: edit placed" and click a run already laid - its shape becomes
  points to drag, add or remove; its two ends stay where other roads meet. Right-click lays it again,
  keeping its direction, one-way or two-way and priority. One undo.

### Junction tool (BETA)

- **Clear, build, or clear + build a road junction in one right-click.** Click a junction to lock it;
  clear takes out the old turn wiring and trims the lanes back, build lays the mod's X or T pattern
  where it fits every road (turn by turn where it does not, as the advanced setting says). One undo.
- It is a **beta**: plain X and T road junctions are what it does well today; two-way farm tracks, Y's
  and skewed junctions are still to come. It is on by default and its button says BETA; switch it off
  in the settings dialog (BETA section).
- Junction numbers are drawn over the junctions and kept with the savegame.

### Brazilian Portuguese (draft)

- A first, machine-assisted Brazilian Portuguese translation (language "br"), waiting for a native
  speaker to review it. It covers most of the editor; anything missing shows in English.

### Left Alt + V opens the editor too

- **Left Alt + V now opens the editor as well as Left Alt + F.** Left Alt + F stays, so nobody has to
  relearn anything - but it has a weakness we could not see from inside the mod: it is also the base
  game's key for toggling a vehicle's lights from outside (`TOGGLE_LIGHTS_EXTERNAL`). Whenever you
  stand at a vehicle on foot, the game registers that key, the clash switches ours off, and Alt + F
  flicks the lights instead of opening the editor until the game next rebuilds its bindings. That
  was the "lost Left Alt key". Alt + V has no such clash. Anyone who rebound the key in the controls
  menu keeps their own binding.

## 1.0.2.2 — Field loop: stays in its own field, keeps clear of fences and other loops (2026-10-08)

Reported on issues 14 and 15: a field loop jumped into the next field across a narrow strip, and loops
of neighbouring fields overlapped. Looking into that turned up more, all in the field loop.

### Stays in its own field

- **Combo gap is a plain number** from 0 to 50 m and **defaults to 0**: the loop stays in the field you
  clicked. Raise it only for a field split by a lane. (It used to be a list of steps with 3 m as the
  smallest, and 8 m as the default.)
- **Two fields with a narrow strip between them are no longer read as one.** The boundary tracer looked
  only at a point 5 m ahead, so a field beyond a strip narrower than that looked like the same field
  continuing. It now checks the whole line, forgiving gaps under about a metre (the density map is a
  grid, so a field edge is a stair). Two fields that truly touch, with no gap at all, still read as one.

### Turning radius

- **Turning radius is a plain number** from 2 to 20 m (the floor was 5), and **with avoid obstacles on,
  a smaller radius now gives a tighter corner**. A tidy-up pass that runs only with obstacle avoidance
  on rounded small corners off into much bigger ones (a setting of 2 came out near 23 m).
- **A tree on a rounded corner no longer folds it into a hook.** The loop used to be pushed inward round
  the tree along each point's own direction, which converge on the corner's centre. The field's corner
  is now moved in before the corners are rounded, so every corner keeps the radius you set.

### Fences

- **The loop stays on the field side of a fence.** A fence along a field edge used to make the loop
  detour round every post and panel, give up, and leave points on the fence ("could not route around a
  tree"), or drift away from the edge. The fences are now read from the game, each section with its
  exact ends, and each field edge keeps clear of them - running inside the field outline where the fence
  stands inside it, which is common. Replaying the real fences of the Helden map, one field went from 278
  loop points touching a fence to 2.
- The obstacle test is a square box, so the distance kept from a fence section running at an angle is
  larger than the clearance you set; it is worked out for each section.
- When the loop gives up on an obstacle anyway, the log now names what it hit (a fence panel, a pole,
  an invisible collision post), instead of "a tree".

### Neighbouring loops

- **A new loop pulls its margin in to stay about a metre clear of another field loop beside it**, so
  two loops round neighbouring fields do not overlap or cross (crossing at under 80 degrees lets
  AutoDrive switch from one loop to the other). Only as far as needed, never past the field's own edge;
  the log says so, and warns if the strip is too narrow even then. A loop still joined to a road is
  found too, and earlier loops of the same field are ignored.

## 1.0.2.1 — AutoDrive 3.0.1.4's field points kept intact, warnings you can read (2026-10-06)

AutoDrive 3.0.1.4 (5 October 2026) can lay a loop of points round a field from its own editor
(Ctrl+Shift+F). It marks each of those points with the field it belongs to, so that pressing it again
finds the old loop, deletes it and lays a new one. Our tools used to strip or break those marks, and the
points they touched were left behind as strays when AutoDrive laid the loop again.

### AutoDrive's field points

- **Convert** (the tool, the selection popup and the span menu) now changes only a point's priority.
  AutoDrive's own marks on the point stay: its field-point mark, and the marks it puts on the map's
  traffic roads.
- **Smooth, Straighten and Divide**, and a point added into a link, give the new points the field's
  mark and number, so the loop stays one loop AutoDrive can replace.
- **Copies and new tracks** (Move's copy, Parallel and Siding, the junction tool's new connectors) no
  longer carry a half field-point mark from the point they were made from.
- **Convert on a whole loop** (a field loop, or any closed loop) now changes every link of it. The link
  at the clicked point used to be skipped: after one-way it stayed two-way, after other way it pointed
  against the rest, and the next click somewhere else picked it up. One-way also keeps the way a
  mostly one-way run already goes instead of following where the click happened to start, and a single
  point between two junctions now has both its links converted.

### Warnings you can read

- **The editor's own warning box.** While the editor is open, a warning no longer blinks small in the
  middle of the screen: it appears in bigger red text, attached under the tool card you are using (or
  the Select menu, or the corner panel; above it if below would cover the minimap). It stays long
  enough to read - at least 5 seconds, longer for a long message - and a click closes it. With the
  editor closed, the game's own warning shows as before.
- The warning about a destination name that already exists uses it.

### Also in this release (the tester build after 1.0.2.0)

- The whole-HUD hide now runs in the same order as the restore, for a tester whose mouse-wheel zoom in
  the vehicle stopped working after leaving the editor. `FlyoverHudOrder legacy` brings back the 1.0.2.0
  order for a comparison.
- Extra debug log lines for that report: which input events each HUD toggle and editor visit added or
  removed, and whether AutoDrive took the first wheel events after leaving the editor.

## 1.0.2.0 — Reworked editor UI, one way of picking things everywhere, field loop on tilled ground (2026-09-26)

The biggest change since the move tool: every tool card, popup and pick gesture was redone so the
whole editor works one way. Nothing was taken away - a few things now live in a different place.

### One way of picking

- **Click / second click / double-click, in every tool.** A click picks a point, a second click the
  **span** between, a double-click the whole **run**. Another click near either end moves that end.
  Smooth, Straighten, Divide, Ground, Parallel, Merge and Move all pick this way now (six tools each
  used to have their own two-click variant).
- **Picks row: indicator and type lock.** Each of those cards shows what the last gesture picked
  (point / span / run / selection). Click a type to lock it - the others dull - and click it again to
  unlock.
- **Spans follow the traffic.** A span picked against a one-way road is turned round, and the route
  between two clicks follows the road's direction; a route that only joins the points the long way
  round is refused, on screen.
- **Ctrl selections in the chain tools** (Smooth, Straighten, Divide, Parallel, Merge) must stay one
  connected run, and become the tool's span. A plain click afterwards starts a fresh pick.
- **Move** picks with a click and moves with a drag: drag a picked span or run to move the lot,
  drag any other point to move just it. Its falloff is one rule: a single point has an adjustable
  reach along the track; a span, run or run-shaped selection tapers from the grab to its own ends.
- **Merge** is span pick, then one click on the other track (or a right-click when there is only
  one). **Ground** also takes any selection, connected or not.

### Popups and the tool card

- **Popups for points, spans, runs and selections.** Compact two-column buttons with icons, opened
  clear of what they act on, draggable by the header. A box / circle / freehand / Ctrl selection in
  Select mode opens a **selection popup** (move, clear, one-way or two-way, flip direction, primary or
  secondary, delete). Direction and priority buttons offer the opposite of what is there and swap
  after a click; on a point or span, one-way follows the road beyond the ends. Span and run popups gained **move**.
- **The tool card is the one place a tool's options live.** Toggles light when on, choices sit side by
  side, numbers can be typed, stepped or scrolled - the same controls on every card. The old
  right-click "armed" popup is gone: a tool picked from a popup opens its card where the popup was.
- **Options that cannot apply are greyed**, not silently ignored: falloff and disconnect exclude each
  other, a scattered selection moves rigidly, Ground's level greys while snapping to terrain, Delete's
  scope greys while a selection exists, Parallel's flow greys beside a two-way road.
- **The card stays where you put it** (it used to jump beside each click), steps aside only when it
  would cover your work, and has a **pin** to keep it fixed.
- **Esc backs out one step per press** - typed number, dialog, popup, a tool picked from a popup
  (back to the popup), pending action, selection, tool - and only then leaves the editor.
- **Move card** regrouped into one flow: picks, action (move / offset), an options grid, the numbers
  for what is on, then rotate pivot and snap to. Offset now honours copy (original stays, copy slides
  out) and disconnect.

### Tools

- **Convert:** direction and priority on separate rows, applied together in one click and one undo.
  New **reverse-way** type (AutoDrive's reverse road); **other way** flips a one-way and keeps a
  reverse-way a reverse-way. The editor's graph walks now see reverse-way links from both ends, so a
  reverse-way run no longer falls apart.
- **Parallel:** a **flow** choice beside a one-way road (same way by default, or opposite as a return
  lane - it used to always lay the return lane).
- **Parallel / Siding side labels:** left / right of travel on a one-way track; on a two-way track the
  sides are named by where they lie on screen (left / right or up / down) and follow the camera. The
  old labels were the wrong way round.
- **Straighten / Divide** work along the route you picked instead of a fresh shortest path, so they no
  longer change a different track than the preview showed, or take a run's end junction point.
- **Spline:** "endpoints (shape)" is now **spline direction** (as clicked / reversed); the connection
  setting is **traffic** (one-way / two-way / reverse-way).
- **Merge:** a **snap to** setting - merged points no longer always drop to the terrain.
- **Delete** with a selection: right-click deletes it, Esc clears it; a left click no longer deletes
  it by accident.
- **Name:** names the point you clicked (not the one nearest the vehicle), refuses duplicate names,
  and a blank rename clears the name.
- **Field loop:** "tree clearance" is now **obstacle clearance** (it always covered poles, fences and
  buildings too).

### Field loop on ground plowed into one field

Field loop only ever found a *map* field's static boundary — by asking `g_farmlandManager` which
farmland owns the cursor's position, then reading that farmland's field. Plowing the gap between
two separate map fields to work them as one was invisible to that lookup: it was still answering
"what map field owns this spot", which doesn't change just because the ground between two of them
got tilled.

Field loop now traces the actual tilled-ground edge from the cursor position first, instead of a
static boundary, so a plowed-together gap is just part of the contour — a from-scratch boundary
walk built directly on `FSDensityMapUtil` (a base-game global), no other mod involved. Falls back
to the map-field lookup if the trace finds nothing. A new **detect custom field** toggle on the
tool card (on by default) switches back to map-field-only for isolating a report.

Also new: an **avoid obstacles** toggle on the same card (on by default) that skips the
tree/pole/fence/building detour entirely, for a field where the obstacle check keeps flagging
something that isn't really in the way.

Field loop also now handles a field a lane splits into disconnected tilled patches on its own,
with no extra clicks: the live scan can only ever return the one piece a click lands on, so it now
auto-discovers any other patch within **combo gap** of the first (a new field on the card, default
8m — this is a real per-map tuning knob, since distance is the only signal available for "the same
field, split by a lane" vs. "a different field across an actual road"), finishes each one through
the normal offset/tree-avoidance pipeline on its own, then splices the finished boundaries into the
single course that actually gets placed — one click, one course, crossing the lane instead of
leaving two separate loops for you to connect by hand. The bridge point between two patches is now
also chosen to never cut across either patch's own interior, not just whichever pair happened to
be closest, and a final pass over the finished loop drops any point where the path folds sharply
back on itself — a spike, not a real corner — whether that came from a splice or anywhere else in
the pipeline. That same pass now also drops a "compressed outlier": a point turning sharply AND
sitting unusually close to a neighbour, the signature of a stray pipeline point rather than an
intentional tight corner. The corner-rounding math also never uses a turning radius under 5m, even
if the tool's turning radius is set lower, and the minimum spacing between any two points on the
finished loop (1.0m, corners included — hand-tunable via `fieldLoopMinPointSpacing` in
`modSettings/FS25_ADFlyoverEditor/settings.xml`, no tool-card control for it) is now actually
enforced everywhere rather than only away from corners.

### Also

- The **game HUD** is switched off while the editor is open (the vehicle and Precision Farming panels
  used to draw over it); the **minimap** is drawn by the editor so it stays.
- The panel's settings keep **ui scale, theme and accent**; everything else is in the settings dialog
  (**more settings...** or the gear). Drag the panel's bottom-right corner to resize the whole UI.
- The map marker texture is compressed (no more "raw format" performance warning).
- German translations throughout.

## 1.0.1.0 — Move tool redesign: picks, copy, disconnect, offset, rotate, auto-hookup (2026-09-21)

Fully tested in-game across several rounds on the `move-tool` branch, with real bugs found and
fixed along the way - this is not a first-pass drop.

The move tool now has three ways to pick what a drag grabs - **Point** (a single waypoint,
optionally with a falloff taper along the track), **Run** (the whole run between junctions, one
click), and **Span** (two clicks marking the ends, click near either one again to replace it,
including shrinking it back by clicking a point already inside it) - plus a shared multi-point/
region selection any of them defer to: **Alt+drag** a box (aligned to the current camera view, not
north), **Shift+drag** a circle, **Alt+Shift+drag** freehand, or hold **Space**, drag an edge, then
click once more to set the width for a rotated box. **Ctrl** is the one consistent "add to what I
already have" modifier on top of any of those, or alone for a single-point toggle. All of them work
in every tool, not just Move, and a built selection always wins over whatever "picks" mode is
active when you grab one of its members.

- **copy (hotkey B)** - leaves the originals in place and creates the drag as a new, disconnected
  piece instead. Can be turned on before, during, or even just after a drag - toggling it on right
  after releasing still converts that move into a copy, and toggling it on mid-drag (or having it
  on before you grab) freezes the real waypoint in place immediately, with a live green preview
  showing where the copy will actually land.
- **disconnect** - independent of copy now, not a sub-option of it. With copy off, it moves the
  set in place and severs its outside connections, no clone. With copy on, it clones then deletes
  the originals, same as the old "break" - a run relocated cleanly detached instead of stretching
  a connection across the map.
- **offset** (Run/Span only) - slides an existing run or span sideways IN PLACE, connections and
  all, rather than creating a new parallel track like Parallel does. Drag sets it live, releasing
  does NOT commit, wheel (from anywhere in the view, not just over the tool card) or a typed value
  fine-tunes it, right-click finishes it. An optional **offset falloff** tapers the slide toward
  either end of the chain instead of sliding it all rigidly, for blending into an existing junction
  without a hard kink.
- **rotate (hold R + wheel)** - rotate whatever is being dragged, live, around either the point you
  grabbed or the moved set's centroid ("rotate pivot" on the tool card, takes effect on the next
  grab).
- **auto-hookup** - optional, off by default; silently reconnects a dangling end left by a move,
  copy, or disconnect to whatever it lands near, within its own distance/divergence tolerance
  (separate settings from Merge's own, tighter by default since this fires with no confirmation
  step, and now dialable up to 20m instead of capping at 5m). Matches both the connection TYPE
  (one-way stays one-way, two-way stays two-way) and DIRECTION of the track it is extending, and
  now also reconnects a fork left with two or more surviving connections - not just a single dead
  end - as long as every one of them still points the same way.

Also new: a **DEBUG** section on the settings dialog with a verbose-logging toggle, off by
default. A user reported log.txt bloating badly over hours of normal editing - the mouse-click
trace and most other routine info-level lines are now gated behind it; warnings and errors always
log regardless.

## 0.31.0.2 — Hotfix: the mouse wheel freeze this line had already fixed once (2026-09-20)

Ports forward one fix that predates the junction-placement work and was never part of this
0.31.0.x line: AutoDrive's `mouseWheelActive` flag could freeze true - most commonly from a
destination list left expanded when the editor opened - which silently blocked camera zoom in
both the editor and, after closing it, the vehicle too. The editor now collapses any expanded
AutoDrive pull-down list and clears the flag on both opening and closing, instead of only
clearing it once on close. Unrelated to 0.31.0.1's AutoDrive-version compatibility fixes - this
one affects every AutoDrive version.

## 0.31.0.1 — Hotfix: older AutoDrive compatibility, menu safety, field loop (2026-09-20)

A targeted patch on top of 0.31.0.0 for players on an older AutoDrive install. If you are already
on a current AutoDrive (3.0.0.8 or newer) this release only adds the field loop and launch-button
items below - the compatibility fixes are no-ops for you.

**Older AutoDrive compatibility (3.0.0.6 and earlier)**

- **Mouse wheel dead in the editor** — every wheel-driven control (spline curvature, siding length,
  parallel distance, divide count, and more) silently did nothing, because AutoDrive only wired its
  side of the hook (`GuiTopDownCamera.onZoom`) up from version 3.0.0.8 onward. The editor now hooks
  the camera directly, so it works whether or not the installed AutoDrive ever wired that up itself.
- **Random "proxy draw failed" errors, and a flooded log** — AutoDrive's own preview-drawing function
  had no protection against an empty spline preview before 3.0.0.8, which crashed almost every frame
  once the editor was open. The editor now guards that call itself, and a failure - from this or
  anything else - now genuinely stops retrying instead of repeating the same error hundreds of times
  per session.

**Safety**

- The editor could be opened on top of certain in-game menus (for example the AI job / map-overview
  screen used to assign a vehicle job), leaving both the menu and the editor fighting over the mouse
  and camera with no clean way back out short of the debug console. Opening now refuses cleanly
  while a menu has the screen, and the launch button beside AutoDrive's HUD hides itself in the same
  situation instead of sitting there as a dead click target.

**Field loop**

- Regained its own **priority** (primary/secondary) and **track** (clockwise / counter-clockwise /
  two-way) controls on the tool card, the way draw and convert already have theirs.
- Its obstacle check now also catches **telephone poles, fences, signs and small buildings** - it was
  checking only for trees, so a loop could route straight through a pole line.

**Launch button**

- Can now be **hidden**, or **repositioned** (left / right / above / below AutoDrive's HUD instead of
  the default auto-placement), from the settings dialog under **LAUNCH BUTTON**.

**Junction tool**

- Disconnected for this release - removed from the tool panel, and refused outright if anything else
  tries to select it. The auto-junction-placement work this line shipped with is still under active
  development on the main branch and is not part of this hotfix; it is unaffected under the hood and
  will return in a future release once that work is ready.

## 0.30.20.0 — Full German manual, and a feedback link (2026-09-17)

- **Full German manual** — the in-game manual and the contextual **?** help are now fully localized:
  with the game in German, every tool's **WHAT IT DOES / HOW TO USE IT / CONTROLS** and the **General
  reference** page read in German, completing the localization begun in 0.30.19.0 (which covered the UI
  chrome and the tool summaries). The German prose is stored unwrapped in the locale and wrapped to the
  page at render, so bullets, hanging indents and umlauts all break correctly; English stays the source
  of truth in `Help.lua` and is unchanged, and any untranslated string still falls back to English.
- **Feedback** — a [Discord](https://discord.gg/teU3mXEbH) invite in the README for bugs, ideas and
  questions.

## 0.30.19.0 — German localization, and a Move-wheel fix (2026-09-17)

**German (Deutsch) support**

- With the game set to German, the editor's interface now reads in German: the whole panel (tool
  names, section headers, buttons, toggles and their option values, the settings and the standalone
  settings dialog, the per-role colour editor, the status line and the under-cursor readout), the
  **Select context menu**, the **"NEXT" step guidance**, the help/manual **chrome** (titles, prev /
  next, "browse the full manual"), and **each tool's one-line summary**. The three editor keybinding
  names are localized in the controls menu too.
- The longer **WHAT / HOW / CONTROLS** help prose stays English for now.
- Under the hood: a small, self-contained locale layer (`scripts/editor/Locale.lua`) keyed by the
  English string, with English as the fallback — so any untranslated string simply shows English and an
  English game is unchanged. Adding another language is a one-file job.

**Move wheel direction**

- The mouse wheel now **widens** Move's falloff radius on wheel-up, matching its **+** stepper. A
  spatial reach reads the opposite way from the tolerances and counts the earlier wheel reversal
  suited, so Move keeps the original direction while every other tool stays reversed.

## 0.30.16.0 — Browsable manual, wheel direction, cleaner reading surfaces (2026-09-17)

Everything since 0.30.10.0's per-tool help: a browsable in-game manual, and a pass over the editor's
wheel behaviour and how its panels and modals read against the world.

**Browsable in-game manual**

- The full manual is now readable **in-game** — a paged modal (a General reference plus one page per
  tool), opened from the **browse the full manual** button on the help panel. Prev / next buttons, the
  arrow keys, and **Esc**/**X** move through and close it; long pages **scroll** with the wheel.

**Mouse wheel**

- **Direction reversed** across the editor — numeric fields, tool settings, the settings-dialog
  fields, and the manual's page scroll now all step the natural way. Spline curvature (its own wheel)
  and the **− / +** stepper buttons are unchanged.

**Panels and modals that read clean over the world**

- The manual and the settings dialog now draw over a **cleared screen**: the world network, its
  waypoint labels, the under-cursor field readout, and the editor cursor are all suppressed while a
  modal is open, instead of showing through it.
- AutoDrive's **map-marker names** no longer bleed through the tool panel, the floating card, or the
  help card, and the **minimap airplane** no longer pokes through them either.
- The contextual **help panel** is height-capped and **scrollable** (wheel over it) on long pages, so
  the "browse the full manual" button is always on screen and clickable; it resets to the top when you
  switch tools.
- Opening a modal **freezes the camera**, so sliding the mouse to a screen edge to click a button no
  longer edge-scrolls the map.

## 0.30.10.0 — Per-tool help & a user manual (2026-09-16)

- **In-game help** — a **?** button on the panel header (and the **/** key) toggles a contextual help
  panel beside the editor that shows the **selected tool's** full help — what it does, how to use it,
  and its controls — following the tool as you switch. Non-modal, so you can read it while working.
- **User manual** — a complete written manual at [`docs/manual.md`](docs/manual.md), one section per
  tool plus a General reference. It and the in-game help are generated from one source
  (`tools/make_help.py`), so they never disagree.
- **Tool numbers renumbered** — the keycaps now run **1→9, 0** straight down the Create and Shape
  groups in the panel's reading order instead of scattering by internal id. There are ten number keys
  and fourteen tools, so the Connect and Utility tools (convert, merge, name, delete) are click-only.

## 0.30.8.0 — Settings dialog, safer recovery, better card hiding (2026-09-16)

- **Standalone settings dialog** — a modal popup opened by the **⚙ gear** on the panel header (or a
  rebindable keybind). It carries the full settings surface: ui scale, theme, accent, a per-role
  colour editor (role picker, live swatch + hex, R/G/B), reset-all and close. It matches the panel —
  the theme's own colours, at the theme's scale.
- **Reset recovery** — a `FlyoverResetTheme` console command (always available) and a rebindable
  "reset editor colours and scale" key put the theme back to default, so a custom colour that makes
  the panel unreadable can never trap you.
- **Card hiding reworked** — middle-mouse no longer hides the tool card (it was fighting the camera's
  orbit). Instead the card **auto-hides while you drag a point**, plus an **`H` key** and a **panel
  button** toggle it (and now hide the armed span-tool popup too, consistently across tools).
- **Version in the panel** — the build number shows next to the FLYOVER EDITOR title, so a screenshot
  always says which build it is.

## 0.30.2.0 — Advanced per-role colour editor (2026-09-16)

Added the third theming layer: hand-tune individual colours on top of a preset + accent.

- **In-editor colour editor** — in the panel's **Settings**, toggle **advanced colours** to open a
  **COLOUR OVERRIDE** section.
  - **edit** — click / scroll / − + to pick which of 15 roles to tune (panel bg, body text, value
    text, borders, accent text, hover, danger, tool bg, stepper bg, …).
  - **swatch + hex** — a live colour chip and hex readout of the selected role (marked *custom* once
    overridden).
  - **R / G / B** — 0–255 per channel, by click / scroll / − + / type.
  - **clear this colour** — reverts just that role back to the preset + accent.
- Overrides **layer on top** of the preset and accent, apply live, and persist to `theme.xml`.
  Switching preset or accent keeps them; **reset to default** wipes them.
- Under the hood: the resolved palette is now kept in **sRGB as well as linear** (the editor works in
  sRGB / 0–255; rendering still hands `setColor` linear), with `srgb()` / `hexOf()` accessors and a
  curated `EDITABLE_ROLES` list.

## 0.30.1.0 — Themeable, scalable panel (2026-09-16)

Reworked the editor panel from a fixed grey look into a scalable, fully themeable one, with a new
high-contrast default.

- **Scalable UI** — a mod-specific size multiplier (**0.70×–2.00×**) on top of the game's UI scale,
  so the editor can be enlarged for a high-res display or easier reading without resizing the rest of
  the HUD.
- **Colour themes** — every colour the panel draws is now a named *role* resolved from a **preset +
  accent + optional overrides**:
  - **7 presets:** Contrast Dark, Amber, Cyan, Green, Slate + Blue, HC Light, Classic.
  - **7 accents:** amber, blue, cyan, green, red, purple, white.
- **New default:** **Contrast Dark + amber at 1.0×** — deliberately off the old low-contrast
  grey-on-grey-with-blue.
- **In-editor Settings** — open from the panel's **ACTIONS → settings**; adjust scale, theme and
  accent live (click / scroll / − + / type). Everything saves automatically to `theme.xml`.
- **Gamma fix** — colours are authored in sRGB (as in the design lab) and converted to **linear**
  before `setColor`, because FS25's overlays take linear light. Without this the display gamma lifted
  every dark value to grey — which is why the dark themes (and the original panel) looked washed out.
- Internally: the ~50 hardcoded colours in the HUD became role lookups; the mouse wheel now adjusts
  any numeric field under the cursor, including the settings fields.

---

*A design preview used to choose the default palette and scale lives at the
[theme lab](https://claude.ai/artifact/H3HuvqeRZ4cuWqCgAbYyaJ).*
