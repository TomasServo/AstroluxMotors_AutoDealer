# Astrolux kiosk fixed fonts — 2026-12-05

Owner: current Codex chat, branch codex/car-cubes-integrated-20261205.
Authority: user requested fixing the menu and preventing program font-size changes from changing its font size. Current task authorization supersedes the historical blanket freeze. Main is the authorized install target; dev retired; Workshop untouched.

## Change
Kiosk-local Code body font (native 16px line height) and Dialogue headings (20px) replace size-dependent standard UI fonts. B42 TextManager loads these from assets without size-directory variants. Global UIFont and player options remain unchanged. Explicit button widths are restored after native construction, which otherwise expands them using the global font. Native input fonts, rich-text defaults, checkbox metrics, dropdowns, nested controls and dynamic admin controls are pinned locally. Repeat application preserves custom list-row heights. Preview labels are shortened and reviewed trade labels bounded.

## Validation
Full node tests/run.cjs suite passed. New regression tests five simulated global font scales, button widths, native input propagation, rich text, checkbox metrics, nested/dynamic controls, preservation of global values and custom list heights. All seven staged installed-baseline Lua files parse. Independent non-author menu_font_review approved source and staged overlay, independently ran fixed-font regression. Native visual acceptance remains pending.

## Installation
Prepared seven-file UI-only overlay from current installed files, preserving installed My Audio and delivery-retry features plus unrelated newer fixes. Payload and before/after hashes: C:/Users/heroe/Documents/Codex/2026-12-01/f/work/kiosk-fixed-fonts-payload.json. Installer prepared but NOT executed. Requires closed client and verified empty main server; verifies all current package hashes, checkpoints and verifies the saved world, applies only reviewed UI files and updates manifests. User asked to close client. No live modifications or Workshop actions performed.

## Separate pending work
Spawn-only exclusion inside Astrolux remains pending; entrants must remain allowed. Broken-glass evidence recorded, no damage-protection fix claimed by this change.

## Installed on main — acceptance pending

Installed the reviewed combined Astrolux UI/economy/glass overlay after verifying the server was empty and the client closed. Verified checkpoint: /home/steve/pz-main/default-20261113/checkpoints/kiosk-fixed-fonts-main-20261206T014034Z/profile.tar.gz; SHA256 e69fc2c4fe751efcff79fa3804a8856f70f8da188b7c8232576a5c874e4af949; 5,976 profile files verified. Exactly 13 Lua files changed/added; all 2,864 package files match main and client. Main restarted ready, PID1618355, startup log offset27498172. Client reopened; manual join requested. Final regression run has75 PASS markers including runtime syntax, economy parity and glass tests. Native visual, balance/purchase and durability acceptance NOT yet confirmed. Workshop and retired dev untouched. Receipt: C:/Users/heroe/Documents/Codex/2026-12-01/f/outputs/kiosk-fixed-fonts-main-install.json.
