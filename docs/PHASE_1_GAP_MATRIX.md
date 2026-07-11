# Phase 1 Gap Matrix

## Purpose

Every identified gap between the current Phase 0 architecture and the Phase 1 minimum gameplay loop, classified by severity and assigned to a specific implementation phase.

## Severity Definitions

- **BLOCKER** — Prevents Phase 1 development from proceeding
- **HIGH** — Must be resolved before the corresponding Phase 1 sub-phase can be implemented
- **MEDIUM** — Should be resolved during the corresponding sub-phase; workaround possible
- **LOW** — Minor issue; can be deferred without blocking
- **INFORMATIONAL** — No action required; noted for awareness

## Gap Matrix

| ID | Area | Current State | Required State | Gap | Severity | Phase | Proposed Action |
|----|------|---------------|----------------|-----|----------|-------|-----------------|
| G001 | Save Schema | save_version=1, no shop_state, no pet_state, no day_summary | save_version=2, shop_state, pet_state, day_summary, quest_progress | Missing fields for Phase 1 gameplay | HIGH | 1I | Extend SaveData with new fields, implement v1->v2 migration |
| G002 | Save Schema | animal_instances is untyped Array | pet_runtime_states with typed PetRuntimeState | No schema enforcement for pet data | MEDIUM | 1G | Create PetRuntimeState class with to_dict/from_dict |
| G003 | Save Schema | quest_status is Dictionary of quest_id->enum | quest_progress with objective counts, completed_quest_ids, quest_rewards_granted | No objective progress tracking, no reward idempotency | HIGH | 1H | Extend quest_runtime in SaveData |
| G004 | Autoloads | No TimeManager | TimeManager autoload owning current_day, current_time_phase | No system owns time progression | HIGH | 1C | Create TimeManager autoload |
| G005 | Autoloads | No QuestManager | QuestManager autoload owning quest progress and completion | GameManager handles quests via simple status enum, no objective tracking | HIGH | 1H | Create QuestManager autoload |
| G006 | EventBus | Missing shop_opened, shop_closed events | Shop state events for QuestManager and CustomerSpawner | No decoupled shop state notification | HIGH | 1C | Add shop_opened, shop_closed signals to EventBus |
| G007 | EventBus | Missing order_created, order_completed, order_failed events | Order lifecycle events for QuestManager and economy | No decoupled order notification | HIGH | 1D | Add order signals to EventBus |
| G008 | EventBus | Missing pet_spawned, pet_discovered, pet_trust_changed events | Pet encounter events for QuestManager and save | No decoupled pet encounter notification | HIGH | 1G | Add pet signals to EventBus |
| G009 | EventBus | Missing day_started, day_ended events | Day lifecycle events for all systems | No decoupled day notification | HIGH | 1C | Add day signals to EventBus |
| G010 | EventBus | Missing drink_prepared event | Coffee preparation event for OrderManager | No decoupled preparation notification | MEDIUM | 1E | Add drink_prepared signal to EventBus |
| G011 | EventBus | Missing quest_objective_progressed event | Objective progress event for UI | No decoupled objective notification | MEDIUM | 1H | Add quest_objective_progressed signal to EventBus |
| G012 | EventBus | money_changed emits amount (ambiguous: delta or total?) | money_changed emits new_total (absolute) | Ambiguous payload contract | LOW | 1F | Clarify payload: new_total int |
| G013 | Data Resources | No CustomerData resource class | CustomerData for customer archetypes | No data-driven customer definitions | MEDIUM | 1D | Create CustomerData resource class and JSON |
| G014 | Data Resources | No RecipeData resource class | RecipeData for recipe definitions (ingredients, steps) | MenuItemData has ingredients array but no recipe steps | MEDIUM | 1E | Create RecipeData or extend MenuItemData |
| G015 | Data Resources | No OrderData resource class | OrderData for order definitions | No data-driven order definitions | LOW | 1D | Orders are runtime-generated; static definition may not be needed |
| G016 | Data Resources | No PetRuntimeState class | PetRuntimeState for persistent pet state | animal_instances is untyped Array of Dictionaries | MEDIUM | 1G | Create PetRuntimeState class |
| G017 | Data Resources | No iced_americano menu item | iced_americano recipe (coffee, water, ice) | Phase 1 loop requires Iced Americano | LOW | 1E | Add iced_americano.json to data/menu/ |
| G018 | Quest Data | Quest objectives are Array[Dictionary] (untyped) | Typed objective structure with id, type, target, count, completion tracking | No schema enforcement for objectives | MEDIUM | 1H | Create QuestObjectiveData or document objective Dictionary schema |
| G019 | Quest Data | Quest "chapter1_the_light" has 3 objectives | 7 objectives for Phase 1 loop | Quest does not cover full Phase 1 loop | HIGH | 1H | Update quest JSON with 7 objectives |
| G020 | Quest Data | No quest_progress in save | quest_progress Dictionary tracking objective completion counts | No way to persist objective progress | HIGH | 1H | Add quest_progress to SaveData |
| G021 | Quest Data | No quest_rewards_granted in save | quest_rewards_granted Array tracking which rewards have been given | Duplicate reward prevention after reload | HIGH | 1H | Add quest_rewards_granted to SaveData |
| G022 | Scenes | PrototypeScene has no ShopController | ShopController with state machine | No shop operation gameplay | HIGH | 1C | Create ShopController component |
| G023 | Scenes | PrototypeScene has no CoffeeStation | CoffeeStation with preparation mini-game | No coffee preparation gameplay | HIGH | 1E | Create CoffeeStation component |
| G024 | Scenes | PrototypeScene has no DeliveryCounter | DeliveryCounter with order validation | No delivery gameplay | HIGH | 1F | Create DeliveryCounter component |
| G025 | Scenes | PrototypeScene has no CustomerSpawner | CustomerSpawner with spawn timing | No customer arrival gameplay | HIGH | 1D | Create CustomerSpawner component |
| G026 | Scenes | PrototypeScene2 has no PetSpawner | PetSpawner with encounter pool | No pet encounter gameplay | HIGH | 1G | Create PetSpawner component |
| G027 | Scenes | IntroOverlay exists but layout/input unstable | IntroOverlay for narrative intro with stable input + layout | Historical layout/input issues | MEDIUM → CLOSED IN 1B | 1B | Completed 2026-07-12 — intro input contract, layout containment, and diagnostic coverage landed. Future phases may restyle visuals. |
| G028 | Scenes | No DaySummary UI | DaySummary showing stats and advancing day | No end-of-day report | HIGH | 1I | Create DaySummary UI scene |
| G029 | Scenes | No OrderPanel UI | OrderPanel showing customer order | No order display | MEDIUM | 1D | Create OrderPanel UI scene |
| G030 | Scenes | No InteractionPrompt UI | InteractionPrompt showing prompt text | No interaction feedback | LOW | 1B | Create InteractionPrompt UI |
| G031 | Enums | No ShopStatus enum | ShopStatus enum (CLOSED, OPENING, OPEN, SERVING, CLOSING, DAY_ENDED) | No typed shop state | HIGH | 1C | Add ShopStatus enum to GameEnums |
| G032 | Enums | No OrderStatus enum | OrderStatus enum (CREATED, ACCEPTED, PREPARING, READY, COMPLETED, FAILED) | No typed order state | MEDIUM | 1D | Add OrderStatus enum to GameEnums |
| G033 | Enums | No PetEncounterState enum | PetEncounterState enum | No typed encounter state | LOW | 1G | Add PetEncounterState enum to GameEnums |
| G034 | Constants | No starting unlocked menu items | Default unlocked menu for new game | New game has no menu unlocked | LOW | 1B | Add DEFAULT_UNLOCKED_MENU to Constants |
| G035 | Constants | No starting quest ID | Default active quest for new game | New game has no quest active | LOW | 1B | Add DEFAULT_QUEST_ID to Constants |
| G036 | Constants | No time phase transition rules | Defined legal time phase transitions | No time progression rules | MEDIUM | 1C | Add TIME_PHASE_ORDER to Constants |
| G037 | Spawn System | Simulator shows 100% cat_orange_tabby despite 60:40 weights | Both cat and dog should appear in distribution | Possible RNG seeding or logic issue | MEDIUM | 1G | Investigate _roll_breed and DeterministicRNG seeding |
| G038 | Save Manager | _build_save_data does not pull shop_status or day_summary | Save includes shop_state and day_summary | Save missing Phase 1 state | HIGH | 1I | Extend _build_save_data |
| G039 | Save Manager | No v1->v2 migration implemented | Migration function for new schema fields | v1 saves cannot load in Phase 1 | HIGH | 1I | Implement _migrate_v1_to_v2 in SaveMigration |
| G040 | GameManager | start_new_game does not set shop_status, unlocked_menu, active_quest | Initialize all Phase 1 state on new game | New game missing Phase 1 defaults | HIGH | 1B | Extend start_new_game() |
| G041 | GameManager | No day reset logic | Reset day_summary on day_started | Day stats accumulate across days | HIGH | 1I | Add reset_day_summary() method |
| G042 | Cross-platform | DirAccess.remove_absolute used in SaveManager._delete_file | Use DirAccess.remove with user:// path | remove_absolute may behave differently on Web | LOW | Future | Replace with user://-relative path removal |
| G043 | Cross-platform | No touch input mappings | Touch input for mobile | Mouse/keyboard only | INFORMATIONAL | Future | Add touch actions when mobile port begins |
| G044 | Cross-platform | Fixed 1280x720 viewport | Responsive UI for different resolutions | Fixed resolution assumption | INFORMATIONAL | Future | Use canvas_items stretch mode (already set) |
| G045 | Testing | No test for shop state transitions | Test shop state machine legal/illegal transitions | No automated shop validation | HIGH | 1C | Write test_shop_state_transitions |
| G046 | Testing | No test for order lifecycle | Test order create/complete/fail | No automated order validation | HIGH | 1D | Write test_order_lifecycle |
| G047 | Testing | No test for quest objective progression | Test objective count increment and completion | No automated quest validation | HIGH | 1H | Write test_quest_progression |
| G048 | Testing | No test for quest idempotency | Test duplicate completion prevention | No duplicate reward prevention test | HIGH | 1H | Write test_quest_idempotency |
| G049 | Testing | No test for pet trust mutation | Test trust increment and persistence | No automated pet trust validation | MEDIUM | 1G | Write test_pet_trust |
| G050 | Testing | No test for save/load with Phase 1 state | Test save and reload preserves all Phase 1 state | No Phase 1 save integration test | HIGH | 1I | Write test_phase1_save_load |
| G051 | Testing | No test for duplicate reward prevention after reload | Test reload does not grant duplicate rewards | No idempotency integration test | HIGH | 1I | Write test_duplicate_reward_prevention |
| G052 | Testing | No test for day summary | Test day summary accumulates correctly | No day summary test | MEDIUM | 1I | Write test_day_summary |
| G053 | Documentation | No Phase 1 implementation sequence | Ordered sub-phases for Phase 1 | No implementation roadmap | HIGH | 1A | Define in audit report |
| G054 | Quest Data | QuestData.objectives lacks count field on all objectives | Some objectives need count (e.g., serve 1 customer) | Objective count tracking inconsistent | LOW | 1H | Document objective schema with optional count field |
| G055 | Spawn System | SpawnSystem references DataManager directly | Accept data as parameter for testability | Hard to unit test without autoloads | LOW | 1G | Refactor to accept data provider interface |
| G056 | EventBus | animal_encountered and animal_bond_changed use animal naming | Phase 1 uses pet naming convention | Naming inconsistency | LOW | 1G | Add pet_* signals, deprecate animal_* in future |
| G057 | Constants | SCENE_PROTOTYPE and SCENE_PROTOTYPE_2 names | SCENE_CAFE_INTERIOR and SCENE_CAFE_EXTERIOR | Misleading prototype naming | LOW | 1B | Rename constants during scene rename |
| G058 | GameManager | quest_status uses enum but no ACTIVE initialization | New game should start quest as ACTIVE | Quest not activated on new game | MEDIUM | 1B | Set quest_status to ACTIVE in start_new_game |

## Summary by Severity

| Severity | Count |
|----------|-------|
| BLOCKER | 0 |
| HIGH | 25 |
| MEDIUM | 14 |
| LOW | 12 |
| INFORMATIONAL | 2 |
| **Total** | **58** |

## Summary by Phase

| Phase | Count |
|-------|-------|
| 1A | 1 |
| 1B | 8 |
| 1C | 7 |
| 1D | 6 |
| 1E | 3 |
| 1F | 2 |
| 1G | 7 |
| 1H | 8 |
| 1I | 8 |
| Future | 4 |
| **Total** | **58** |

## Key Finding

**Zero BLOCKER-severity gaps.** All 58 gaps are HIGH or below. The Phase 0 architecture can safely support Phase 1 with documented, controlled extensions. No foundational defect prevents responsible Phase 1 development.
