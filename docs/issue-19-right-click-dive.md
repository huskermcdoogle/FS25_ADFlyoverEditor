# Issue #19 - park button Ctrl+right-click: what we found (2026-10-15)

## The short version

He says three things stopped working after installing the Flyover Editor:

1. Ctrl + right-click on AutoDrive's **P** button (set park destination).
2. Right-click-drag to move a waypoint in AutoDrive's own editor mode.
3. Quick Selector's double right-click to open its HUD (it still opens with its key, Right Ctrl).

All three are the **right mouse button**. Two of them are not even ours or AutoDrive's.

Ctrl is a red herring. In AutoDrive, `Hud.lua:214` wires the P button so that a plain right-click
and a Ctrl+right-click both call `input_setParkDestination`. If right-click reached AutoDrive at
all, the park target would be set with or without Ctrl. It is not reaching it.

## What our mod does with the mouse while the editor is closed

Checked in the released code (v1.0.2.2 = main `c2df65b`):

| Place | What it does when the editor is closed |
|---|---|
| `scripts/Wrappers.lua` wrapper 1 (`AD.mouseEvent`) | Passes straight through. Only swallows when `ADFlyoverEditor.active` is true. |
| `scripts/Prelude.lua` `P:mouseEvent` | Offers the click to the HUD launch button, then to the editor. |
| `scripts/Launch.lua` `L.mouseEvent` | Takes **left** button only, only over our launch button, only if it was drawn in the last 500 ms. |
| `scripts/editor/FlyoverEditor.lua:3604` | Returns immediately when not active. |
| `scripts/Launch.lua` `L.update` | Re-registers our three actions (Left Alt+F, reset, settings) when the input context changes. Keyboard only. |

Nothing touches the right button. Nothing changes AutoDrive's modifier flags
(`AutoDrive.leftCTRLmodifierKeyPressed` etc. are set only inside `AutoDrive:keyEvent`).

## Our save/restore in the logs here

Every editor cycle in tonight's logs ends with:

```
input context reverted.
whole-hud restore ... events changed: no change
action events changed across the cycle (hud order=symmetric): no change
```

The only exception is one cycle that gained `+AD_FLYOVER_TOGGLE/SETTINGS/RESET_THEME x1`, which is
our own key following a context change. Harmless, already known.

## What we could not check

- The engine's dispatch of `mouseEvent` to mod listeners is C-side. The extracted game scripts
  do not contain it. So we cannot prove from source whether a bound action can eat a right button
  before mods see it.
- We do not have Quick Selector. Its source would tell us whether it reads the right button
  through `mouseEvent` (like AutoDrive) or through an action binding.
- His game log, his AutoDrive version, his mod list.

## The one test that settles it

Our editor logs every mouse press **before** it checks whether the editor is open
(`FlyoverEditor.lua:3597`), when debug logging is on. So:

1. Open the editor, gear icon, turn on **debug logging**, close the editor.
2. Back in the vehicle, with AutoDrive's HUD up, right-click the P button twice.
3. Alt+Esc, copy `log.txt`.

If the log shows `click button=3 active=false` (or `button=2`), the right button IS reaching mods,
and the fault is inside AutoDrive or Quick Selector's handling. If no such line appears, the game is
not delivering the right button to mods at all, and no mod-side restore could cause that.

## What we need from him (goes in the reply)

- Game log from a session where it failed, taken right after it failed.
- AutoDrive version and Flyover Editor version.
- Does it fail in a fresh session where the Flyover Editor was **never opened**, or only after it
  was opened once? This splits "installing the mod" from "the editor's input save/restore".
- Does **left**-click on P still work? Does right-click do anything on any other AutoDrive HUD button?
- Two subtractions, one at a time: remove `FS25_ADFlyoverEditor.zip`; separately remove Quick
  Selector. Which one brings right-click back?
- Any mouse software with a per-game profile (Logitech G Hub, Razer Synapse) or Steam Input enabled
  for FS25.

## Possible causes, ranked

1. **Quick Selector grabbing the right button.** It says "when the HUD is open, all controls are used
   to interact with Quick Selector". If it thinks its HUD is open, or registers an action on
   `MOUSE_BUTTON_RIGHT`, it could be consuming the button for everyone. Its own double-click
   detection failing too fits a mod stuck half-open.
2. **Stale modifier flag in AutoDrive.** `mouseEventStartMovingNode` refuses while Alt/Ctrl/Shift
   flags are set. The flags only update on key events. Explains the drag, does not explain Quick
   Selector. Weak.
