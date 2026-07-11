# ADR-003: Data-driven content architecture

## Context

Game content (breeds, tiers, traits, abilities, quests, events, weather, seasons, locations, menu items) must be extensible without code changes. Content authors should be able to add new entries by creating JSON files. The architecture must support validation, tooling, and future content expansion.

## Decision

Use a **data-driven architecture** where all content is defined as JSON files in `data/` subdirectories. The DataManager autoload loads, parses, and caches content at boot. Each content type has a typed Resource class with `from_dict()`/`to_dict()` methods.

JSON is the source of truth. Resources are runtime representations. No content is embedded in gameplay scenes.

## Alternatives

- **Godot Resources (.tres files):** Editor-integrated but harder to validate externally, harder to diff in version control, less portable.
- **CSV/Spreadsheet:** Simpler for non-programmers but lacks nested structures and type safety.
- **Embedded in scenes:** Fastest to prototype but creates maintenance nightmare and prevents reuse.
- **Hybrid JSON + .tres:** Two sources of truth creates conflicts. Documented boundary is complex.

## Consequences

- **Positive:** Content is portable, diffable, validatable, and editable by non-programmers. Tools (validator, simulator) can operate on JSON directly. No Godot editor required for content editing.
- **Negative:** No editor integration for content authoring. Content authors must understand JSON schema. Slightly more boilerplate (from_dict/to_dict methods).
- **Mitigation:** Data schema is documented. Validator catches errors early. Future tooling could generate a Godot editor plugin for content editing.

## Status

Accepted — 2025-07-11
