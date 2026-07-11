# ADR-010: Windows-First Cross-Platform Strategy

## Context

Brewway: Coffee & Paws targets Windows Desktop as the primary release platform. Web Browser and Android/iOS are future targets after the Windows version is stable.

Architecture decisions made during Phase 0 and Phase 1 must not unnecessarily block later ports.

## Decision

Adopt a **Windows Desktop First, Cross-platform Ready** approach:

1. **Develop and stabilize on Windows Desktop first.**
2. **Use only cross-platform-safe Godot APIs.**
3. **Use `user://` for all save paths.** Never hardcode OS-specific paths.
4. **Use `res://` for all resource paths.** Never hardcode absolute paths.
5. **Use GL Compatibility renderer.** Compatible with Web and Mobile.
6. **Avoid native plugins and GDExtensions.** Pure GDScript only.
7. **Avoid OS-specific APIs** (shell_open, execute, etc.) in game code.
8. **Use InputMap for all input.** Never reference keyboard keys directly in gameplay logic.
9. **Use `canvas_items` stretch mode** for responsive UI across resolutions.
10. **Do not implement Web or Mobile exports until the Windows version is stable.**

### Known Future Risks

| Risk | Classification | Mitigation |
|------|----------------|------------|
| `DirAccess.remove_absolute()` in SaveManager | Future Web risk | Replace with user://-relative path removal before Web port |
| No touch input mappings | Future Mobile risk | Add touch actions when Mobile port begins |
| Fixed 1280x720 viewport | Acceptable | canvas_items stretch mode handles scaling |

## Consequences

- **Positive:** Windows development is unblocked. Future ports require minimal architectural changes.
- **Negative:** Cannot use platform-specific optimizations during Phase 1.
- **Mitigation:** GL Compatibility is sufficient for a 2D pixel art game. Platform-specific optimizations are not needed for Phase 1.

## Status

Accepted — 2025-07-11
