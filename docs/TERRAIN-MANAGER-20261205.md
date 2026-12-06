# Astrolux terrain manager and personal map marker

User authority: December 5, 2026, this task requested a terrain manager for tower placement and selected “Vegetation plus reviewed empty objects.” The user additionally requested a map marker using the Astrolux Motors Neon Sign. Main is the authorized installation/test target; dev remains retired and Workshop untouched. The November governance freeze is historical and superseded by the dated global development authorization and these specific requests.

Owner: current `/root`; independent non-author reviewer: `/root/terrain_review`.
Integrated base: ef87d5b2d91047546342283147f2f97360c80a1a. Existing car-cube controls and newer fixes are retained.

## Terrain manager

TSB Admin → Astrolux Tower → Astrolux Terrain Manager.

Select a 13 × 13 site. The highlighted one-tile border is included, matching the builder's actual 15 × 15 clearance scan through level 4. Inspection lists coordinates, native sprite names, eligibility and protected blockers. Ground is retained. Clearing is separate from placement and requires a fresh explicit confirmation; there is no automatic undo.

Only ground-level plain native objects and trees without containers, fluid containers, ownership/configuration data or multi-tile sprite grids qualify. All containers remain protected even when empty. Dropped items, occupants, bodies, vehicles, buildings/upper structures, unloaded ground, existing towers and held placement reservations block clearing. Unknown/special objects are not removed. This is site preparation, not terrain elevation editing or building demolition.

The server validates administrator access, living player, ground level, distance, finite integer coordinates, site contents and exact object identities, sprites and indices. Tokens expire after one minute and are actor-bound and single-use. Site changes require another review. Exact-object removal disables native multi-tile expansion. Audit records include coordinates, sprites, actor, count and partial-failure status; native failures stop and report the actual removed count.

## Map marker

Mark Astrolux Tower on My Map (coordinates) is available for nearby ready towers in the tower submenu. It opens the player's native map and adds the existing 64 × 64 `Item_TSBAstroluxMotorsSign.png` artwork at the tower center. Normal map annotations retain it. Repeated actions reuse the same icon/location; other towers remain separate. It does not publish a server-wide marker or reveal terrain.

## Validation and installation status

The existing full regression suite plus two new terrain/map suites passed. Additional targeted terrain tests passed after review fixes for fluid containers and journal-only placement reservations. Cases include empty-container protection, contents appearing after review, changed identities/indices/sprites, expiry, cross-actor replay, missing ground, occupants, nearby vehicles, privileges and partial native failure accounting. Marker tests cover exact artwork registration, center coordinates, duplicate/reload behavior and unavailable maps.

Source validation is not native acceptance. Installation and game checks are pending a closed-client maintenance window. Preserve world/player data and checkpoint main before installing the six runtime files listed in `TERRAIN-MANAGER-HASHES-20261205.json`. The earlier seven-file car-cube installation is already on main, but its native tests remain pending placement of a suitable tower. Simultaneous second-client testing is unavailable.
