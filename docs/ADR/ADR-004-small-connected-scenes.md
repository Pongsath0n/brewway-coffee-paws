# ADR-004: Small connected scenes instead of open world

## Context

The game world consists of 7 locations (Cafe Interior, Cafe Exterior, Cafe Backyard, Small Park, Local Market, Riverside, Stray Alley). An open world would require streaming, complex collision, large memory usage, and significantly more art and optimization work. The cozy genre benefits from intimate, focused spaces.

## Decision

Use **small connected scenes** that load separately with explicit transition points. No seamless open world. Each scene is self-contained with defined spawn points, transition points, and interaction points.

## Alternatives

- **Seamless open world:** More immersive but technically complex, requires streaming, high memory usage, more art assets, harder to debug.
- **Single large scene:** Simple but poor performance, hard to maintain, limits world size.
- **Grid-based world map:** Adds overworld abstraction that doesn't fit the cozy cafe genre.

## Consequences

- **Positive:** Fast load times, low memory per scene, easy to debug, clear boundaries, focused art scope, simple save system (just store current scene + spawn point).
- **Negative:** Transitions break immersion slightly. World feels segmented. No continuous exploration.
- **Mitigation:** Transition points are placed at natural boundaries (doors, paths). Brief fade transitions can smooth the experience. Each scene is designed to feel complete on its own.

## Status

Accepted — 2025-07-11
