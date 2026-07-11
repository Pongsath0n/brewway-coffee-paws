# Changelog

All notable changes to Brewway: Coffee & Paws are documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

### Added — Phase 0 Pre-production Foundation

- Godot 4.x project configuration with autoload service registration
- Core architecture: EventBus, Logger, deterministic RNG utility
- DataManager for JSON-based data-driven content loading
- SaveManager with versioned atomic save/load proof of concept
- GameManager with debug build flag and game state foundation
- SceneManager for explicit small connected scene transitions
- Data resource classes for all content types (breeds, tiers, personalities, traits, abilities, menu items, quests, events, weather, seasons, locations)
- Validated sample data contracts demonstrating all schemas
- Data Validator tool detecting duplicate IDs, missing references, invalid enums, negative weights, incompatible traits, invalid scene paths, circular quest dependencies, and malformed effect definitions
- Spawn Simulator tool with deterministic seeded simulation and distribution reporting
- Boot Scene, Main Menu placeholder, and Prototype Gameplay Scene
- Player movement (4-directional), interaction, and scene transition prototypes
- Test scaffolding for data validation, tier weighted roll, deterministic spawn seed, quest prerequisites, event cooldown, save serialization/deserialization, and save version rejection
- Architecture Decision Records ADR-001 through ADR-007
- Documentation: GDD, Technical Architecture, Data Schema, Art Direction, Content Guide, QA Plan, Phase 0 Report
