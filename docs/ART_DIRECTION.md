# Art Direction — Brewway: Coffee & Paws

## 1. Visual Style

Top-down cozy HD pixel art inspired by the clarity and exploration feeling of classic Game Boy Advance role-playing games, enhanced with:

- Higher-resolution assets (not restricted to 32-color palettes)
- Smoother animation (more frames per action)
- Improved lighting (dynamic day/night, warm interior glow, weather effects)
- Modern usability (clear UI, readable silhouettes, high-contrast interaction prompts)

## 2. Technical Specifications

| Parameter | Value |
|-----------|-------|
| Tile size | 32x32 pixels |
| Base resolution | 1280x720 |
| Scaling | Integer scaling where appropriate |
| Camera | Top-down 3/4 view, orthographic |
| Camera rotation | No (V1) |
| Renderer | GL Compatibility |

## 3. Color Palette Direction

- **Cafe Interior:** Warm browns, soft oranges, cream tones, golden lighting
- **Cafe Exterior:** Natural greens, warm wood, stone paths
- **Park/Riverside:** Fresh greens, water blues, seasonal variation
- **Market:** Vibrant but earthy — produce colors, fabric awnings
- **Stray Alley:** Muted tones, cooler shadows, but not grim — cozy alley with hidden warmth
- **Weather effects:** Overlay tints for rain (cool blue), heat (warm orange), storm (dark purple-gray)

## 4. Character Design

### Player Character
- Readable silhouette from top-down 3/4 view
- Clear directional facing
- Simple but charming design — apron, casual outfit
- Placeholder: blue square (Phase 0)

### Animals
- Breed-recognizable silhouettes
- Visual variants within each breed (coat patterns, colors)
- Tier influences visual flair (subtle effects for higher tiers — not neon glow)
- Personality conveyed through idle animations and approach behavior

### NPCs
- Distinct silhouettes and color schemes
- Expressive but not over-detailed for top-down view

## 5. Environment Art

- Tilesets for each scene type (interior, exterior, nature, urban)
- Furniture as separate sprites placed on tile grid
- Weather particle effects (rain, snow, leaves)
- Lighting: warm interior lights, exterior sun/shade, day/night cycle tinting

## 6. UI Art

- Cozy, warm theme matching the cafe aesthetic
- Hand-drawn style buttons and panels
- Clear iconography for menu items, animal traits, quest objectives
- Readable typography at 1280x720 base resolution

## 7. Animation

| Element | Frames (target) | Notes |
|---------|----------------|-------|
| Player walk | 4-8 per direction | 4 directions |
| Player idle | 2-4 | Subtle breathing |
| Animal idle | 2-4 | Personality-influenced |
| Animal walk | 4-6 per direction | |
| Customer walk | 4-6 per direction | |
| Coffee preparation | 4-8 | Mini-game context |
| Weather effects | Continuous | Particle systems |

## 8. Asset Naming Convention

```
assets/<category>/<name>_<variant>_<state>.png

Examples:
assets/player/player_walk_down_01.png
assets/animals/cat_orange_tabby_idle_01.png
assets/tilesets/cafe_interior_floor_01.png
assets/furniture/coffee_machine_idle.png
```

## 9. Original Assets Only

No copyrighted game assets, maps, characters, UI, names, or layouts are used. All art must be originally created or from properly licensed sources with documented attribution.

Phase 0 uses geometric placeholder shapes (colored rectangles/polygons) — no art assets are needed yet.
