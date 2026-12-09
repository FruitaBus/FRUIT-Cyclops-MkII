# Third-party attribution and distribution notes

- Zero-K contributors: stock Cyclops definition, script, mesh, textures, wreck, sound and effects. The runtime imports these from the installed dependency; it does not bundle stock model or texture binaries. [Upstream GPL v2 license](https://github.com/ZeroK-RTS/Zero-K/blob/master/LICENSE).
- Upstream paths: `units/tankheavyassault.lua`, `scripts/tankheavyassault.lua`, `Objects3d/corgol_512.s3o`, `unittextures/corgol1_512.dds`, `unittextures/corgol2_512.dds`.
- Recoil contributors: native unit script scaling and collision APIs. [Target release](https://github.com/beyond-all-reason/RecoilEngine/tree/2026.07.04).
- F.R.U.I.T. Redoubt v0.3.12: command icon and cannon effect reference. The included icon is inherited from the prior Redoubt package; confirm its original asset provenance and redistribution terms before public release. GPL-2.0 for mod code does not assert ownership or license of third-party artwork.
- Optional graphite generator verifies upstream model and texture Git blob hashes and does not bundle these binaries. Generated derivative art is excluded from the repository and release. Verify its asset-specific license before sharing it.

The public release should remain experimental. Full live validation is outstanding; do not represent it as a fully tested stable release.
