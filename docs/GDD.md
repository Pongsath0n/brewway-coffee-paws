# Game Design Document — Brewway: Coffee & Paws

## 1. Product Vision

The player inherits a small abandoned coffee shop. They restore it, open it to customers, prepare drinks, explore nearby areas, meet cats and dogs, build trust and relationships, respond to weather and community events, and gradually upgrade the shop through main quest progression.

The shop becomes a safe and welcoming place for people and animals.

**Player Fantasy:** I am building a small coffee shop into a warm home for people, cats, and dogs in the community.

The game is cozy and accessible, but the player must actively participate. This is **not** an idle game. Major progression requires active play: operating the cafe, preparing drinks, serving customers, exploring, meeting animals, building trust, resolving events, completing quests, and upgrading the cafe.

## 2. Genre

- Cozy Pixel Art Cafe Simulation
- Animal Discovery
- Relationship and Collection
- Light Story-driven Management

## 3. Platform

- **Primary:** Windows PC (offline-first)
- **Optional later:** Web Demo, Linux, macOS, Steam, Mobile
- V1 requires no backend, database, cloud account, API, or runtime AI.

## 4. Art Direction

Top-down cozy HD pixel art inspired by GBA-era RPGs, with higher-resolution assets, smoother animation, improved lighting, weather effects, and modern usability.

- Tile size: 32x32 pixels
- Base resolution: 1280x720
- Integer scaling where appropriate
- Top-down 3/4 view, orthographic, no camera rotation in V1

See [ART_DIRECTION.md](ART_DIRECTION.md) for full details.

## 5. World Scope (V1)

Small connected scenes — not open world:

| Scene | Description |
|-------|-------------|
| Cafe Interior | Main gameplay area — drink preparation, customer service |
| Cafe Exterior | Entry area, outdoor seating |
| Cafe Backyard | Animal interaction space |
| Small Park | Exploration, animal encounters |
| Local Market | Ingredient shopping, NPC interactions |
| Riverside | Scenic exploration, seasonal events |
| Stray Alley | Stray animal encounters |

Each scene loads separately with explicit transition points.

## 6. Gameplay Systems

The architecture supports the following systems. Phase 0 establishes contracts and interfaces; full implementation comes in later phases.

- Player Movement, Interaction, Scene Transition
- Game State, Time, Day/Night, Store Hours, Seasons, Weather, Weather Crisis Events
- Cafe Operation, Daily Menu, Customer Spawn/Queue/Patience, Orders, Coffee Mini Games
- Economy, Cafe/Cat/Dog Reputation
- Animal Spawn, Tier, Personality, Trait, Ability, Visual Variant, Trust, Bond, Stray Status, Friend Referral, Resident Capacity, Companion
- Quest, Story Flags, Event, Animal Journal
- Cafe Upgrade, Furniture Placement
- Save/Load, Settings, Debug Tools, Data Validation

## 7. Animal System

V1 uses ~12 breed templates:

**Cats:** Orange Tabby, Black Cat, White Cat, Scottish Fold, Persian, Maine Coon

**Dogs:** Thai Dog, Shiba Inu, Corgi, Husky, Golden Retriever, Samoyed

Variety comes from Tier, Trait, Ability, Personality, Trust, Bond, Story, and Residence Status — not from hundreds of breeds.

**Animals are characters, not disposable inventory.**

## 8. Tier System

| Internal ID | Player-Facing (TBD) | Weight | Traits | Abilities |
|-------------|---------------------|--------|--------|-----------|
| common | Familiar | 55 | 1 | 0 |
| uncommon | Unusual | 27 | 2 | 1 |
| rare | Remarkable | 12 | 2 | 1 |
| epic | Exceptional | 5 | 3 | 2 |
| legendary | Mythic | 1 | 4 | 3 |

Legendary encounters require meaningful conditions (quest gates, seasonal conditions, reputation requirements, fairness protection) — not raw random chance alone.

No monetized rate boosts, gacha, loot boxes, or pay-to-win.

## 9. Time, Season, Weather

**Time Phases:** Morning, Afternoon, Evening, Night

**Seasons:** Summer, Rainy, Winter

**Weather:** Clear, Cloudy, Light Rain, Heavy Rain, Storm, Heat Wave, Cold Morning

Weather influences customer spawn, customer demand, animal spawn, cafe operation, events, and ambient presentation.

**Crisis Events:** Flood, Heat Wave, Roof Leak, Power Outage, Storm Damage — with multiple player responses and persistent consequences.

## 10. Cafe Progression

| Level | Name | Requirements |
|-------|------|-------------|
| 1 | Coffee Corner | Starting state |
| 2 | Small Coffee Shop | Money + main quest + reputation |
| 3 | Pet-Friendly Cafe | Money + quest + animal relationship |
| 4 | Community Coffee House | Money + quest + community events |

Upgrades require more than money — they need quest completion, reputation, relationships, and event resolution.

## 11. Main Quest (V1)

| Chapter | Title |
|---------|-------|
| 1 | The Light in the Old Shop |
| 2 | The First Regular Customers |
| 3 | The Guest Who Does Not Order Coffee |
| 4 | The Voice of the Community |
| 5 | The Difficult Season |
| 6 | A Home for Everyone |

## 12. Non-Negotiable Rules

1. Major progression requires active play
2. The game must not become idle
3. Animals are characters, not disposable inventory
4. Tier is not only raw power
5. Legendary encounters require meaningful conditions
6. Cafe upgrades require quest and community progress
7. V1 remains small connected zones
8. V1 remains offline-first
9. Runtime generative AI is excluded
10. Content must be data-driven
11. Save compatibility must be protected
