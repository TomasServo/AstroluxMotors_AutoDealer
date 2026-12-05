# Astrolux Motors Auto Dealer

**1.0 for Project Zomboid Build 42.** Multiplayer remains experimental. See [1.0 validation and package compatibility](docs/RELEASE-1.0.txt).

[Download 1.0](https://github.com/TomasServo/AstroluxMotors_AutoDealer/releases/tag/v1.0.0) · [Install the Challenge or saved world](docs/wiki/Install-the-Demo.md) · [Project wiki](https://github.com/TomasServo/AstroluxMotors_AutoDealer/wiki)

A furnished glass showroom with vehicle sales, trade-ins, configurable pricing and delivery areas, automatic entrances, sales kiosks, mannequin controls and personal audio settings.

## Package compatibility

Workshop uses the original public 0.9 tile IDs. TSB servers using the existing remapped dev package must use the separately named **TSB integration** archive. These packages are not interchangeable in an existing save. The public package conflicts with current TSB_Environment registrations; no automatic migration is provided.

## Install

With the game closed, install the release's `mods/PZ_TSB_AstroluxStructure` folder into your game profile's `mods` directory. For the Challenge and bundled world, also install and enable `PZ_TSB_AstroluxTestMap`, displayed as **Astrolux Test Lot (Single Player Preview)**. Avoid duplicate local and Workshop installations.

Choose **Challenges -> Astrolux Motors Auto Dealer** for a fresh showroom. To import the supplied world, follow the [exact save-folder instructions](docs/wiki/Install-the-Demo.md); the save ZIP alone does not install its required mods. Resume through **Load** after quitting normally.

The matching saved world is [Astrolux Motors Auto Dealer.zip](https://github.com/TomasServo/AstroluxMotors_AutoDealer/raw/refs/tags/v0.9-beta/bundled-saves/Astrolux%20Motors%20Auto%20Dealer.zip). The Challenge and bundled world are retained historical 0.9 artifacts; they have not been revalidated for 1.0. No debug mode or manual tower paste is needed for the Challenge.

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
