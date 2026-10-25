# Issue 18: wheel zoom lost - what rnap84's log says

Read 2026-10-15. Log: `log_2026-10-14_22-55-56.txt` (attached to issue 18 by rnap84).

## Setup

- Our mod 1.0.2.2 (build 304), AutoDrive 3.0.1.4, Courseplay 8.1.0.3, QuickSelector 1.2.0.0, about 50 mods.
- 3 h 50 min of play, 60 editor sessions. Workers (Courseplay and AutoDrive) running the whole time.

## What is cleared

- **Our wheel hook does not eat the wheel.** The probe logs the first 6 wheel events after every exit. 174 were logged, 173 passed through (`swallowed=false`). The one swallow had an AutoDrive pull-down list open, which is correct behaviour.
- **No foreign mod is adding or removing action events.** The 2026-09 tester's mystery "+53" is not here. Every change across an editor cycle is one of: our own three keys re-registered (+3), TAKE_SCREENSHOT coming and going (a game quirk), or a real state change (worker started or stopped on the vehicle, player on foot).
- **AutoDrive's wheel flag is not stuck.** A stuck flag would show as `swallowed=true` lines. There are none after the suspect exit.

## What is new

### The player left the vehicle while the editor was open - three times

Sessions ending 20:01:28, 21:08:59 and 21:20:45 started in a vehicle and ended on foot (`after: inVehicle=false context=PLAYER`). The editor has no code that leaves a vehicle, and the vehicle keys should be inactive under our input context, so how this happens is unknown.

Candidate: the game's click-to-switch (left click on a vehicle with the cursor shown enters it). AutoDrive only disables it while AutoDrive's own editor mode is on; our editor does not set that, so a click on a vehicle seen from above may switch the player into it. That explains switching, not leaving to foot, so it is only part of an answer.

Consequence either way: on exit, `GuiTopDownCamera:deactivate()` hands rendering back to the camera it took over from at entry - the old vehicle's camera - while the player is now somewhere else. The vehicle the player is in later zooms a camera that is not the one on screen until something re-activates it (entering a different vehicle, pressing C, reloading). This matches the user's own recovery recipe ("tab into a different tractor"). It cannot be the whole story, see below.

### The end of the log

- 22:32:03 the tester switches into a vehicle with QuickSelector.
- 22:32:22 to 22:38:14: **twenty** editor sessions of 2 to 10 s each, no tools used, and after almost every exit a burst of 4 to 6 wheel clicks within a second or two - all reaching the vehicle camera.
- 22:40:04 to 22:40:07: one more 3-second session.
- 22:40:07 to 22:55:42: fifteen minutes in the same vehicle (a Courseplay job is started at 22:49:31, so the tester is active), **not one wheel event reaches any vehicle camera**. Then save and quit.

Reading: the tester was trying to make it happen by toggling in and out and testing the wheel after each. The 21st toggle did it. From then on the game's zoom action never fires for the wheel, so nothing reaches AutoDrive's hook or ours. (Caveat: the log cannot prove they scrolled during those 15 minutes.)

Possibly the same dead state earlier: 21:44 to 22:27 is 43 minutes of farming with a dozen vehicle changes and zero wheel events reaching a camera, until five arrive at 22:27:34 right after QuickSelector was used.

### What that means

The loss is **upstream of our hook**. The in-vehicle zoom goes mouse wheel -> game input binding -> `CAMERA_ZOOM_IN_OUT` -> `Enterable.actionEventCameraZoomInOut` -> `VehicleCamera:zoomSmoothly` -> AutoDrive's hook -> ours. The probe sits at the end of that chain and sees nothing, so the break is in the first three steps. Those are engine code; we cannot read them, only measure around them.

## Next steps

1. **Three-level wheel probe, always on, cheap.** Count raw wheel events in our own `mouseEvent` (mods get every mouse event), count calls into `Enterable.actionEventCameraZoomInOut` (wrap it), count arrivals at `zoomSmoothly`. When the wheel is dead the three counters say which step dropped it.
2. **A console command for testers** (`FlyoverWheelReport`): current input context, cursor shown or not, the rendering camera node versus the entered vehicle's active camera node, whether the entered vehicle's `CAMERA_ZOOM_IN_OUT` event exists and is active, AutoDrive's wheel flags, the three counters. One line to paste into the issue.
3. **Harden the exit.** Re-activate the camera of the vehicle the player is in *now* (or the player camera on foot) instead of trusting the camera from entry. Log loudly if the controlled vehicle changed during the session, and consider closing the editor when it does.
4. Check whether click-to-switch is live in the editor (left click on a vehicle from the flyover). If it is, block it while the editor is open.
