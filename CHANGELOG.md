# Changelog

## 0.2.1 — 2026-12-04

- Fixed the Royal bed and Blasting charge failing to load with `Failed to find inheritance parent named LN_BuildingBase`.
- Alpha 4 resolves `Name`/`ParentName` only within a single XML file, so the ported examples now use a file-local base def (`LN_ExampleBuildingBase`).
- `tools/validate-mod.ps1` now rejects `ParentName` references that point to a different XML file.

## 0.2.0 — 2026-12-04

- Added a full Ukrainian localization (`Languages/uk-UA`): interface, Core defs, and this mod's content.
- Added the **Royal bed** building, ported from the vanilla RoyalBed example (`LN_RoyalBed`).
- Added the **Blasting charge** building and the **Blasting charges** research, ported from the vanilla BlastingCharges example (`LN_BlastingCharge`, `LN_BlastingCharges`).
- Added a translation glossary and validation/extraction tooling under `tools/`.
- Updated `About/Preview.png` for the Ukrainian edition.

## 0.1.0 — 2026-12-02

- Initial foundation for RimWorld Alpha 4 (0.4.460).
- Added the **Studio banner** decorative building.
- Added the **Studio craftsmanship** research project.
- Added placeholder textures and an `About/Preview.png`.
- Added en-US language injection.
- Added packaging and local install scripts.
