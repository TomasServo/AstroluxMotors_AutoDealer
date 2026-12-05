# Main tower furnishing repair — 2026-12-05

Owner: Codex /root. Independent reviewer: /root/terrain_review.
Authority: user explicitly requests repair of latest furnishings and square surround on MAIN, preserving world/player data. Latest material instruction selects the same dark grey interior border tile. Dev remains retired; Workshop untouched. This authorized task supersedes the historical global freeze within this scope only.

Observed installed dependencies were stale: 35-entry profile retained the retired green lamp; ReleaseAssembly.publish and ReleaseRugOrder used native grouped removal, deleting the sibling pieces of couches and rugs. The latest source profile has 34 entries, otherwise identical. Native table removal also adjusts tabletop offsets, so publication now restores captured offsets before final transmission.

Repair is an explicit admin operation for a nearby ready tower. It restores only missing template couch/rug pieces, rejects foreign/duplicate pieces and occupied repair slots, removes only the owned obsolete lamp, and restores known template render offsets. Kiosk identities, stocked containers, player inventory and other furniture are retained. Closed entrances reject repair to avoid recreating intentionally hidden rugs. Server verifies eight rug pieces and four couch pieces after publication. No periodic furnishing regeneration is added.

Surround is an explicit admin operation affecting only floors in the reviewed 15x15 square (relative -1 through 13). Material: floors_interior_tilesandwood_01_29, matching the inner dark border. The diagonal exterior portions become the same dark tile; white interior remains white. Original terrain remains journaled for tower deletion. Unknown or altered floors reject the whole operation before mutation. Replay is a no-op; no vegetation or other objects are removed by paving.

Deployment must overlay only reviewed dependencies and new repair files, with complete main checkpoint and matched client hashes. Do not replace the full package from the source checkout: it contains unrelated differences. Native acceptance and restart persistence remain pending until recorded. North/west car-cube checks follow furnishing acceptance; simultaneous multiuser acceptance remains deferred by user.

Independent review: /root/terrain_review found no blockers and independently passed the three new regression tests. Full suite and diff check pass. Native acceptance remains pending.
