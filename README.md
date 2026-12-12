> **Development has moved.** This repository is retained for historical reference only. All future F.R.U.I.T. Industries mod development and downloads are hosted in [ZeroK-MacOS — Advanced Tanks](https://github.com/FruitaBus/ZeroK-MacOS/tree/main/Mods/Advanced-Tanks). [Download the consolidated v0.4.2 release](https://github.com/FruitaBus/ZeroK-MacOS/releases/tag/advanced-tanks-v0.4.2), targeting Zero-K v1.14.12.5. Older releases here may require obsolete dependencies. Do not install standalone packages alongside the consolidated mod.

# F.R.U.I.T. Cyclops Mk II

**F.R.U.I.T. Industries - Advanced Armor Plated Cyclops**

An unofficial experimental unit mod for Zero-K, developed by F.R.U.I.T. Industries. A reinforced Cyclops built for frontline assaults, with a cannon-only Overdrive and a vulnerable rear armor arc. The stock Cyclops is not replaced. This project is separate from the [Zero-K macOS port](https://github.com/FruitaBus/ZeroK-MacOS) and Redoubt.

## Current experimental build: v0.1.1

| Stat | Mk II |
| --- | ---: |
| Metal | 3,300 |
| Health | 16,500 |
| Speed | 46 |
| Engine turn rate | 380 |
| Main cannon damage | 1,000.1 |
| Reload | 3.5 s |
| Range | 450 |
| Overdrive | 4 stock cannon shells, 90 s cooldown |
| Rear armor | +25% ground-attacker damage within rear 90-degree arc |
| Chassis | 112% runtime body scale, additional turret/sleeve scale |

Overdrive uses **Alt+B**; select a target. STOP cancels without refunding the cooldown. The stock slowing beam is removed in v0.1.1. The rear modifier excludes air attackers, EMP and pure slow; it uses attacker position at damage time, not impact vector.

## Install

Download the standalone SDZ from [Releases](https://github.com/FruitaBus/FRUIT-Cyclops-MkII/releases) once published. Do not install the source ZIP. Remove earlier Mk II SDZs from the active games directory. Copy the SDZ into your Zero-K games directory (`~/Library/Application Support/Zero-K/games/` on macOS, or your existing Zero-K data `games` folder on Windows). Select **F.R.U.I.T. Cyclops Mk II Experimental 0.1.1** in the technical mod list in skirmish. Requires **Zero-K v1.14.10.3**. Native scaling targets Recoil 2026.07.04; older engines without `Scale` use the stock visual size.

Offline sandbox commands:

```text
/cheat
/give tankheavyassault
/give fruit_cyclops_mkii
```

## Build and test from source

Python 3 (standard library only) and Lua/texlua are required. From repository root:

```sh
python3 tools/build.py
texlua tests/test_mock.lua mod
```

On Windows, use `py -3 tools/build.py` instead. `lua tests/test_mock.lua mod` is also supported by the mock harness. The builder writes a reproducible SDZ, source ZIP and checksum files into `dist/`. Rebuilt archive bytes may differ from the historical distributed archive (ZIP metadata); runtime contents are identical. The GitHub Actions workflow runs syntax, mock and archive checks on pushes and pull requests. No live engine testing is performed by CI.

### Optional local graphite variant

Not included as a prebuilt public asset. The builder fetches and hash-checks the original upstream mesh and texture and modifies them locally. See [asset notes](docs/THIRD_PARTY.md). After building:

```sh
python3 tools/build_graphite_model.py --source dist/fruit_cyclops_mkii_v011.sdz --output dist/fruit_cyclops_mkii_v011_graphite.sdz
```

Use one variant only. No new armor plate polygons have been added, and the pathing footprint remains TANK4. The optional variant has not been tested with real donor binaries or in-game in the build environment.

## Repository layout

- `mod/` — exact runtime source and command icon
- `tests/` — Lua mock validation
- `tools/` — SDZ packager and optional local model builder
- `docs/` — installation, playtest, validation and third-party notes
- `.github/workflows/` — CI configuration

See [changelog](CHANGELOG.md), [playtest checklist](docs/PLAYTEST.md), and [validation report](docs/VALIDATION.txt). Experimental status: v0.1.0 was playtested by the developer; v0.1.1 passed static/mock checks, but full live regression and cross-platform validation remain unrecorded here.

## License and attribution

Mod code: GPL-2.0-only (see [LICENSE](LICENSE)). Based on [Zero-K](https://github.com/ZeroK-RTS/Zero-K) and [Recoil](https://github.com/beyond-all-reason/RecoilEngine). This is an unofficial add-on, not endorsed by their developers. Upstream assets retain their own licenses; see [third-party notes](docs/THIRD_PARTY.md).
