# ADR-007: No runtime Generative AI in V1

## Context

Generative AI (LLMs, image generation) could theoretically enhance game content dynamically. However, it requires network access, API keys, runtime costs, unpredictable output quality, privacy concerns, and introduces a hard dependency on external services. This conflicts with the offline-first V1 requirement.

## Decision

**No runtime generative AI** in V1. All content is pre-authored and data-driven. No LLMs, no runtime image generation, no AI-driven dialogue or procedural content generation at runtime.

## Alternatives

- **Runtime LLM for dialogue:** Dynamic conversations but requires network, API costs, unpredictable quality, latency, privacy issues.
- **Runtime image generation for animals:** Infinite visual variety but requires network, API costs, inconsistent art style, latency.
- **Pre-trained local model:** No network needed but large download, high system requirements, unpredictable output, maintenance burden.

## Consequences

- **Positive:** Fully offline, no API costs, no privacy concerns, consistent quality, no latency, no external dependencies, simpler architecture.
- **Negative:** Content is limited to what is pre-authored. No dynamic dialogue. Visual variety is bounded by pre-made assets.
- **Mitigation:** Data-driven architecture allows substantial content expansion without code changes. Visual variants, personalities, traits, and abilities create combinatorial variety. Future phases could explore AI-assisted content authoring (offline, pre-generation) if desired.

## Status

Accepted — 2025-07-11
