# Car cube integration — 2026-12-05

Owner: this Codex chat. User explicitly authorized implementation, existing-dev installation and native testing from candidate 877dcae over db9001f. Production and Workshop excluded. Previous main reset/Utilities rollout remains pending and is not part of this installation.

Integrated on d564302, preserving source v4 deletion reconciliation, nearby-deletion menu grouping and native/admin release fixes. Retained the installed ReleaseClient initial three-second retry and acknowledged thirty-second site refresh; disconnect resets both. Independent review: individual_menu_review.

Deployment is a narrowly hashed overlay: the five feature files plus ReleaseDelete.lua (matching source v4 reconciliation) and DisplayLocks.lua (required by the retained setting dispatcher). Existing display-lock UI files remain unchanged; this task does not claim new multiplayer display-lock UI acceptance. No entire mod replacement, tile registration changes, fixtures, vehicles, pricing, or unrelated mods.

Source full suite: 33 suites passed. Installed-baseline overlay: cube client/server, admin grouping, throttle, visibility and menu tests passed. Retry regression retains source v4 and deployed timing. Tests use simulated native objects, not gameplay.

Native acceptance pending. Only one client is available, confirmed by user; simultaneous second-player synchronization cannot be verified in this session. Reconnect, restart persistence and available nonadmin checks remain planned. Do not claim screenshots or native behavior until observed.
