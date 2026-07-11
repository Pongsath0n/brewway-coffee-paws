# ADR-001: Use Godot 4

## Context

Brewway: Coffee & Paws is a 2D pixel art game targeting Windows PC as the primary platform. The engine choice affects tooling, rendering, scripting language, asset pipeline, and long-term maintainability.

## Decision

Use **Godot 4.x** (targeting 4.3+) as the game engine.

## Alternatives

- **Unity:** Larger ecosystem, but heavier, C# focus, runtime fees concerns, less native 2D workflow.
- **GameMaker Studio:** Excellent for 2D, but proprietary, export fees, less flexible architecture.
- **Phaser (web):** Good for web demos, but lacks desktop packaging and native performance.
- **Custom engine:** Maximum control, but disproportionate effort for a small team.

## Consequences

- **Positive:** Native 2D workflow, GDScript is accessible and fast to iterate, free and open-source, no runtime fees, strong community, built-in scene system, excellent for pixel art with GL Compatibility renderer.
- **Negative:** Smaller ecosystem than Unity, fewer third-party integrations, GDScript is Godot-specific.
- **Neutral:** Godot 4 is relatively new; some 4.x versions have breaking changes between minor versions. We target 4.3+ for stability.

## Status

Accepted — 2025-07-11
