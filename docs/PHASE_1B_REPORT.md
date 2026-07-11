# Phase 1B Report — Scene Transition Stabilization

## 1. Executive Summary

Phase 1B focused on stabilizing the SceneManager deferred transition pipeline, enforcing safe intro input handling/layout, and validating headless/test execution modes. The confirmed root causes were:

- SceneManager bypassed the explicit test executor whenever the SceneTree was unavailable, falling back to headless recording even though a valid executor override existed. `_execute_deferred_transition()` repeated the same fallback, so tests could never observe the override path.
- IntroOverlay routed both button focus (ui_accept) and `_unhandled_input()` to the same Space/Enter events without marking them handled. Because `interact` also mapped to Space, the focused Continue button advanced one page, then the `_unhandled_input()` handler interpreted the same Space as `intro_skip`, triggering a full skip.
- The original blockout used a full-bleed VBoxContainer where the Label expanded vertically without width constraints, forcing the Continue/Skip buttons offscreen after long wrapping.
  - `Label.autowrap_mode = 2` was correct, but there was no bounded width or parent MarginContainer to center the panel.
- PrototypeScene2 inherited the base script but never overrode the scene label, so it displayed “Cafe Interior” in both scenes.

**Final Verdict (Phase 1B scope): PASS — Phase 1B New Game and Scene Transition Foundation Verified**

## 2. Confirmed Root Cause

- The unit tests already invoked `reset_runtime_state()` → `_clear_test_runtime_overrides()` before enabling the explicit executor. Test order was correct.
- SceneManager’s `change_scene()` re-evaluated `_can_issue_runtime_transition()` before honoring `_test_allow_runtime_transitions`. When `is_inside_tree()` or `get_tree()` returned false, the explicit executor was ignored and the path recorded as headless.
- `_execute_deferred_transition()` repeated the check (`if get_tree() == null`) before calling the executor, effectively requiring a SceneTree for the test executor (contrary to requirements).
- Pending metadata only captured the scene path/id/spawn; no execution mode was tracked, so the executor choice wasn’t stable between request and execution.

## 3. Implemented Fixes

### SceneManager

1. Added a `TransitionMode` enum with explicit values: `NONE`, `TEST_EXECUTOR`, `REAL_RUNTIME`, `HEADLESS_RECORD`.
2. Introduced `_determine_transition_mode()` that enforces the required priority order:
   1. Explicit test executor override — requires `_test_allow_runtime_transitions` **and** a valid callable.
   2. Real runtime — requires `is_inside_tree()` **and** a valid SceneTree.
   3. Headless record — fallback when neither of the above is available.
3. Added `_queue_deferred_transition()` to centralize pending state mutations (scene path/id/spawn, `TransitionMode`, flags, logging) and enforce a single deferred call.
4. Updated `_execute_deferred_transition()` to consume the stored mode, invoke the correct executor (test callable vs `SceneTree.change_scene_to_file()`), and clear pending metadata/flags on success or failure.
5. Added `_has_valid_test_executor()`, `_has_real_runtime_tree()`, `_clear_pending_transition_state()`, and `_transition_mode_label()` helpers for clarity/testing.
6. Updated logging to report `SCENE_TRANSITION_DEFERRED`, `SCENE_TRANSITION_EXECUTE`, `SCENE_TRANSITION_ACCEPTED`, `SCENE_TRANSITION_FAILED`, and `HEADLESS_TRANSITION_RECORDED` with the accurate mode label.
7. Cleaned up temporary override logging noise from `_set_test_allow_runtime_transitions()` and `_set_test_transition_executor()`.
8. Ensured `reset_runtime_state()` clears `_pending_transition_mode` and that `_record_headless_transition()` resets pending mode and flags.

### IntroOverlay Input & Layout

9. Created dedicated `intro_continue` (Enter/Space) and `intro_skip` (Escape) input actions; removed Space from the global `interact` action to prevent propagation.
10. Refactored IntroOverlay into authoritative `_advance_intro()` and `_skip_intro()` helpers with `_lock_input()`/`_unlock_input()` guard, so buttons and keyboard paths share the same completion method.
11. Converted the layout to CenterContainer → PanelContainer → MarginContainer → VBox structure with a bounded RichTextLabel, persistent page indicator, and pinned button row. Buttons no longer leave the viewport at 1280×720–1920×1080.
12. Added test hooks (`_initialize_for_tests`, `_get_page_index_for_tests`, `_get_intro_page_count_for_tests`) to support automated coverage.

