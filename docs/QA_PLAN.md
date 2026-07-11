# QA Plan — Brewway: Coffee & Paws

## 1. Testing Strategy

### Layers

| Layer | Scope | Tool |
|-------|-------|------|
| Unit | Individual classes and functions | Custom GDScript test framework |
| Integration | Cross-system interactions (save/load, data validation) | Custom GDScript test framework |
| Gameplay | In-scene behavior (movement, interaction, transitions) | Manual + future automated |
| Data | Content file validation | Data Validator tool |
| Simulation | Spawn distribution analysis | Spawn Simulator tool |

### Test Framework

A lightweight custom test framework is used (`tests/TestBase.gd` and `tests/TestRunner.gd`). Tests are GDScript classes with methods prefixed by `test_`. The runner discovers and executes all test methods, tracking assertions and failures.

### Running Tests

```bash
godot --headless --script res://tests/TestRunner.gd
```

Exit code 0 = all passed, 1 = some failed.

### Running the Data Validator

```bash
godot --headless --script res://tools/data_validator/run_validator.gd
```

Exit code 0 = valid, 1 = invalid data found.

### Running the Spawn Simulator

```bash
godot --headless --script res://tools/spawn_simulator/run_simulator.gd -- --location cafe_interior --seed 12345 --count 10000
```

## 2. Phase 0 Test Coverage

### Unit Tests

| Test File | Tests | Description |
|-----------|-------|-------------|
| test_data_validation.gd | 7 | Valid data passes, no duplicate IDs, cross-references valid, no circular quest deps |
| test_tier_roll.gd | 4 | Weighted distribution matches expected weights, legendary is rarest, edge cases |
| test_deterministic_seed.gd | 5 | Same seed = same result, different seed = different result, valid outputs, reasonable success rate |
| test_quest_prerequisite.gd | 4 | No prerequisites, met prerequisites, unmet prerequisites, partial prerequisites |
| test_event_cooldown.gd | 4 | Cooldown value exists, on cooldown blocks, cooldown expires, never triggered allows |

### Integration Tests

| Test File | Tests | Description |
|-----------|-------|-------------|
| test_save_serialization.gd | 6 | Round-trip serialization, validation catches errors, write/reload, backup preservation |
| test_save_version_rejection.gd | 5 | Version is set, newer version rejected, migration interface exists, future version rejected, required fields present |

## 3. Manual Verification Checklist

The following must be manually verified in Godot (cannot be automated without Godot installed):

- [ ] Project opens without errors
- [ ] Boot Scene runs and transitions to Main Menu
- [ ] Main Menu displays New Game, Load Game, Quit
- [ ] New Game enters prototype gameplay scene
- [ ] Player moves in four directions (WASD/Arrow keys)
- [ ] Player can interact with Coffee Machine (press E/Space)
- [ ] Player can interact with Counter (press E/Space)
- [ ] Scene transition works (walk to exit, press E, arrive in Exterior)
- [ ] Return transition works (Exterior → Interior)
- [ ] Autoload services load without errors
- [ ] No console errors during gameplay

## 4. Data Validation Rules

The Data Validator checks:

1. **Duplicate IDs** — no two entries of the same type share an ID
2. **Missing references** — all cross-references point to existing entries
3. **Invalid enum values** — animal_type, event_type, weather, season, tier IDs
4. **Negative weights** — spawn weights, tier weights must be ≥ 0
5. **Incompatible traits** — symmetry check (if A lists B as incompatible, B should list A)
6. **Missing localization keys** — display_name_key must be non-empty
7. **Invalid scene paths** — scene_path must exist via ResourceLoader
8. **Circular quest dependencies** — DFS cycle detection on prerequisite graph
9. **Malformed effects** — valid type, valid target, numeric magnitude

## 5. Spawn Simulation Verification

The Spawn Simulator verifies:

- Deterministic output with same seed and inputs
- Breed distribution matches location weights
- Tier distribution matches configured weights
- Trait distribution respects personality affinities
- Ability distribution respects tier capacity
- Failed/empty spawns are counted and reported

## 6. Save System Verification

- Atomic write strategy (temp → validate → backup → replace)
- Invalid save data does not overwrite valid backup
- Version rejection for unsupported save versions
- Migration interface exists and is documented
- All required save fields are present in serialized output

## 7. Future Testing Phases

- **Phase 1:** Gameplay scene tests (customer queue, order processing, drink mini-games)
- **Phase 2:** Balance testing (economy, reputation curves, encounter rates)
- **Phase 3:** Save migration tests (when version 2 is introduced)
- **Phase 4:** Performance testing (scene load times, memory usage)
- **Release:** Platform-specific testing (Windows, optional Web/Linux/macOS)
