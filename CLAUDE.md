# Flyover Editor

A companion mod to AutoDrive: a flyover camera and editing tools for AutoDrive's route network. Ships to players on GitHub (`huskermcdoogle/FS25_ADFlyoverEditor`).

- Kind: Mod. Listed in `C:\Dropbox\Stuff\FS25 Mods\PROJECTS.md`. The manager session is `flyover-manager`; only it installs builds and launches FS25.
- The umbrella `CLAUDE.md` (one folder up) and `FS25_Knowledge` hold the shared rules and game facts. Read them before searching the game's Lua, AutoDrive's code or the web. Model choice per task is in `FS25_Knowledge\WORKING.md`.
- Branches: `main` is the single-player release. `claude/multiplayer-beta` is the 1.0.4.0 multiplayer beta. Branch off the one your work belongs to.
- Build: `python tools/build_zip.py` (`--release` for a release zip). Test in game: `bash tools/testbuild.sh` (builds from the commit, refuses while FS25 runs). Side sessions use `--dry-run` and let the manager install.
- Test steps go in `tools/testplans/current.xml`; the zip carries it as the in-game test card.
- Offline checks: `tools/junction-harness/` (`reg75.sh` runs all registry junctions), `tools/mp-probe/` (multiplayer stories and sim).
- The editor is split into files under `scripts/editor/`; Lua allows 200 locals per file, so run `luac -p` after merges.
- Log lines start with `[FlyoverEditor]`.
- Release notes go in `CHANGELOG.md`. Finish or pause work with `/wrap-mod`.