3. **Our input save/restore.** Clean in every log we have. Never seen it affect a mouse button, only
   keyboard actions and the wheel (#18). Would show up as a warning in his log if the event count
   dropped.
4. **Something outside the game** (mouse software profile switching when a new process starts).

## Reply draft for #19

> Thanks for the detail. Here is what I can tell you from the code.
>
> In AutoDrive, a plain right-click on P and a Ctrl+right-click on P do exactly the same thing
> (`Hud.lua`, line 214 in 3.0.1.4: both call `input_setParkDestination`). So this is not about
> Ctrl. The right mouse button is not reaching AutoDrive at all on your machine. That also fits the
> other two things you listed: right-drag of a waypoint, and Quick Selector's double right-click.
> All three are the right button. Two of them are not AutoDrive code and none of them are mine.
>
> While the Flyover Editor is closed, this mod does not look at the right mouse button anywhere. It
> watches for a left-click on its own launch button and for Left Alt+F, and that is all. Every
> editor open/close logs the input state before and after, and in every log I have here it comes
> back identical.
>
> I can't see your setup from here, and with 40+ mods loaded the interactions are not something I
> can guess at. So I need you to run one test and send me one file:
>
> 1. Open the Flyover Editor, click the gear, turn on **debug logging**, close the editor.
> 2. Get in the vehicle with the AutoDrive HUD up. Right-click the P button twice. Try the
>    waypoint drag once.
> 3. Alt+Esc to the desktop and copy `Documents/My Games/FarmingSimulator2025/log.txt`. Attach it
>    here.
>
> The editor logs every mouse press it sees, whether or not it is open. If your right-clicks show
> up in that log, the button is reaching mods and the problem is inside AutoDrive's or Quick
> Selector's handling. If they do not show up, the game is not delivering the right button to any
> mod, and that is not something a mod's control save/restore can cause.
>
> Also useful:
> - Your AutoDrive version and Flyover Editor version.
> - Does it fail in a fresh session where you never opened the Flyover Editor, or only after you
>   have opened it once?
> - Does left-click on P still park the vehicle?
> - Remove only `FS25_ADFlyoverEditor.zip` and test. Then put it back and remove only Quick
>   Selector and test. Which one brings right-click back?
> - Any mouse software with a per-game profile (G Hub, Synapse), or Steam Input on for FS25?
>
> With that log I can tell you where the click dies. Without it I would be guessing.

---

# Part 2 - the "lost Left Alt key" (Alt+F opens nothing, F flicks the lights)

## Cause, confirmed in the game's own files

- The base game binds **Left Alt + F** to `TOGGLE_LIGHTS_EXTERNAL`
  (`profileTemplate/inputBindingDefault_KeyboardMouse.xml`, and line 169 of your inputBinding.xml).
- That action is registered through `Lights.externalActionEventRegister`, which runs via
  `registerExternalActionEvent` - the interaction trigger you get when standing at a vehicle on foot.
- Our `AD_FLYOVER_TOGGLE` had the identical binding. Two actions with the same keys in the same
  context: the game disables one. Whichever registers later wins. When you walk up to a vehicle,
  the game's one registers after ours, ours is switched off, and Alt+F toggles that vehicle's
  lights instead. It stays off until the game next rebuilds bindings (vehicle change, context
  change), which is when `Launch.update` re-registers ours - "it comes back eventually".
- Precision Farming was a bystander. It just rebuilds vehicle action events often.

## Change made (uncommitted)

Alt + F is kept so existing players lose nothing. **Left Alt + V** is added as a second binding on
the same action - the game allows two keyboard bindings per action (`CAMERA_ZOOM_IN_OUT` has wheel
and Page Up; Advanced Farm Manager's menu has two too). Alt + V is free in the game's default
template (Alt + f, n, p, x taken) and in every mod in your mods folder (Alt + 0, numpad 0, b, g,
delete, t taken). When the game disables the Alt + F binding at a vehicle, Alt + V still fires:
conflict resolution works per binding, not per action (`resetActiveActionBindings` comment in
`Vehicle.lua`). Edited: `modDesc.xml`, `README.md`, `docs/manual.md`, `docs/mod-description.md`,
`scripts/editor/Help.lua`, `scripts/editor/Locale.lua` (German), `scripts/Launch.lua` (warning text
and the keyEvent fallback, now V or F), `CHANGELOG.md` (Unreleased). A player who rebound the key
keeps theirs.

Not tested in game yet. Test: stand at a parked vehicle on foot, press Alt + V - editor must open,
lights must not change. Then Alt + F - lights toggle as the game intends.
