# Content Guide — Brewway: Coffee & Paws

## 1. Content Philosophy

Content depth comes from system interactions, not raw quantity. Breed count is intentionally limited (~12). Variety emerges from:

- Tier (5 levels)
- Visual Variants (per breed)
- Personality (3+ types)
- Traits (with incompatibilities)
- Abilities (bond-gated)
- Trust and Bond levels
- Story context
- Residence Status (stray → visitor → resident → companion)

## 2. Animal Content

### Breed Templates (V1)

**Cats (6):** Orange Tabby, Black Cat, White Cat, Scottish Fold, Persian, Maine Coon

**Dogs (6):** Thai Dog, Shiba Inu, Corgi, Husky, Golden Retriever, Samoyed

### Phase 0 Sample Data

| Content | Count | IDs |
|---------|-------|-----|
| Cat breeds | 1 | cat_orange_tabby |
| Dog breeds | 1 | dog_thai_dog |
| Tiers | 5 | common, uncommon, rare, epic, legendary |
| Personalities | 3 | friendly, shy, playful |
| Traits | 4 | loyal, curious, calm, energetic |
| Abilities | 4 | greet, find_treasure, comfort, weather_sense |

### Trait Incompatibilities

| Trait | Incompatible With |
|-------|-------------------|
| curious | calm |
| calm | curious, energetic |
| energetic | calm |

Incompatibilities must be symmetric. The validator warns if they are not.

### Tier Capacities

| Tier | Max Traits | Max Abilities |
|------|-----------|---------------|
| common | 1 | 0 |
| uncommon | 2 | 1 |
| rare | 2 | 1 |
| epic | 3 | 2 |
| legendary | 4 | 3 |

## 3. Menu Content

### Phase 0 Sample Data

| Item | Price | Difficulty | Category |
|------|-------|-----------|----------|
| Americano | 35 | 1 | coffee |
| Latte | 50 | 2 | coffee |

## 4. Quest Content

### Phase 0 Sample Data

| Quest | Chapter | Prerequisites |
|-------|---------|--------------|
| chapter1_the_light | 1 | None |

Quests must not have circular prerequisite dependencies. The validator detects cycles via DFS.

## 5. Event Content

### Phase 0 Sample Data

| Event | Type | Cooldown | Trigger |
|-------|------|----------|---------|
| flood | crisis | 14 days | heavy_rain, day ≥ 3 |

Events have multiple outcomes with different costs, reputation changes, and flag sets.

## 6. Weather Content

### Phase 0 Sample Data

| Weather | Customer Mod | Animal Mod | Crisis Trigger |
|---------|-------------|-----------|---------------|
| clear | 1.0 | 1.0 | No |
| light_rain | 0.7 | 1.3 | No |

## 7. Season Content

### Phase 0 Sample Data

| Season | Duration | Top Weather |
|--------|----------|-------------|
| summer | 14 days | clear (50%) |
| rainy | 14 days | light_rain (30%) |
| winter | 14 days | cloudy (30%) |

## 8. Location Content

### Phase 0 Sample Data

| Location | Scene | Breeds |
|----------|-------|--------|
| cafe_interior | PrototypeScene.tscn | cat_orange_tabby (60), dog_thai_dog (40) |

## 9. Adding New Content

1. Create a JSON file in the appropriate `data/` subdirectory
2. Follow the schema in [DATA_SCHEMA.md](DATA_SCHEMA.md)
3. Use stable IDs — never change an ID after content is released
4. Use localization keys for all display text
5. Run the data validator: `godot --headless --script res://tools/data_validator/run_validator.gd`
6. Add test data to the spawn simulator if applicable
7. Update documentation if new content types or fields are introduced

## 10. Localization Key Convention

```
<category>.<id>.<field>

Examples:
breed.cat_orange_tabby.name
breed.cat_orange_tabby.desc
tier.common.name
trait.curious.name
quest.chapter1_the_light.name
interact.coffee_machine
```

Localization files will be added in a future phase. Phase 0 uses keys only — no translation files yet.
