# North- and west-facing car cubes

## Candidate status

Implemented and tested offline; not installed or native-game accepted.

The user requested a feature in Astrolux Motors Auto Dealer to add or subtract the hidden north- and west-facing car cubes on December 5, 2026. This task authorizes this feature candidate and its regression checks. It does not merge, install, restart a server, or publish to Workshop.

- Owner: `/root`, current Auto Dealer feature task.
- Server implementation delegate: `/root/dealer_cube_server`, restricted to the existing server setting dispatcher and its new regression.
- Independent non-author reviewer: `/root/dealer_cube_research`; no blocking findings on the runtime hashes below.
- Base: `db9001f80cc01fb6d0baf362280dc3a4e6cd37db`, `codex/admin-context-menus-20261202`.
- Candidate branch: `codex/dealer-rear-car-cubes-20261205`.
- Main, the previously approved menu branch, existing installed packages/worlds, and Workshop are unchanged.

## Use

Stand at a ready Astrolux tower and right-click. In multiplayer, use an administrator account:

**TSB Admin → Astrolux Tower → Astrolux Car Cubes (tower coordinates)**

| Control | Effect |
| --- | --- |
| Add North-Facing Car Cubes (3) | Display all three existing north-facing car cubes. |
| Remove North-Facing Car Cubes (3) | Hide those three cubes. |
| Add West-Facing Car Cubes (3) | Display all three existing west-facing car cubes. |
| Remove West-Facing Car Cubes (3) | Hide those three cubes. |

Each direction shows the appropriate Add or Remove action for its current saved state. The two choices are independent and belong to the tower identified by the menu coordinates. They are shared with other players through authoritative server snapshots. A normal single-player owner can also use the controls without debug mode; when the existing admin-menu regrouping does not apply, the cube submenu appears directly in the world context menu. Registered towers in the bundled single-player demo receive the cube controls without gaining the demo's restricted construction or deletion controls.

The cubes are existing decorative vehicle-display bays, including their car images, platforms, frame and glass. They do not spawn or remove driveable vehicles. The existing exposed middle-tier north frame remains when the north cubes are hidden. The east/south bays and the player's view cutaway keep their current behavior.

Existing saves default to both rear directions hidden. No save migration, new artwork, world-object deletion, collision change, or vehicle/inventory change is required.

## Implementation

`northCarCubesEnabled` and `westCarCubesEnabled` live on the existing tower record. The existing `TSBAstroluxRelease` setting command accepts `setting='carCubes'`, a north/west `edge`, and a strict boolean `enabled`. It retains the existing administrator, living-player, ready-tower, ground-floor, proximity and throttle checks. Explicit desired states make repeated requests idempotent. The client waits for authoritative state instead of modifying a local world record.

The release renderer now reads those saved values for each tower. The previous rear-bay toggle was only wired to the legacy lab renderer. The legacy lab controls and historical geometry are unchanged.

Five runtime files change:

| Relative to `mods/PZ_TSB_AstroluxStructure/42/media/lua/` | SHA-256 |
| --- | --- |
| `client/TSBAstroluxStructure/AdminContextMenu.lua` | `829ef110c5f7f195ce649b26fcd68555ad04f81e2b12a895547497458a4a5db4` |
| `client/TSBAstroluxStructure/CarCubeMenu.lua` (new) | `71b39c5b2937230cb31e05484a33d8243624aa22e0c77fcaa3ecda884d86b6cc` |
| `client/TSBAstroluxStructure/ReleaseClient.lua` | `8afe2cb1ee3b5018a81441eec3e345cc2ab017926373082ddf0233dc1b26465b` |
| `client/TSBAstroluxStructure/ReleaseVisual.lua` | `6279e8ed8eca614d46170c918cc37c617f434cfb8962abd32eed9ba125395079` |
| `server/TSBAstroluxStructure/ReleasePlacement.lua` | `ec6d5cd6d95d7f165e05ae035b98399e9217e717b66c44682d4d3a9e9e12643d` |

Runtime CRLF bytes are preserved. `docs/RUNTIME-SHA256.json` updates only the affected runtime entries, including the previously unlisted admin-menu file.

## Executed validation

- `npm test`: all **33 Lua regression suites passed**; all **284 runtime Lua files parsed** using the project's Fengari runner.
- New server test uses the real Records, ReleaseAccess and ReleasePlacement modules. It checks two-tower/two-side isolation, strict inputs, denied requests, no world-object access, broadcasts, default values, simulated ModData/module reload, late-join snapshots, single-player access and throttling.
- New client test invokes the actual release menu and renderer dispatch. It checks correct target IDs and commands, no premature local mutation, stale-menu idempotence, duplicate/probe protection, normal single-player/demo access, all four north/west combinations, three cubes per side, original north-frame behavior, other-tower isolation and player cutaway.
- Admin grouping test verifies the new submenu retains callbacks, tooltips and native menu parent links. Its pre-existing completion message lacked the `PASS` marker required by `tests/run.cjs`; that marker is corrected so the suite can complete.
- Independent reviewer reran five relevant suites and reviewed the exact runtime hashes above. No blocking findings remain.
- `git -c core.whitespace=cr-at-eol diff --check`: passed.

These are source and simulated-runtime tests. They are not native screenshots, a real save/restart test, a multiplayer acceptance result, or proof that any installed copy contains this feature.

## Astra integration and native acceptance

When development installation is authorized, inspect the actual current Astra checkout and installed Auto Dealer files first. Integrate this narrow feature into that current version, preserving newer local fixes and unrelated work; do not replace the whole installed mod from an older repository snapshot. Include the new `CarCubeMenu.lua` module. Record the final integrated commit and hashes.

Use the existing coordinated development installation procedure, with the development world checkpoint and exact-file rollback copy. Keep the development server and clients on matching mod files. Do not change production or Workshop.

1. Verify the new submenu in the actual game, with no duplicate entries or accidental cube changes when opening it.
2. Exercise north only, west only, both, then neither. Each enabled side must show exactly its three existing cubes. Confirm the east/south cubes, glass/platform/frame draw order and retained hidden north frame from representative positions and zoom levels.
3. Confirm existing player cutaway and ground-floor visibility still work, and check frame pacing with both rear sides enabled.
4. Where two towers are available, confirm editing one leaves the other unchanged and each submenu identifies the correct coordinates.
5. Verify another connected client receives each change and a late join/reconnect sees the saved state. Verify a non-admin cannot change it.
6. Save and restart the same development world, then confirm both choices persist. Restore the pre-test choices after acceptance checks.
7. Inspect current client/server logs, capture an actual in-game menu/tower screenshot, and report installed commit, native results, remaining issues and rollback location.

No native installation or testing was performed by this candidate-preparation task.
