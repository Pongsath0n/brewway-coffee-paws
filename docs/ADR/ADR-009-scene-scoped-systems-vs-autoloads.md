# ADR-009: Scene-Scoped Systems vs Autoload Services

## Context

Phase 1 introduces multiple gameplay systems. The team must decide which systems become global autoloads and which remain scene-scoped components.

Making every system global leads to bloat, hidden state, and tight coupling. Making every system scene-scoped leads to state loss on scene transitions.

## Decision

A system becomes an Autoload **only when it owns authoritative state or behavior that must survive scene changes.**

### Autoloads (Phase 1)

| Service | Reason |
|---------|--------|
| TimeManager | Owns current_day and current_time_phase — must survive scene transitions |
| QuestManager | Owns quest progress and completion — must survive scene transitions |

### Scene-Scoped Systems (Phase 1)

| System | Reason |
|--------|--------|
| ShopController | Shop status is tied to CafeInterior scene. Session-only runtime state. |
| CustomerSpawner | Customers exist only in CafeInterior. Session-only. |
| OrderManager | Orders are session-only, tied to CafeInterior. |
| CoffeeStation | Preparation state is session-only, tied to CafeInterior. |
| DeliveryCounter | Delivery state is session-only, tied to CafeInterior. |
| PetSpawner | Pet encounters exist only in CafeExterior. Session-only. |
| PetEncounterController | Encounter state is session-only. Trust is persisted via events. |

### Rule

> If a system's state is needed after a scene transition, it must be an autoload.
> If a system's state is only relevant within a single scene, it must be scene-scoped.
> Persistent state from scene-scoped systems is saved through GameManager.current_save via EventBus signals.

## Consequences

- **Positive:** Minimal global state. Clear lifecycle. Easy to test scene-scoped systems in isolation.
- **Negative:** Scene-scoped systems cannot be accessed from other scenes. Cross-scene communication requires autoloads or events.
- **Mitigation:** Use EventBus for cross-scene notifications. Use autoloads for cross-scene state.

## Status

Accepted — 2025-07-11
