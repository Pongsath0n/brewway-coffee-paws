# ADR-006: JSON-compatible versioned save format

## Context

Save data must be persistent, human-readable for debugging, forward-compatible with migration support, and not dependent on Godot-specific binary formats that may break between engine versions. The save system must protect against corruption and preserve backup data.

## Decision

Use a **JSON-compatible versioned save format**. Each save file is a JSON document with `save_version` and `game_version` fields. The SaveManager uses an atomic write strategy (temp → validate → backup → replace). A documented migration interface exists for future version upgrades.

Only serializable domain state is stored — never Node references or runtime memory addresses. Unknown fields in loaded saves are preserved, not silently discarded.

## Alternatives

- **Godot binary save (ResourceSaver):** Compact but opaque, not human-readable, fragile across engine versions, hard to migrate.
- **SQLite:** Powerful but over-engineered for a single-player cozy game. Adds binary dependency.
- **Custom binary format:** Compact but not human-readable, harder to debug and migrate.
- **XML:** Verbose, more complex parsing, no advantage over JSON for this use case.

## Consequences

- **Positive:** Human-readable saves for debugging, easy migration path (JSON manipulation), no engine-version fragility, portable across platforms, atomic writes protect against corruption.
- **Negative:** Larger file size than binary, JSON serialization has slight performance overhead (negligible for save data volume), no built-in schema validation in JSON itself.
- **Mitigation:** SaveData.validate() checks constraints after deserialization. Validator tool catches data issues. Backup files preserve last known good state.

## Status

Accepted — 2025-07-11
