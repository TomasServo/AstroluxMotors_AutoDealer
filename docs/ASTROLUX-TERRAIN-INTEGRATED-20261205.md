# Astrolux placement with reviewed clearing — 2026-12-05

Owner: Codex /root. Independent review: /root/terrain_review.
User authority: use main, leave dev retired, preserve world/player data/newer fixes, Workshop untouched. User requested removal of grass and protruding objects during placement. Existing November governance freeze was lifted by the user; no merge or publication is performed here.

The single Manage Astrolux Tower entry starts a footprint inspection. Clear & Place Tower confirms the exact reviewed empty ground objects, removes them with all existing protection checks, then invokes the existing journaled construction flow. Native Grass objects require isGrassLike(); this does not allow arbitrary named special objects. Floors remain; containers, fluid containers, configured objects, dropped items, occupants, vehicles, existing/held towers and upper structures remain protected.

Floor assets and furnishings are prepared before clearing. Clearing revalidates exact identities, positions, sprite names, indices, authorization, range and expiry. Tokens are consumed once. Construction rechecks its site; a failure is retained as a hold. Clearing is permanent, and construction failure does not automatically restore cleared vegetation; the confirmation states this.

Native inspection prior to this correction: unified manager opened; person/vehicle blockers prevented clearing; original coordinate 13576,3077 inspected without the previous Kahlua next error. Native grass was incorrectly treated as special; the correction addresses that. Font-scaled panels and multiline object descriptions address observed clipping.

Full source suite passed, including integrated placement preflight/failure/replay and large-font layout cases. Native acceptance of this final correction remains pending. No terrain has been removed by the acceptance test yet. Simultaneous second-player acceptance remains deferred because only one client is available.
