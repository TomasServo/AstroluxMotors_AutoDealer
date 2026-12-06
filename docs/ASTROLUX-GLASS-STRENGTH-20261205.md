Current deployed upgrade: 500x native health, which is50x the previous10x setting. All40 live panes verified at25000health; initial upgrade repairs panes once, subsequent damage is retained. See MAIN-REPAIR-VERIFICATION-20261205.md.

Historical initial implementation record follows.

# Astrolux glass durability — 2026-12-05

User request: glass walls are too weak; make them x10 strength.
Owner: current Codex chat on codex/car-cubes-integrated-20261205. Current task authority supersedes historical blanket freeze. Main only; Workshop untouched.

## Behavior
Server-only once-per-pane migration multiplies remaining native health by ten, including closed-entrance window panels. Requires native IsoWindow, owned window/entranceWindow tag, a ready matching tower record and location within that record. Broken or zero-health panes remain broken. Doors, visual frames, foreign windows and off-site objects are excluded. Persistent object metadata prevents compounding after reload. New objects, loaded squares and periodic loaded-site scans cover existing and future panes. No global zombie/window settings changed.

## Native limitations
Installed B42 IsoWindow exposes setHealth/getHealth and persists health in save data. IsoObject.sync uses the native window state packet, which includes health. Window maxHealth has no public setter; this change raises durability, not the built-in max-health display denominator. Native explicit player weapon-smash forces zero health regardless of durability. That bypass is not changed and was disclosed to user; this is not invincibility. No broken panes are reconstructed. External admin tools that reset a previously upgraded object to vanilla max health are outside this migration; no claim of repair-tool integration is made.

## Checks
Full node tests/run.cjs suite passed, including new glass-strength.lua checks for intact/damaged/double-pane scaling, persistence idempotence, entrance windows, event handlers and protected exclusions. Independent non-author review passed with Z bounds corrected. Native main installation and live damage/restart acceptance remain pending client closure. Staged as one additional server Lua file alongside the seven-file kiosk UI overlay. No live files changed.

## Installed on main — acceptance pending

Installed the reviewed combined Astrolux UI/economy/glass overlay after verifying the server was empty and the client closed. Verified checkpoint: /home/steve/pz-main/default-20261113/checkpoints/kiosk-fixed-fonts-main-20261206T014034Z/profile.tar.gz; SHA256 e69fc2c4fe751efcff79fa3804a8856f70f8da188b7c8232576a5c874e4af949; 5,976 profile files verified. Exactly 13 Lua files changed/added; all 2,864 package files match main and client. Main restarted ready, PID1618355, startup log offset27498172. Client reopened; manual join requested. Final regression run has75 PASS markers including runtime syntax, economy parity and glass tests. Native visual, balance/purchase and durability acceptance NOT yet confirmed. Workshop and retired dev untouched. Receipt: C:/Users/heroe/Documents/Codex/2026-12-01/f/outputs/kiosk-fixed-fonts-main-install.json.
