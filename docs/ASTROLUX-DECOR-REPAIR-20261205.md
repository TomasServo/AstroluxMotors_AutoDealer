# Main tower furnishing repair — 2026-12-05

Owner: Codex /root. Independent reviewer: /root/terrain_review.
Authority: user explicitly requests repair of latest furnishings and square surround on MAIN, preserving world/player data. Latest material instruction selects the same dark grey interior border tile. Dev remains retired; Workshop untouched. This authorized task supersedes the historical global freeze within this scope only.

Observed installed dependencies were stale: 35-entry profile retained the retired green lamp; ReleaseAssembly.publish and ReleaseRugOrder used native grouped removal, deleting the sibling pieces of couches and rugs. The latest source profile has 34 entries, otherwise identical. Native table removal also adjusts tabletop offsets, so publication now restores captured offsets before final transmission.

Repair is an explicit admin operation for a nearby ready tower. It restores only missing template couch/rug pieces, rejects foreign/duplicate pieces and occupied repair slots, removes only the owned obsolete lamp, and restores known template render offsets. Kiosk identities, stocked containers, player inventory and other furniture are retained. Closed entrances reject repair to avoid recreating intentionally hidden rugs. Server verifies eight rug pieces and four couch pieces after publication. No periodic furnishing regeneration is added.

Surround is an explicit admin operation affecting only floors in the reviewed 15x15 square (relative -1 through 13). Material: floors_interior_tilesandwood_01_29, matching the inner dark border. The diagonal exterior portions become the same dark tile; white interior remains white. Original terrain remains journaled for tower deletion. Unknown or altered floors reject the whole operation before mutation. Replay is a no-op; no vegetation or other objects are removed by paving.

Deployment must overlay only reviewed dependencies and new repair files, with complete main checkpoint and matched client hashes. Do not replace the full package from the source checkout: it contains unrelated differences. Native acceptance and restart persistence remain pending until recorded. North/west car-cube checks follow furnishing acceptance; simultaneous multiuser acceptance remains deferred by user.

Independent review: /root/terrain_review found no blockers and independently passed the three new regression tests. Full suite and diff check pass. Native acceptance remains pending.

## Main native acceptance

Applied to existing tower structure:13574:3076 on 2026-12-05. Native UI and server audit confirmed six missing furnishing pieces restored, one retired lamp removed, eight rug pieces and four couch pieces present. Both couches and all four rugs visually complete; obsolete green lamp absent. Surround updated 105 floors, with 81 exterior original floors journaled. The matching dark-grey square was visually verified; white interior preserved. Native save completed successfully after both operations.

North-facing cube add command was acknowledged and its button changed to Remove; west-facing control still showed Add. Exterior rendering and restart persistence have not yet been accepted. User input interrupted subsequent UI checks, so controls were left with the user pending confirmation. Map marker and remaining cube checks are still open. Workshop unchanged.

## Cube controls, map marker, and restart check

On 2026-12-05 both north and west settings passed native add, remove, and re-add acknowledgements independently. The other edge retained its setting. Both were left enabled. The map action opened the native world map and displayed the Astrolux Motors logo at the tower. Close and map actions worked on retry; no handler error was observed. The front six cars were visible, but the optional rear north/west cubes still require distinct visual acceptance.

The client exited normally. Main occupancy was verified at zero before a graceful stop. Checkpoint: /home/steve/pz-main/default-20261113/checkpoints/astrolux-persistence-20261205T204257Z/profile.tar.gz; SHA256 da4f0d8df4d60686f091188e152850ff527640fb5cb118608e1c19a74575a856. All 5,959 profile files were verified in the archive. All 2,860 package files remained unchanged. Main restarted as PID 1113460, startup log offset 26740197, and reached SERVER STARTED on ports 31337/31338. The matched client reopened; manual reconnect is pending. Saved-world visual acceptance, marker persistence and deduplication remain open.

One client SyncIsoObject BufferUnderflowException occurred at frame 7625 before these cube/map checks; no second occurrence appeared before normal exit at frame 55855. Its origin is not established. Check the fresh client session before concluding acceptance. No runtime files changed during these checks. Dev and Workshop were untouched.

## Post-restart reconnect acceptance

