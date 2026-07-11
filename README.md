# Brewway: Coffee & Paws

A cozy pixel art cafe simulation with animal discovery, relationship building, and light story-driven management.

Built with **Godot 4.x** for **Windows PC** (V1). Offline-first — no backend, no cloud, no runtime AI.

## Project Status

**Phase 0: Pre-production and Architecture Foundation** — Complete.

This phase establishes the technical foundation, data contracts, save system, test scaffolding, and documentation. No gameplay features are fully implemented.

## Quick Start

### Requirements

- Godot 4.3 or later (download from [godotengine.org](https://godotengine.org))

### Running the Game

1. Open Godot
2. Import the project by selecting the `project.godot` file
3. Press F5 (or click the Play button) to run

### Running Tests

```bash
godot --headless --script res://tests/TestRunner.gd
```

### Running the Data Validator

```bash
godot --headless --script res://tools/data_validator/run_validator.gd
```

### Running the Spawn Simulator

```bash
godot --headless --script res://tools/spawn_simulator/run_simulator.gd -- --location cafe_interior --seed 12345 --count 10000
```

## Project Structure

```
brewway-coffee-paws/
├── project.godot          # Godot project configuration
├── README.md              # This file
├── CHANGELOG.md           # Version history
├── LICENSE                # MIT License
├── docs/                  # Design and technical documentation
│   ├── GDD.md             # Game Design Document
│   ├── TECHNICAL_ARCHITECTURE.md
│   ├── DATA_SCHEMA.md     # Content data schemas
│   ├── ART_DIRECTION.md   # Visual style guide
│   ├── CONTENT_GUIDE.md   # Content creation guide
│   ├── QA_PLAN.md         # Testing strategy
│   ├── PHASE_0_REPORT.md  # Phase 0 completion report
│   └── ADR/               # Architecture Decision Records
├── assets/                # Game art, audio, effects
├── data/                  # JSON content definitions
├── scenes/                # Godot scene files
├── scripts/               # GDScript source code
│   ├── autoload/          # Singleton services
│   ├── core/              # Core types and constants
│   ├── components/        # Reusable gameplay components
│   ├── systems/           # Gameplay systems
│   ├── entities/          # Game entities
│   ├── resources/         # Data resource classes
│   ├── ui/                # UI scripts
│   └── utilities/         # Utility classes
├── tests/                 # Automated tests
├── tools/                 # Development tools
└── build/                 # Build output (gitignored)
```

## Key Documentation

- [Game Design Document](docs/GDD.md)
- [Technical Architecture](docs/TECHNICAL_ARCHITECTURE.md)
- [Data Schema](docs/DATA_SCHEMA.md)
- [Phase 0 Report](docs/PHASE_0_REPORT.md)

## License

MIT License — see [LICENSE](LICENSE).
