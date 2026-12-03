# Governance task record

Task: GOV-20261101-AstroluxMotors_AutoDealer
State: Review preparation; project implementation is Frozen.
Owner: Codex coordinator, chat 01a19951-1d96-75b3-a749-a1d8561d4b61.
Independent review: Pending. The first separate reviewer could not run because of a usage limit. No independent approval is claimed; this remains a merge blocker.
Human authorization: Exact approval recorded in FREEZE.json.
Branch: codex/governance-freeze-20261101
Base commit: 81ecc7b74cb7e4dfcbd12b15e28936e8b51f6fe1
Head: Use the governance PR's current full head SHA; this document must not claim an older review applies to a new head.

## Scope and acceptance
Governance documents, freeze inventory, reconciled state, shared AGENTS/always-on Cursor pointers, PR holds, and review only. No source, workflow, dependency, runtime, save, or deployment edits. Acceptance requires exact file-list/diff verification, preserved main/implementation refs, independent review, and an explicit report of enforcement and external-session acknowledgment gaps. Merge requires separate approval.

## Dependencies and blockers
Read STATE.md before assigning implementation. Existing open PRs are held. Private-repository ruleset availability and external Cursor acknowledgments remain unresolved; do not claim a global technical lock. Shared PZ worlds and broadcast mounts remain untouched.

## Next permitted action
Review this governance PR and report its exact head, findings, checks, and limitations. Do not implement project work, merge this PR, deploy, or automatically resume after review.

## New task / handoff template
- Task ID and project:
- Objective, allowed paths, exclusions, acceptance criteria:
- Owner session and independent reviewer session:
- Repository, verified non-OneDrive checkout, branch, base SHA, head SHA:
- Human approval reference, permitted action, expiry/stopping condition:
- Dependencies and reserved shared resources:
- State and timestamp:
- Completed work and evidence (observed / verified / reported / inferred):
- Dirty files and local-only commits to preserve:
- Blockers, deferred tests, unresolved review findings:
- Next permitted action and approval needed:

States: Proposed, Approved, In Progress, Review, Blocked, Frozen, Accepted, Merged, Deployed, Superseded. Report at start, material blocker, handoff, and completion. Planning-PR state and implementation state are separate.


## AutoVendor 1.0 — 2026-12-02

Owner: Codex /root. Independent reviewer: /root/individual_menu_review.
Branch: release/autovendor-1.0; base db9001f.
Verified local checkout: C:/Users/heroe/Documents/Codex/Projects/Astrolux-AutoVendor-1.0-20261202.
Authority: user Nov 2 lifted the blanket development freeze; current user explicitly requests AutoVendor 1.0 on GitHub and Workshop. Workshop authorization applies only to AutoVendor.
User subsequently directs removal of the duplicate Environment ceiling controller, retaining it in AutoVendor.
State: In Progress. Preserve public 0.9 runtime features; backport native Kahlua and admin-revocation fixes. Preserve published default prices (400/600/1000); installed dev prices differ and this release does not authorize a pricing redesign.
Publication gate: existing 0.9 tile IDs conflict with Environment, whereas existing dev saves use remapped IDs. No verified public-save migration exists yet. Do not tag/upload 1.0 or silently count this as passed.
Existing public Workshop item: 3830365909, Astrolux Motors Auto Dealer by TomasServo; observed 0.9 Beta.
Testing: use only the existing PZ_Dev_Vanilla server and matched client. Do not create test worlds. Multiuser testing remains deferred.

### Release resolution

Keep two explicit artifacts: public unchanged0.9 IDs, and existing TSB integration8010/8011/8012 IDs. Direct anonymous download of Workshop item3830365909 confirms both public registration lists and all18 tile-definition files are unchanged; see PUBLIC-TILE-UPGRADE-1.0.json. This resolves public sprite-ID upgrade safety without migration. It does not make the public artifact compatible with the current Environment registrations. The local TSB integration artifact stays outside Steam-managed directories. Never swap variants on existing saves. Packaging verifies only two mod.info files differ.

User additionally requests removal of TSB_SaveRecovery01. Dev package disabled and archived; client join exposed retained Base.LS_Microphone dictionary requirement. Existing Core static compatibility definitions prepared for coordinated installation, preserving dictionary IDs without restoring the recovery mod. Hue/BBS chat owns shared dev/client controls until its user-authorized test completes; AutoVendor native acceptance follows.
