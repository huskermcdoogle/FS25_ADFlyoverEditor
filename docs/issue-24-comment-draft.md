Thanks for the report - it was our bug, not AutoDrive's. Fixed in **1.0.3.1**:
https://github.com/huskermcdoogle/FS25_ADFlyoverEditor/releases/tag/v1.0.3.1

**What happened:** AutoDrive saves a parking spot as a place in its list of names (for example "the 4th name"), not as the name itself. When a name is deleted, every later name moves up one place, and AutoDrive fixes the parking spots for that. But when you then pressed **undo** in the flyover editor, the name came back and the parking spots were *not* moved back. So every vehicle parked at a later name now pointed at the name before it. Each delete + undo moved them one more step - that's the "rotating".

This also happened when you deleted a point that had a name on it, then undid it.

**Now:** undo and redo keep every parking spot on its own name. Only a vehicle parked at a name that is really gone has its parking spot cleared, the same as AutoDrive does.

**Your existing parking spots:** the update can't know which ones were already moved, so please check your vehicles once and set the parking spot again where it's wrong.

If it still happens on 1.0.3.1, please attach your `log.txt` and tell me roughly what you did just before. I'll leave this open for a few days in case it comes back.
