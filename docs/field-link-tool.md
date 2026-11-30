# Field link tool (spec agreed 2026-11-15, not built)

Joins an AutoDrive field loop to the main road with the mod's own connection, so trucks going into
and out of a field take turns with road traffic.

Mock of the card: `docs/field-link-mock.html` (published: https://claude.ai/artifact/Ny75ZWyrGcmyGpDG6TLyZe).

## Why

Welker j20 (-101, 40, savegame3), 2026-11-14: the field loop runs 12 m from the road and the link is
8 m. The junction tool saw "only 2 roads meet here" and laid no T. The user wired it by hand: one
two-way link, a farm-road T at the road, and the link tied to two loop points.

## Agreed with the user (2026-11-14/15)

| Question | Answer |
|---|---|
| Link: one two-way line or a one-way pair? | **One two-way line.** A truck about to drive onto a two-way stretch from a one-way lane looks along the whole stretch and waits for a truck coming the other way (doc 10, fact 3). Your 2026-10-09 rule already says this. |
| How the link meets the field loop | **An even Y.** The tie point sits 3.5 m off the loop. Two two-way legs go to loop points 3.5 m either side. The bends are 45° / 45°. A plain square join is a 90° bend, and AutoDrive won't route over 80° (fact 9). |
| How close or far the loop may be | **9 to 50 m** from the near lane's centre. 9 m is the least the shapes need. 50 m is how far the tool looks. |
| What sets the number of links in auto mode | **The longest drive** along the loop to the nearest link. |

## The shape

Measured from the near lane's centre, towards the field:

- **Road end:** the farm-road T, exactly as the junction tool lays it (`JxBuild.lua`, `spinePoints`).
  The mouth is half a lane gap (about 1.9 m) past the near lane. The crossing is on the near lane.
  The top is half way to the far lane. Rights are one-way cuts at the mouth, and lefts join or leave
  the far lane at the top.
- **Link:** two-way, square to the road, from the mouth to the tie. Points are 3.5 to 5 m apart (doc 09).
- **Field end:** the tie, 3.5 m off the loop. Two two-way legs go to loop points 3.5 m either side of
  it, along the loop. Where the loop has no point within about 1 m of a leg's end, one is added. It
  takes the loop's flags and field number (`FLAG_FIELD_POINT`, `fieldID`, priority), as every editing
  tool must. Nothing else on the loop changes.
- **Smallest gap:** 1.9 + 3.5 + 3.5 = about 9 m. At j20 (12 m) the link between mouth and tie is about 6.6 m.

**Speed** (AutoDrive slows for the sharpest single bend ahead: 30-50° = 12 km/h, 50°+ = 3 km/h, times
the corner speed setting; `DrivePathModule.lua` 280-291, 450-535, 570-584):
- The field end runs at about 12 km/h (45° / 45°).
- The road end runs at 3 km/h. That comes from the farm-road T's 63° bends, which this tool does not change.

**Traffic** (doc 10): trucks on the loop and on the link don't check. A truck turning in from the road
looks along the link and the loop, and waits for one coming out. Road traffic waits for a truck coming
out at the T's shared points.

## The card

The **mode** row has two choices: one link | auto.

### One link
- Hover the field loop. A line from the cursor's loop point shows the link, square across to the road.
- The card shows the shape at that spot: loop to road (m), loop slant (degrees), link length.
- Click lays the link, the Y and the T in one step. Undo takes all of it back.
- When the spot can't take a link, the card's red warning box says why (see Refusals) and the click
  does nothing.

### Auto
- Click a field loop. The tool plans links where the loop runs 9 to 50 m from a road. It adds links
  until no point on the loop is more than **longest drive** (default 400 m) from a link along the loop,
  or until no spot is left.
- Card numbers: **longest drive** (400 m), **links apart** along the road (100 m), **from junctions** (15 m; the user, 2026-11-15, was 30 m).
- Each planned link has a tick box and a number on the map. **Lay N links** lays the ticked ones.
  Nothing is laid before that. Undo takes the whole batch back.
- When the target can't be met, the card says so and shows the best this field gets
  ("Can't get under 400 m ... 612 m is the best for this field").
- Planned spots avoid the edges of a stretch that fits (in the mock, about 15 m clear each side).

## Refusals

Checked in this order. The first one that applies is shown.

| When | The card says |
|---|---|
| No road square across within 50 m | No road within 50 m square across from here. |
| Loop under 9 m from the near lane | The loop is only X m from the near lane here. The link and its Y need 9 m. |
| Loop more than 20° off the road's line | The loop runs X° off the road here. Up to 20° is allowed. |
| The T within 15 m of another junction | The T would be X m from another junction. It needs 15 m. |
| The T within 100 m of another link's T | Another link's T is X m away along the road. Links stay 100 m apart. |
| The road there is not two one-way lanes | (wording at build time; the farm-road T needs a road of one-way lanes) |

## Also agreed (2026-11-15)

1. **Tool bar:** CONNECT, after junction.
2. **Behind the junction beta switch:** it lays the junction tool's farm-road T, which is still BETA,
   so it shows only when the junction beta is on.
3. **Click lays** the link, Y and T in one step. One undo takes it all back.

The user agreed this spec on 2026-11-15. Build from it.

## For the build session

- Build on the farm-road T code in `JxBuild.lua`. Don't copy it.
- Find out how the new T is recorded as a junction (number, junctions file), so the junction tool sees
  it later and a junction clear near it doesn't take it apart.
- Offline first: the j20 site from savegame3 (lanes at z 41.4 / 37.7, loop at z 53.5) in the junction
  harness. Then in game with a test card on Welker savegame3.
- Multiplayer: the tool edits the network like the other tools. The MP beta's area locks apply
  (`project-multiplayer-beta`).

## Built (2026-11-15, not yet tried in game)

- `scripts/editor/FieldLinkTool.lua`: the tool. It hooks into Mouse, Draw, TypedEntry, FlyoverEditor and the
  HUD the way road runs does. The icon is cell 18 in `textures/tool_icons.dds`. The help entry is in Help.lua
  and the manual.
- The T is laid by the junction tool's own place code (`applyJunctionPlace`), as place mode lays it.
- How it was built, not set by the user:
  - **from junctions** is a number on the card in both modes. At j20 itself a far-lane fork sits 16 m away,
    so 30 m refused j20. The user set the default to 15 m (2026-11-15).
  - A link whose T's route check finds a route nobody laid, or a turn that can no longer be driven, is taken
    back on its own, with the reason. Offline, with from junctions at 15 m, one auto link at x 444 broke 16
    turns of a junction next to it. The check caught it.
  - Auto mode works each link out again just before laying it, on the network as the links before it left it.
- Offline: `tools/junction-harness/fieldlink.lua` (one link or AUTO=1, before/after picture) and
  `fieldlinkcard.lua` (the real card in both modes). On Welker with your j20 wiring taken out, j20 lays your
  farm-road T with all 12 routes as meant, and auto plans 3 to 5 links round the 3 km loop.
