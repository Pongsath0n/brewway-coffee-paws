# ADR-005: Event-driven cross-system communication

## Context

The game has multiple independent systems (time, weather, quests, events, economy, animals, cafe). Direct references between systems create circular dependencies, tight coupling, and make testing difficult. A mechanism for loose coupling is needed.

## Decision

Use an **EventBus** autoload as the primary mechanism for cross-system communication. Systems emit and listen to signals on the EventBus rather than holding direct references to each other.

Signal naming convention: `<domain>_<action>` (e.g., `data_loaded`, `save_completed`, `scene_changed`).

## Alternatives

- **Direct references:** Simple but creates circular dependencies and tight coupling.
- **Observer pattern per system:** Each system defines its own signals, but other systems must still reference the emitter directly.
- **Message queue / command bus:** More decoupled but over-engineered for a cozy game. Adds latency and complexity.
- **Godot groups:** Loose but untyped, hard to trace, no compile-time safety.

## Consequences

- **Positive:** Systems are decoupled, testable in isolation, and can be added/removed without modifying other systems. Signal connections are explicit and traceable. GDScript signals provide type hints.
- **Negative:** Indirection makes it harder to trace which system responds to a signal. Potential for signal spaghetti if not disciplined. No compile-time guarantee that a signal is handled.
- **Mitigation:** All signals are declared in one place (EventBus.gd). Signal naming convention is enforced. AppLogger logs signal emissions in debug builds. Systems document which signals they emit and consume.

## Status

Accepted — 2025-07-11
