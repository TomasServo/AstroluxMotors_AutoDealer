# Astrolux economy parity release gate — 2026-12-05

User: fix cash and bank integration prior to next release. Owner: current Codex chat, codex/car-cubes-integrated-20261205. Existing task authority supersedes historical global freeze. Main only; no Workshop publication.

## Findings
Installed TSB bank adapter was present and read serviceBalance; no evidence established why the screenshot showed zero. Astrolux cash independently counted recursive vanilla bills and bundles while excluding favorites. TSB counts unequipped bills in hand or supported carried wallets, including favorited bills, excluding bundles and loose bills in other bags. Thus cash parity was not guaranteed. Missing TSB accounts were returned as zero by serviceBalance.

## Correction
Optional server cash-adapter registry selects the active provider without changing bank registrations. TSB physical cash collection mirrors its supported wallet eligibility and validates the selected total against canonical vendingCash before displaying/charging. Any provider error, disagreement or ambiguous multiple provider registration fails closed; no silent fallback on adapter errors. Existing exact-item debit/rollback stays in place. No TSB server code is edited. Standalone vanilla cash remains supported when TSB is absent.

TSB bank balance is checked against vendingAccountBalance using the authenticated server player. Missing account is a visible error, established zero remains valid. Other economy balance callbacks retain actor as their first argument; optional second player argument is backward compatible. Bank provider errors now reach kiosk status rather than silently disappearing. Display and charge use the same providers.

## Evidence and release gate
Existing full suite passed after implementation; new economy-cash-adapter.lua passed separately: nonzero bank balance, missing/zero distinction, favorited wallet bills, bundle exclusion, provider disagreement, exact wallet charge/rollback, standalone mode and another bank provider. All staged files parse. Independent non-author review passed; inaccurate favorite-cash error wording was corrected. No live installation or purchase claimed.

RELEASE BLOCKED until main-native verification compares kiosk CASH/BANK with ATM for the same account, verifies a purchase and failed-purchase funds preservation, and checks restart persistence. Menu and glass native acceptance also remain pending. Only one client available; simultaneous multiplayer remains deferred. Do not publish Workshop as part of this patch.

Staging preserves installed Server.lua and only adds error display there; no overwrite with divergent repository Server baseline. Combined payload: C:/Users/heroe/Documents/Codex/2026-12-01/f/work/kiosk-fixed-fonts-payload.json. Unexecuted installer checkpoints and verifies main before applying exact reviewed files. Client closure pending.

## Installed on main — acceptance pending

Installed the reviewed combined Astrolux UI/economy/glass overlay after verifying the server was empty and the client closed. Verified checkpoint: /home/steve/pz-main/default-20261113/checkpoints/kiosk-fixed-fonts-main-20261206T014034Z/profile.tar.gz; SHA256 e69fc2c4fe751efcff79fa3804a8856f70f8da188b7c8232576a5c874e4af949; 5,976 profile files verified. Exactly 13 Lua files changed/added; all 2,864 package files match main and client. Main restarted ready, PID1618355, startup log offset27498172. Client reopened; manual join requested. Final regression run has75 PASS markers including runtime syntax, economy parity and glass tests. Native visual, balance/purchase and durability acceptance NOT yet confirmed. Workshop and retired dev untouched. Receipt: C:/Users/heroe/Documents/Codex/2026-12-01/f/outputs/kiosk-fixed-fonts-main-install.json.
