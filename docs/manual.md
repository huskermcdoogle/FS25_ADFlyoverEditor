# Flyover Editor — user manual

A top-down editor for AutoDrive route networks. This manual describes every tool and the controls that work everywhere. It is generated from the same source as the in-game help (`tools/make_help.py`), so the two always agree.

## Contents

- [General](#general)
- **Mode** — [Select](#select)
- **Create** — [Draw](#draw), [Spline](#spline), [Field loop](#field-loop), [Parallel](#parallel), [Siding](#siding), [Road runs](#road-runs)
- **Shape** — [Move](#move), [Smooth](#smooth), [Straighten](#straighten), [Divide](#divide), [Ground](#ground)
- **Connect** — [Convert](#convert), [Merge](#merge), [Junction (beta)](#junction-beta), [Field link (beta)](#field-link-beta)
- **Utility** — [Name](#name), [Delete](#delete)

## General

Opening, leaving, and the keys and controls that work everywhere.

### Opening & leaving

- Open the editor with Left Alt + V or Left Alt + F (rebindable in the controls menu), or the button beside AutoDrive's HUD.
- Press Esc to leave. Every edit is undoable.
- Single player only. Edits are written when you are the host.

### Keys

- 1-9, 0 - select a tool (the number shown on each tool button).
- Q - undo,  E - redo.
- H - hide / show the floating tool card (it also auto-hides while you drag).
- , and . - Move's falloff value down / up.
- B - toggle Move's copy.
- G - height slice on / off: looks straight down and hides roofs and trees over your vehicle's height.
- / - show / hide this help.
- R (held) + wheel - rotate what is being dragged (Move, mid-drag).
- Esc - back out ONE step: a typed number, a dialog, a popup (and its selection), a tool picked from a popup (back to the popup), the help, a pending action, the selection, the tool - and only then leave the editor.

### Mouse & camera

- Left-click - pick; left-drag - move (Move). Second click = span, double-click = run, in every tool that works on a stretch.
- Right-click - apply what is pending (end a run, lay a track, commit), or close a popup. With nothing pending, right-click again after a moment to put the tool away.
- Middle-mouse - orbit / spin the camera. WASD moves it.
- Wheel - camera zoom, or adjust the number the cursor is over.
- Ctrl - add to / remove from the selection, on its own or on top of a shape below. In Smooth, Straighten, Divide, Parallel and Merge it must stay one connected run.
- Alt+drag box, Shift+drag circle, Alt+Shift+drag freehand, Space+drag+click rotated box.

### Popups

- Clicking the network opens a popup for the point, span, run or selection. It opens clear of what it acts on and can be dragged by its header.

### The tool card

- The floating card carries the active tool's settings: toggles lit when on, choices side by side, numbers you can step, scroll or type. Options that cannot apply right now are greyed.
- Picked from a popup, the card opens where the popup was. It steps aside when it would cover your work, and otherwise stays where you dragged it (header strip).
- Pin (on the header, or the settings dialog) keeps it exactly where it is, always.
- H hides and shows it; it also auto-hides while you drag a waypoint.

### Numeric fields

- Every number on the panel can be changed three ways: click the - / + steppers, scroll the wheel over it, or click the value and type it.

### Settings & colours

- The panel's SETTINGS has UI scale, theme and accent; drag the panel's bottom-right corner to resize. "more settings..." (or the gear) opens the dialog: line weight, per-role colours, the tool card pin, the launch button and debug logging.
- Everything applies live and saves automatically. Console command FlyoverResetTheme resets colours and scale if a custom colour ever makes the panel hard to read.

<a id="select"></a>
## Select

*Mode — The default mode. Click things to edit them; no tool is held.*

Select mode is where you act on what is already there. Clicking the network opens a small popup of actions for what you clicked - a point, a span or a whole run - and a selection opens one for the whole set, so most edits need no tool at all. The popup opens clear of what it acts on and can be dragged by its header.

**How to use it**

1. Click a waypoint: its POINT popup (name, move, connect, spline, one/two-way, primary/secondary, delete).
1. Click a second point: the SPAN between them. Double-click a point: the whole RUN.
1. Alt+drag a box, Shift+drag a circle, Alt+Shift+drag freehand, Space+drag+click a rotated box, or Ctrl-click points one by one to make a SELECTION; its popup acts on the whole set. A plain click followed by Ctrl-clicks keeps the first point; one point left is a point again.
1. Picking a tool from a popup opens that tool's card where the popup was; Esc steps back to the popup. For straighten, smooth, divide, ground and parallel, right-click applies.
1. Esc closes the popup and drops a selection; right-click closes the popup only.

**Controls**

- **Point popup** — name, move, connect, spline, make one-way or two-way, make primary or secondary, delete point.
- **Span / run popup** — move, straighten, smooth, divide, ground (+ parallel on a run), make one-way or two-way, flip direction, make primary or secondary, delete.
- **Selection popup** — move, clear, make one-way or two-way, flip direction, make primary or secondary, delete selection. Conversions only touch links BETWEEN selected points.
- **Convert buttons** — each offers the opposite of what is there now and swaps after a click; a mix offers both; with no connections among them there are no direction buttons. On a point or span, one-way follows the road beyond the ends.

<a id="draw"></a>
## Draw

*Create — Place waypoints and connect them into a route.*

Draw lays down new waypoints one click at a time, joining each to the last so a route grows as you go. It is the basic way to build track that is not derived from an existing shape.

**How to use it**

1. Click empty ground to drop a waypoint; each new one connects to the previous.
1. Click an existing waypoint to start drawing FROM it, wiring the new run into the network. With a run going, a click on a waypoint links to it - or takes the link away if there is one already.
1. Right-click ends the current run, so the next click starts a fresh one.

**Controls**

- **traffic** — one-way, two-way or reverse-way (a road vehicles drive in reverse gear).
- **priority** — primary or secondary (secondary shows as a give-way road).
- **snap to** — surface or terrain - what the new points sit on.

<a id="spline"></a>
## Spline

*Create — Draw a smooth curve through any number of points.*

Spline lays a smooth curve that passes through every point you click, for sweeping bends a vehicle can follow at speed. A live preview shows the curve and the waypoints it will lay before you commit it. An end clicked on a waypoint joins the road there and follows its heading; an end on bare ground gets a new waypoint. With action set to edit placed, a click on a run already laid picks it up for reshaping the same way.

**How to use it**

1. Click points in order - on the ground, or right on a waypoint to join the road there. The two ends reach further: the first click joins a waypoint within about 1.5 m (a lane end first), and on right-click a last point that close to a waypoint moves onto it and joins it - never onto the spline's own start. Middle points snap only right on a waypoint. Hold Alt to place a point without snapping. A marker under the mouse shows what a click does: yellow joins a waypoint, white is bare ground, green goes into the line.
1. Click on the curve to put a point into the line there. Drag a point to move it. Ctrl-click a point to remove it.
1. Right-click lays it as one undo step; Esc throws it away.
1. To reshape a run already laid, set action to edit placed and click the run: its shape becomes points to drag, add (click the curve) or remove (Ctrl-click). Its two ends stay, as other roads meet there. Right-click lays it again, keeping its direction, one-way or two-way and priority; one undo takes it back.

**Controls**

- **action** — new lays a new spline; edit placed reshapes a run already laid (the stretch between two junctions).
- **curve by** — multi-point is this curve; AutoDrive is the old two-point spline (click two waypoints, wheel for curvature).
- **spacing** — how far apart the laid waypoints are, in metres.
- **start / end heading** — flip which way along the road a joined end leaves or arrives.
- **traffic / priority** — as for Draw - one-way, two-way or reverse-way (AutoDrive's reverse road, which vehicles drive in reverse gear) and primary/secondary.

<a id="field-loop"></a>
## Field loop

*Create — Generate a drivable loop around the field under the cursor.*

Field loop builds a complete route (two-way and secondary unless the card says otherwise) that runs just outside a field's boundary, smoothed to a turning radius and nudged inward around any trees in the way. It stays on the field side of a fence (running inside the field outline where the fence stands inside it) and pulls its margin in to keep clear of another field loop beside it. It is a standalone loop - no map markers, not wired to the rest of the network - so you connect it in afterwards with Draw or the editor.

**How to use it**

1. Click inside the field you want ringed. It reads the field boundary and lays the loop at once.
1. Wire the loop into your network afterwards if you need it connected.

**Controls**

- **priority** — primary or secondary (default).
- **track** — clockwise, counter-clockwise or two-way (default).
- **margin** — how far outside the boundary the loop runs.
- **obstacle clearance** — how far the loop keeps from trees, poles, fences and buildings before detouring.
- **turning radius** — the tightest turn the loop is allowed to make, from 2m to 20m. Very small values can leave a sharp field corner looking like a kink.
- **vehicle height** — how tall a machine the tree check clears for.
- **detect custom field** — on by default; also finds ground plowed to connect two separate map fields into one, not just a field shipped with the map. Turn it off to fall back to the map-field-only lookup if it ever misreads a field on your save.
- **Courseplay field** — only shown when Courseplay is installed. On by default; when the cursor is inside one of your Courseplay custom fields, the loop follows that outline (with the same margin, obstacle clearance and turning radius). The card says which boundary the last loop used: a Courseplay custom field, plowed ground, or the game's field.
- **avoid obstacles** — on by default; nudges the loop away from trees, poles, fences and buildings instead of laying it straight through them. Turn it off to take the offset boundary as laid if the obstacle check keeps flagging something that isn't really in the way.
- **leave out islands** — on by default; a map can cut a pylon or tree patch out of a field with a slit in its outline. The loop then runs round the field, not into each patch. Turn it off to follow the outline as the map draws it.
- **combo gap** — how far to auto-search for another disconnected patch of the same field when it's split by a lane, and combine it into the same course. 0 (the default) never leaves the field you click. Raise it only for a field split by a lane; lower it if it ever reaches across an actual road into an unrelated field. Two fields that touch with no gap at all still read as one field.

<a id="parallel"></a>
## Parallel

*Create — Lay a new track running parallel to a span or run.*

Parallel copies a span or run sideways by a set distance as a second track alongside it - a passing lane or a return leg.

**How to use it**

1. Pick the stretch the usual way: click one end and then the other for a SPAN, or double-click for the whole RUN between junctions. On a loop two clicks take the shorter way round.
1. Click on past the far end to carry it further; it follows the track, round a loop too. The first click stays put: click it, then where it should go, to move it instead. After a double-click run, a click moves the nearer end.
1. The "picks" row shows what you picked; click a type to lock to it (the others dull), click it again to unlock.
1. Two points joined only the long way round (off the track at a junction and back) are refused.
1. The side follows where the cursor is when the span is picked; change it on the card.
1. Set the distance (type, step or wheel), then right-click to lay it.

**Controls**

- **side** — a one-way track: left / right of its direction of travel. A two-way track: left / right or up / down as it lies on screen - the words follow the camera.
- **flow** — beside a one-way road: the new track runs the SAME way, or OPPOSITE as a return lane. Greyed on a two-way road, where it makes no difference.
- **picks** — span / run - what was picked; click to lock the type.
- **distance** — how far to the side the new track sits.

<a id="siding"></a>
## Siding

*Create — A parallel spur that splines back in at both ends.*

Siding drops a short parallel stretch beside a run and curves it back into the run at each end, like a pull-off or passing siding, in one action.

**How to use it**

1. Click a waypoint on the run where the siding should sit - the click is its centre (it slides along if too near an end), and the side follows the cursor.
1. Set the offset and length (the wheel adjusts the length), then right-click to lay it.

**Controls**

- **side** — as for Parallel: left / right of travel on a one-way track, by screen on a two-way one.
- **offset** — how far to the side the siding sits.
- **length (wheel)** — how long the parallel stretch is.

<a id="road-runs"></a>
## Road runs

*Create — Lay AutoDrive runs along map roads and farm tracks that have no path yet, and reshape roads already built.*

Road runs reads the ground paint round the mouse - asphalt and concrete, gravel, dirt tracks - and lights up the roads that have no AutoDrive path. A click follows the road on through junctions where it carries straight on, and stops at T's, real ends and existing paths. It lays the lanes you choose: one-way, one two-way line, or two lanes keeping right. It stops short at forks so the junction tool can finish them; a track meeting a road runs right to the asphalt. Bridges and ramps are found from the game's road meshes. A road already built can be reshaped with handles, through its junctions, and the roads joining it follow.

**How to use it**

1. Point at a road: it lights up, with its lanes previewed. Click to pick it; double-click carries it on through forks.
1. For a one-way run, click on the side of the road you would drive on (keep right).
1. Click a pick to select it: drag a handle to reshape it, click the line to add a handle, Ctrl-click a handle to remove it (a run keeps two). An end dragged onto a waypoint joins it (hold Alt for no snap).
1. Right-click builds everything picked. One undo takes it all back.
1. Click a road already built to reshape it the same way. A two-lane road is shaped by its middle, both lanes together. Junction points move with it; short turns bend and side roads ease back into place. Right-click applies, as one undo step.

**Controls**

- **lay as** — auto (two lanes on paved roads, one two-way line on tracks), one-way, two-way, or two lanes.
- **priority** — primary or secondary, as for Draw.
- **roads to find** — paved, gravel and dirt - turn a kind off to stop it lighting up.
- **lane gap** — from road: measured from the road's width; set: type your own.
- **through junctions** — when reshaping a built road: carry the selection on through its junctions (on), or take just the run between two junctions (off).
- **settings dialog** — light up (under mouse or all nearby), side check (bridges or everywhere), rig width (3.0 m) and fork gap (7.5 m).

<a id="move"></a>
## Move

*Shape — Drag a point, a span, a run or a selection - move, copy, cut loose, or slide sideways.*

Move drags waypoints to a new spot and re-seats them on the real ground there. A CLICK picks what moves (a point, a span, a run), a DRAG moves it, so picking and moving are the same gestures as everywhere else. Falloff decides whether the move tapers smoothly or goes as one rigid piece. Copy leaves the originals and moves a new copy; disconnect cuts the moved piece loose. The OFFSET action slides a span or run sideways in place instead of moving it freely.

**How to use it**

1. Press and drag a point to move it. Release to drop it.
1. Click (no drag) to pick instead: a point; a second point for the SPAN between; double-click for the whole RUN. Then drag any point of the pick to move the lot. Dragging a point outside the pick moves just that point.
1. Click on past a span's far end to carry it further, round a loop too. The first click stays put: click it, then where it should go, to move it instead. After a double-click run, a click moves the nearer end.
1. The "picks" row lights to show what is picked. Click a type to lock it: run moves the whole run from a single grab, point never builds spans. Click it again to unlock.
1. A selection (box, circle, freehand, rotated box, Ctrl-click) wins: grab any selected point to move the set. One connected run of points counts as a span; a scattered set moves rigidly.
1. Falloff: on a single point it spreads along the track by the falloff value (wheel, steppers, typed, or , and .). On a span, run or run-shaped selection it tapers from the point you grab down to zero at its own two ends - no value to set.
1. Copy (B): on before you grab, you drag a new copy out and the original stays; turned on part way, the original drops straight back and the copy carries on; turned on just after a drop, that move becomes a copy.
1. Action OFFSET (span or run picked): the cursor's distance from the chain slides it sideways; release, fine-tune with the wheel or a typed value, right-click to finish. Copy and disconnect work here too.
1. Hold R and scroll WHILE dragging to rotate what is moving, around the grabbed point or the centroid.
1. Options that cannot apply are greyed: falloff and disconnect exclude each other, offset falloff and disconnect too, and disconnect greys when nothing connects to the piece.

**Controls**

- **picks** — point / span / run - an indicator of what a click picked, and a type lock.
- **action** — move (free drag) or offset (sideways slide; needs a span or run).
- **falloff** — tapered or rigid. A single point's reach is the falloff value.
- **auto-hookup** — on a drop, joins a dangling end to what it lands near.
- **copy (b) / disconnect** — leave a copy / cut the moved piece loose.
- **offset falloff** — (offset) tapers the slide towards the chain's ends.
- **rotate pivot** — click point or centroid, for R+wheel.
- **snap to** — terrain or surface for the dropped points.

<a id="smooth"></a>
## Smooth

*Shape — Round off the jitter in a span or run.*

Smooth eases the small kinks out of a stretch so a driven path stops feeling jumpy. Relax nudges the existing points into line (keeping junctions and markers); rebuild lays the stretch again along exactly the route you picked: points up to the max spacing apart, closer on curves.

**How to use it**

1. Pick the stretch the usual way: click one end and then the other for a SPAN, or double-click for the whole RUN between junctions. On a loop two clicks take the shorter way round.
1. Click on past the far end to carry it further; it follows the track, round a loop too. The first click stays put: click it, then where it should go, to move it instead. After a double-click run, a click moves the nearer end.
1. The "picks" row shows what you picked; click a type to lock to it (the others dull), click it again to unlock.
1. Two points joined only the long way round (off the track at a junction and back) are refused.
1. Or Ctrl-click the points one by one - they have to stay one connected run; a plain click afterwards drops that and starts a new pick.
1. Set the mode and strength / spacing, then right-click to apply.

**Controls**

- **mode** — relax (move points) or rebuild (respace).
- **strength** — how hard relax pulls.
- **max spacing** — the widest gap when rebuilding; curves get closer points.

<a id="straighten"></a>
## Straighten

*Shape — Flatten the noise out of a span while keeping real bends.*

Straighten removes wandering detail but keeps genuine corners, then spaces the same number of points evenly along the straighter line. Junctions, markers and the ends are kept; each stretch between them is straightened along the route you picked.

**How to use it**

1. Pick the stretch the usual way: click one end and then the other for a SPAN, or double-click for the whole RUN between junctions. On a loop two clicks take the shorter way round.
1. Click on past the far end to carry it further; it follows the track, round a loop too. The first click stays put: click it, then where it should go, to move it instead. After a double-click run, a click moves the nearer end.
1. The "picks" row shows what you picked; click a type to lock to it (the others dull), click it again to unlock.
1. Two points joined only the long way round (off the track at a junction and back) are refused.
1. Or Ctrl-click the points one by one (one connected run).
1. Set the tolerance - larger straightens more - then right-click to apply.

**Controls**

- **tolerance** — how far a wobble may stray from the straight line and still be flattened.

<a id="divide"></a>
## Divide

*Shape — Respace a span or run with a chosen number of points.*

Divide spreads a chosen number of waypoints evenly by distance along a stretch, along the route you picked, keeping junctions and markers where they are.

**How to use it**

1. Pick the stretch the usual way: click one end and then the other for a SPAN, or double-click for the whole RUN between junctions. On a loop two clicks take the shorter way round.
1. Click on past the far end to carry it further; it follows the track, round a loop too. The first click stays put: click it, then where it should go, to move it instead. After a double-click run, a click moves the nearer end.
1. The "picks" row shows what you picked; click a type to lock to it (the others dull), click it again to unlock.
1. Two points joined only the long way round (off the track at a junction and back) are refused.
1. Or Ctrl-click the points one by one (one connected run).
1. Set how many points, then right-click to apply.

**Controls**

- **points** — how many points between the ends (starts at what is there now).

<a id="ground"></a>
## Ground

*Shape — Re-seat points onto the surface under them.*

Ground drops (or raises) waypoints that are more than the tolerance off the ground, fixing points that float or sit buried. With snap to = surface, a point already on a placed ramp or bridge deck is left there.

**How to use it**

1. Pick the stretch the usual way: click one end and then the other for a SPAN, or double-click for the whole RUN between junctions. On a loop two clicks take the shorter way round.
1. Click on past the far end to carry it further; it follows the track, round a loop too. The first click stays put: click it, then where it should go, to move it instead. After a double-click run, a click moves the nearer end.
1. The "picks" row shows what you picked; click a type to lock to it (the others dull), click it again to unlock.
1. Two points joined only the long way round (off the track at a junction and back) are refused.
1. Or select points - box, circle, Ctrl-click - connected or not; Ground checks each on its own.
1. Set the tolerance; the points found off the ground are marked. Right-click re-seats them.

**Controls**

- **picks** — span / run / selection.
- **level** — settle on the span line or the top surface. Greyed while snapping to terrain.
- **snap to** — terrain, or whatever surface is there (roads, decks).
- **tolerance** — how far off the surface a point may be before it is moved.

<a id="convert"></a>
## Convert

*Connect — Change a point's or run's direction and priority in one click.*

Convert rewrites connections that already exist. Set the direction AND the priority you want on the card; one click applies both, as one undo step.

**How to use it**

1. Set direction and priority on the card, and whether it applies to one waypoint or the whole run.
1. Click the point or run.

**Controls**

- **direction** — two-way, one-way, other way (flips a one-way; a reverse-way stays reverse-way), or reverse-way (AutoDrive's reverse road, driven in reverse gear).
- **priority** — primary, or secondary (a give-way road).
- **applies to** — one waypoint, or the whole run.

<a id="merge"></a>
## Merge

*Connect — Fold two parallel lanes into one shared track.*

Merge is for a stretch where two separately-recorded tracks run alongside each other - the two directions of a road, or a lane recorded twice - and you want them to become one. Pick the stretch on one track, then click the other: the other track is folded in, and the picked stretch moves to the middle and becomes two-way.

**How to use it**

1. Pick the stretch the usual way: click one end and then the other for a SPAN, or double-click for the whole RUN between junctions. On a loop two clicks take the shorter way round.
1. Click on past the far end to carry it further; it follows the track, round a loop too. The first click stays put: click it, then where it should go, to move it instead. After a double-click run, a click moves the nearer end.
1. The "picks" row shows what you picked; click a type to lock to it (the others dull), click it again to unlock.
1. Two points joined only the long way round (off the track at a junction and back) are refused.
1. Green marks what would be absorbed. Click the OTHER track to merge - or right-click if it is the only track alongside.
1. The two tracks have to be within the merge distance of each other for anything to merge.

**Controls**

- **merge distance** — how far apart the two tracks may sit and still merge.
- **divergence** — how far they may pull apart along the stretch before the merge stops there.
- **snap to** — terrain, or keep merged points on a bridge / ramp surface.

<a id="junction-beta"></a>
## Junction (beta)

*Connect — Clear a road junction's turns, lay new ones, or both in one right-click.*

The junction tool works on one junction at a time. Clear takes out the old turn wiring inside the junction and trims the lanes back to clean ends; build lays new turns - the mod's own X or T pattern where it fits every road there, turn by turn where it does not (or nothing, as the advanced setting says). Clear + build does both as one undo step. Junctions are numbered over the map and the numbers stay with the savegame. It is a BETA: plain X and T road junctions are what it does well today; two-way farm tracks, Y's and skewed junctions are still to come. Switch it off in the settings dialog (BETA section) and its button goes.

**How to use it**

1. Point at a junction: the card says which one and what kind. Left-click locks it.
1. Pick the action on the card: clear, build, or clear + build.
1. Right-click does it. One undo takes it all back.
1. Left-click elsewhere moves the lock to another junction. Right-click with nothing to do lets it go; Esc puts the tool away.

**Controls**

- **action** — clear, build, or clear + build.
- **through roads** — when clearing: kept (the roads straight through stay) or cleared too.
- **shape** — when building: mod (the mod's own X or T) or smooth (rounder turns).
- **must fit** — the vehicles every new turn has to fit.
- **advanced** — the radii and checks behind the build; closed by default.

<a id="name"></a>
## Field link (beta)

*Connect — Join a field loop to the road with the mod's own connection.*

Field link joins an AutoDrive field loop to the main road, so trucks going into and out of a field take turns with road traffic. It lays one two-way link square to the road, an even Y onto the loop (45 degrees each way, so trucks can turn either way onto it) and the junction tool's farm-road T where the link meets the road. The loop must run 9 to 50 m from the road's near lane, no more than 20 degrees off its line, and the road there must be two one-way lanes. It comes and goes with the junction tool (BETA section of the settings dialog).

**How to use it**

1. One link: point at the field loop. The link shows, square across to the road, and the card says how far the road is and whether it fits.
1. Left-click lays the link, its Y and the T. One undo takes it all back.
1. Auto: left-click a field loop. Links are planned round it so that no spot on the loop is more than the longest drive from one. Untick any you don't want, then press lay.
1. Right-click drops an auto plan.

**Controls**

- **mode** — one link, or auto (plan a whole loop).
- **from junctions** — how far a new T keeps from any other junction.
- **longest drive** — auto: the most a truck should drive along the loop to reach a link.
- **links apart** — auto: how far apart the links' T's are along the road.

<a id="name"></a>
## Name

*Utility — Give a waypoint a map-marker name.*

Name attaches a label to a waypoint so it becomes a named destination/marker on the map, the way AutoDrive targets are named.

**How to use it**

1. Click the waypoint you want to name.
1. Type the name in the dialog that opens and confirm.

**Controls**

- **name dialog** — the base-game text entry, opened on click.

<a id="delete"></a>
## Delete

*Utility — Remove a point, a run, or a selection.*

Delete removes waypoints and the connections through them - one waypoint or a whole run between junctions per click, or everything selected.

**How to use it**

1. Click a point: it (or its run, per the card) is removed.
1. With a selection, a left click does nothing - right-click deletes the selection, Esc clears it.
1. Everything is undoable (Q).

**Controls**

- **removes** — one waypoint, or the whole run. Greyed while a selection exists.