Admin rejoined MAIN on 2026-12-05. Native interior inspection confirmed all four complete rugs, both complete couches, no obsolete green lamp, and the matching dark-grey square surround with white interior retained. Tower Manager showed both north and west controls as Remove, confirming both enabled settings survived the restart.

Opened the world map using the native map button BEFORE invoking the tower marker action: the Astrolux logo was already present at the tower. Repeated Mark Tower on My Map returned to the same marker without a visible change or error. The targeted marker regression passed exact symbol-count deduplication and reload checks; native visual inspection alone cannot distinguish coincident duplicate symbols.

Targeted north/west client and server regressions passed, including three bays per enabled side, independent settings, permission checks, broadcasts, reload, and player cutaway. Native independent add/remove/re-add and restart settings checks passed. Exterior inspection still shows only the six front vehicles distinctly; the rear bays are obscured by the existing tower geometry. Their distinct native visual acceptance remains OPEN, not passed by inference from button states or mocked renderer dispatch. No rendering exception or new non-startup ERROR appeared in the fresh client log, and the previous SyncIsoObject BufferUnderflowException did not recur during these checks. Existing startup animation-directory and map-definition warnings remain.

Client left joined as admin outside the tower, map and manager closed. No runtime changes, no additional restart, no Workshop or dev operations this session. Simultaneous multiuser acceptance remains explicitly deferred.

## Temporary rear-cube inspection candidate

User explicitly approved an admin inspection view on 2026-12-05. Added a local-only selected-tower inspection panel with levels 1-3 and explicit Close Inspection / Restore Tower. Inspection draws only the enabled north/west bays on the selected tier, suppressing the obstructing roof/front/core/canopy layers. Normal rendering is unchanged after close. No records, world objects, commands, or saved settings are written. Revoked access, leaving proximity, tower removal, and disconnect close inspection. Current server-authorized enabled settings still determine which bays are shown.

Full source suite passed, followed by the new dedicated inspection test. Independent reviewer /root/cube_inspection_review found no blockers and independently passed inspection, rear-cube client, and manager checks. Native installation/layout/tier acceptance pending client closure. Three-file exact overlay prepared in f/work/cube-inspection-main-payload.json; no live changes yet. Workshop untouched.

## Inspection installation on MAIN

Installed reviewed source df0f112e939d128ad8207cfca2ba5b7d92ac8b44 on local date 2026-12-05. Client was closed and main occupancy verified zero. Full checkpoint /home/steve/pz-main/default-20261113/checkpoints/cube-inspection-main-20261206T010735Z/profile.tar.gz verified all 5,967 files; SHA256 d3775b9cb07b2433ce6f93b1b0197fd6525459f26256166d11754b3404c2ddcb. Only three inspection runtime files changed. All 2,861 installed package files matched server and client. Main restarted PID 1562275, log offset 27117554. Normal matched client reopened; native inspection checks pending reconnect. Exact receipts: f/outputs/cube-inspection-main-install.json and cube-inspection-main-start.json. Workshop and retired dev untouched.

## Final native inspection acceptance - 2026-12-05

Admin rejoined MAIN after the inspection installation. All three level buttons were exercised. Each selected level visibly rendered two separate rear vehicles in their respective north/west bays, with platforms, glass outlines and structural frames. Level-specific vehicles and heights changed correctly. This closes the previously OPEN distinct rear-bay visual check.

Close Inspection / Restore Tower removed the temporary view and restored the normal interior cutaway immediately. After walking outside, the normal three front display tiers, canopy, branded roof and roof surface returned. Manager and inspection panels were closed. Both rear settings remained enabled; no saved settings or world objects were changed by inspection. Restored rugs/couches and dark-grey surround remained intact, with no obsolete lamp.

Current client console had no non-startup ERROR or inspection/rendering exception. Main remained active; the current server log showed startup map/fence/property warnings but no subsequent runtime ERROR during this acceptance. Existing startup warnings are not claimed resolved. Prior independent cube controls, marker persistence/dedup regression and restart acceptance remain valid. Simultaneous multiuser testing remains deferred by the user; no second-player acceptance is claimed.

Requested single-client acceptance is complete. Client remains joined as admin just outside the tower; inspection is closed. Workshop and retired dev were untouched. Exact installation receipt nativeAcceptance updated in C:/Users/heroe/Documents/Codex/2026-12-01/f/outputs/cube-inspection-main-install.json.
