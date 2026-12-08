# Changelog

## 0.3.1 — 2026-12-08

- Fixed UI text overflow in the research list: shortened the `NutrientResynthesis` label to «Ресинтез поживи» and the mod research label to «Багатоповерховість».
- Fixed English text in research-complete letters: added explicit `descriptionDiscovered` translations for all Core and mod research projects.
- Fixed English race names in generated meat labels: added explicit Ukrainian labels and descriptions for human/animal meat and corpses (`MeatDefs.xml`).
- Fixed English labels on generated blueprint and frame defs: added explicit Ukrainian labels and frame descriptions for every Core and mod buildable (`GeneratedBuildables.xml`).
- `tools/build-translation-source.ps1` now emits `descriptionDiscovered` keys automatically; the translation validator checks the new generated-def files.

## 0.3.0 — 2026-12-07

- Added **true multi-storey stairs** (`LN_Stairs`). Each storey is a separate map, not a fake floor or terrain overlay. The feature is experimental; keep backups of important saves.
- Added up/down commands that move every free colonist within 8 cells of the stairs.
- A new storey is created from the current map: terrain, roofs, walls and doors are kept; furniture, items, plants and pawns stay below.
- Storeys are saved to `Saves\LN_Floors\<chain>\f<level>.rim` with a `meta.txt` journal and survive save/load and game restarts. A normal save made on an upper storey remembers its chain and level, so loading it restores the correct storey context.
- Added the **Multi-storey construction** research and Ukrainian/English names, descriptions and command strings.
- Added the compiled `Assemblies/LatteNightStarter.dll` and `tools/build.ps1`.
- Added stairs, command icons and an updated `About/Preview.png`.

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
