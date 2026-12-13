# Gunpath roadmap

Where this module is heading. Nothing here is promised or dated; it is the plan of record.

## Why change the architecture

Today the generator is 38 roll tables in a locked compendium, driven by small macros. That has real costs:

- Compendium tables cannot track drawn results, so "no repeats" draws (e.g. attachments) can return duplicates.
- The RAW, normal and 207X variants duplicate several tables.
- Packs are LevelDB: every Foundry core or CPR schema change means stamping/rebuilding them, and file-ownership problems on hosted servers can hide them entirely.
- The macros are coupled to hard-coded compendium UUIDs.

The tables are not meant to be edited mid-game, so the main benefit of roll tables (GM-editable data) isn't being used.

## Direction: scripted generator (target: 2.0)

Replace roll tables with plain JavaScript and JSON data shipped in the module.

1. **Data**: one JSON file per generator table in `data/`, generated from `packs-src/gunpath-rolltables/` so no content is retyped. Variants (RAW / normal / Deluxe / 207X) become options on shared data instead of copies.
2. **Generator as a pure function**: `generate(options)` returns a structured weapon object (manufacturer, type, quality, name, attachments, drawbacks, price), with proper no-repeat sampling. Rendering is separate from generation.
3. **Renderers**: a chat card matching today's output, and (later) item creation.
4. **Entry points**: the existing macros shrink to one-liners calling the generator. The rolltables pack is removed.
5. Keep the Gunpath Items pack (upgrades) for now. It moves to in-world generation later.

## Feature ideas (after the rewrite)

- **Batch / themed generation**: "give me 15 assault rifles", or fix any field (type, manufacturer, quality) and randomize the rest.
- **Create real items**: build the generated gun as a CPR `weapon` item (and its attachments as `itemUpgrade` items) in the world, starting from the blank templates. Needs:
  - a per-weapon-type lookup for damage, ROF, magazine, ammo variety, hands and skill;
  - a mapping from each attachment to its upgrade item data (slots, modifiers).
  The mapping is the largest piece of work. In-world creation may also avoid the old bug where compendium weapons lose their installed upgrades when dropped onto an actor; this needs testing.
- **Price check**: add up the base price and attachment price effects, compare against the CPR cost tiers, and if the gun comes out cheaper than its power level warrants, suggest drawbacks (the current Deluxe macro rolls drawbacks blindly). The tier values should be checked against the rulebook before encoding.

## Suggested order

1. Ship the current fixes as 1.3.x (done: 1.3.0 port to v13, 1.3.1 macro fix).
2. Extract the tables to JSON and write `generate()` with the chat-card renderer. Reach feature parity with today's macros.
3. Batch/themed generation.
4. Weapon-type lookup and item creation.
5. Attachment-to-upgrade mapping, price check and drawback suggestions.
