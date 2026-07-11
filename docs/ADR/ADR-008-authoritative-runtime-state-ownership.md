# ADR-008: Authoritative Runtime State Ownership

## Context

Phase 0 established a single `SaveData` object held by `GameManager.current_save` as the persistent state container. Phase 1 introduces multiple gameplay systems (TimeManager, QuestManager, ShopController, OrderManager, PetEncounterController) that need to read and mutate state.

Without clear ownership rules, state duplication and race conditions can occur. For example, both a hypothetical EconomyManager and GameManager could track money, leading to divergence.

## Decision

Establish a single-writer principle for each state field:

1. **Each state field has exactly one authoritative owner.**
2. **Other systems may read but not write directly.**
3. **Systems that need to change state they don't own emit an EventBus signal.** The authoritative owner listens and mutates.
4. **A system may mutate its own state directly.**
5. **GameManager.current_save remains the single persistent state container.** Autoloads (TimeManager, QuestManager) own their state logically but persist it through GameManager.current_save.

### Ownership Assignments

| State | Authoritative Owner |
|-------|-------------------|
| current_day, current_time_phase | TimeManager (autoload) |
| money, cafe_reputation | GameManager.current_save |
| shop_status | ShopController (scene-scoped), snapshot to SaveData |
| active_orders | OrderManager (scene-scoped, session-only) |
| quest_progress, completed_quest_ids | QuestManager (autoload) |
| pet trust, discovered_pet_ids | GameManager.current_save (via events) |

## Consequences

- **Positive:** No state duplication. Clear mutation path. Testable state transitions.
- **Negative:** Indirection through EventBus for cross-system state changes.
- **Mitigation:** Direct calls for owned state. Events only for cross-system communication.

## Status

Accepted — 2025-07-11
