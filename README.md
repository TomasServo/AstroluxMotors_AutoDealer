# Astrolux Motors Auto Dealer

**Vehicle compatibility update 0.6.8-compat for Build 42.23.0 and later.** Multiplayer remains experimental.

This branch tracks [Workshop item 3830365909](https://steamcommunity.com/sharedfiles/filedetails/?id=3830365909) as downloaded on 24 December 2026. The mod version follows the installed 0.6.6-test-price line. The separate historical 1.0 release branch uses different assets.

The dealer recognizes loaded vehicles and offers 818 optional KI5 accessory combinations across 73 vehicle and trailer scripts when their providers are installed. The original Hilux adapter remains in place. No vehicles are bundled. Enable eligible models in the owner settings. Review newly discovered accessories and configure their prices before enabling them. Ambiguous item and model combinations need a provider adapter.

A furnished glass showroom with vehicle sales, trade-ins, configurable pricing and delivery areas, automatic entrances, sales kiosks, mannequin controls and personal audio settings.

## Package compatibility

This branch and the verified Workshop download use GroundPillar 8010, DiagonalPillar 8011 and OctagonFloor 8012. Keep your existing tile registrations. Do not switch a save using 7994, 7995 and 7996 to this build. Back up saves before updating. The historical 1.0 packaging script and release notes apply only to the separate release branch.

## Install

Install only the `mods/PZ_TSB_AstroluxStructure` folder for this version. Avoid duplicate local and Workshop installations. The older demo, TestMap and bundled 0.9 world are historical artifacts with different registrations. Do not use them with this build.

## Historical 0.9 changes and validation

Diagonal glass movement and corner-cabinet collision are corrected for single-player. Both couches and the tables retain native interaction and draw order. The green lamp is removed. Personal Showroom Music defaults to 25%; existing personal choices and administrator levels are preserved.

Fresh placement, all four corners and entrances, furniture access, both couches, cabinet storage and save/reload passed. Thirty regression suites and five targeted suites passed; 282 runtime Lua files parse. See [release notes](docs/RELEASE-0.9-BETA.txt).

## Known beta limitations

- Faint pavement shading remains at diagonal corners; correction is deferred.
- Native furniture visibility fading remains.
- Multiplayer is experimental. The new diagonal-glass and corner-cabinet movement guards are single-player.
- Steam overlay integration remains deferred; the copy-link fallback remains available.

## Development and integration

The current development candidate adds independent per-tower **Add / Remove North-Facing Car Cubes** and **Add / Remove West-Facing Car Cubes** controls. Each direction controls its three existing decorative bays and saves through the server. See the [feature, validation and Astra integration notes](docs/REAR-CAR-CUBES-20261205.md). This candidate has passed offline regression checks and still requires native-game acceptance; it does not change the published 0.9 Beta release.

Run `npm install`, then `npm test`, or set `TSB_LUA_CLI` to an existing Fengari CLI. Runtime bytes are preserved by `.gitattributes`. The hash manifest is in `docs/RUNTIME-SHA256.json`.

Banking is optional; cash works independently. See the main mod's `README-ADMIN-BANKING.txt` for supported integration details. This release does not claim migration of orders or balances from retired dealership implementations.

## Permissions

Copyright 2026 TomasServo. See [LICENSE](LICENSE). Third-party audio is used with permission as confirmed by the project owner. Project Zomboid and third-party assets remain the property of their respective owners.
