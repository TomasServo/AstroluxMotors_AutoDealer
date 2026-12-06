# Unified Astrolux manager

User requested all Astrolux actions in one action and supplied a native terrain failure screenshot. Main's traceback identified `eligible(TerrainManager.lua:11)`: the standard Lua `next` global is absent in the game's Kahlua environment. The ownership check now uses supported `pairs`; the terrain regression explicitly removes `next` to reproduce that native constraint.

The normal multiplayer world menu now exposes one `Manage Astrolux Tower...` entry. Its window contains Prepare & Place Tower, held-placement inspection, nearby/selected deletion, selected-tower north/west cube controls, and the neon personal-map marker. New placement starts with terrain inspection and proceeds to the existing reviewed placement action when clear. No automatic clearing or placement. Existing demo restrictions remain intact; the old action builder is retained internally for compatibility and isolated regression checks, not exposed as extra multiplayer entries.

Cube controls read authoritative snapshots, retain selected tower IDs across refreshes and recheck access. The server remains authoritative for all destructive and tower-setting operations. Tests cover the new panel callbacks, snapshot updates without premature local mutation, out-of-range/privilege loss and the site-preparation-first flow. Existing full suite and targeted updated tests passed. Native acceptance remains pending.

Owner: current /root. Independent review: /root/terrain_review. This is a four-runtime-file update on top of installed 5eed026. Main only, verified backup and matched client required. Dev remains retired, Workshop untouched. Preserve existing saves, player data, car-cube settings and unrelated fixes.