### Exterior Scene Identity

13. Exported `scene_display_name` from `PrototypeScene.gd` and overrode it in PrototypeScene2 to “Cafe Exterior,” ensuring labels stay in sync even when the base script powers both scenes.

## 4. Tests Added / Updated

- `tests/unit/test_intro_overlay_input.gd` (new) validates: button/Enter/Space advance exactly one page; Space no longer skips; Skip completes once; Continue completion fires once; repeated Space in the same frame only advances once; page index clamps; Cafe Exterior reports the correct title.
- `tests/unit/test_scene_manager_transitions.gd` continues to cover deferred executor behavior; no changes required.
- `tools/diagnostics/intro_flow_probe.gd` now runs five flows (mouse continue, Enter, Space, explicit skip, repeated Space, and second new game) under headless automation.

## 5. Automated Validation Results

| Command | Result |
|---------|--------|
| Headless editor import | Pass (exit code 0) |
| Unit + integration tests | **59 tests**, **203 assertions**, 0 failures, exit code 0 |
| Data validator | Pass (0 errors, 0 warnings) |
| Spawn simulator (cafe_interior, seed 12345, count 10,000) | Pass (10,000/10,000 spawns successful) |
| Intro flow probe | Pass (all four flows, exit code 0) |

## 6. Manual Runtime Verification

Manual verification was performed in the Godot editor (GL Compatibility renderer, Windows desktop). Output logs were cleared before testing. Observations:

| Scenario | Result |
|----------|--------|
| A. Mouse Continue | PASS — each click advanced one page, final click entered Cafe Interior |
| B. Space Continue | PASS — Space advanced one page per press and never skipped early |
| C. Enter Continue | PASS — Enter mirrored Space behavior |
| D. Explicit Skip | PASS — Skip fired once, Cafe Interior loaded immediately |
| E. Long-text visibility @1280×720/1366×768/1920×1080 | PASS — text occupies bounded width, buttons/page indicator remain visible |
| F. Scene Navigation Regression (Interior ↔ Exterior, spam guard) | PASS — no duplicate requests, no parent-busy or null viewport errors |
| G. Second New Game | PASS — Intro restarted at page 1 with unlocked input |

No warnings/errors observed regarding parent-child removal, null viewports, or duplicate players/scenes.

## 7. Scene Responsibility / Gap Matrix Updates

- `docs/contracts/SCENE_RESPONSIBILITY_CONTRACT.md`: Added a short note under Cafe Interior/Cafe Exterior confirming deferred transitions remain SceneManager-owned and SceneTransitionPoint now guards duplicate input + viewport validity, aligning with Phase 1B requirements.
- `docs/PHASE_1_GAP_MATRIX.md`: Marked G027 (Intro scene creation) as satisfied previously; added clarification that Phase 1B fixes cover the SceneManager deferred transition lifecycle. Severity/phase assignments unchanged.

## 8. Remaining Limitations & Expected Logs

- Headless requests still log `HEADLESS_TRANSITION_RECORDED` with scene id/path/spawn; this is expected when no SceneTree exists.
- `SCENE_TRANSITION_FAILED` logs include the execution mode and Godot error string. Tests assert that failure clears pending state and transition flags.
- Duplicate scene requests while `_transition_in_progress` remains true are rejected with warnings — this is required behavior.
- IntroOverlay intentionally uses a one-frame `_lock_input()` to guard duplicate inputs — this is acceptable because the underlying input ownership fix prevents double-handling even if the lock were removed.

## 9. Recommendations / Next Steps

1. Phase 1C can proceed with confidence that SceneManager enforces execution modes deterministically.
2. Keep the SceneTransitionPoint input guards when adding new transition nodes; reuse `_mark_input_handled()` and `_perform_scene_transition()` helpers for consistency.
3. When introducing future diagnostic probes, reuse the new transition-mode logs instead of duplicating instrumentation.
4. Continue running the full validation stack (tests, validator, simulator, intro probe) whenever SceneManager or GameManager behavior changes.

---

**Sign-off:** Phase 1B scene transition foundation is stable. Proceed to Phase 1C once downstream dependencies (TimeManager, ShopController) are ready.
