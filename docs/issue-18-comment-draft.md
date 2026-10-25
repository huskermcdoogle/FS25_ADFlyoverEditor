Thanks for the log, @rnap84 - it told us a lot.

**What it showed:** our mod is not eating the wheel. Every wheel click after you left the editor went straight through to the camera (173 of 174; the one exception was an open AutoDrive pull-down list, which is correct). No other mod is adding or removing key bindings either. When the zoom is dead, the game's own zoom action simply stops firing for the wheel, before AutoDrive or we ever see it. That part is engine code we cannot read, so we need one more measurement from a machine where it happens.

**Test build:** https://github.com/huskermcdoogle/FS25_ADFlyoverEditor/releases/tag/v1.0.3.1-test1 (marked pre-release, not a normal update). It is 1.0.3.0 plus a wheel probe and a console command. Replace your `FS25_ADFlyoverEditor.zip` with it while the game is closed.

**When the wheel dies:** open the console (`~`), type `FlyoverWheelReport`, and paste the one line it prints here, together with your `log.txt`. That line says which link in the chain dropped the wheel, and that decides the fix.

Also in this build: on leaving the editor the screen is put back on the camera of the vehicle you are in at that moment, not the one you started from. It may already help; please say if the problem still comes back.

@jlansink - the same build and the same request, if you have a moment.
