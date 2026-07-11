# ADR-002: Offline-first V1

## Context

The game must be accessible, reliable, and not dependent on external services. The target audience is cozy game players who may have intermittent internet access. Backend infrastructure adds operational cost, maintenance burden, and failure modes.

## Decision

V1 is **offline-first**. The game requires no backend, database server, cloud account, API, or runtime generative AI. All game state is stored locally.

## Alternatives

- **Cloud save sync:** Adds dependency on cloud infrastructure, requires authentication, introduces privacy concerns.
- **Online backend for content:** Enables live updates but adds operational complexity and a failure mode when servers are down.
- **Hybrid (offline with optional online):** More complex architecture, two code paths to maintain.

## Consequences

- **Positive:** No server costs, no downtime, no privacy concerns, works anywhere, simpler architecture, easier testing.
- **Negative:** No cross-device save sync, no live content updates, no online features.
- **Mitigation:** Save format is JSON-based and portable. Cloud save could be added post-V1 if demand exists. Content updates can be delivered via game patches.

## Status

Accepted — 2025-07-11
