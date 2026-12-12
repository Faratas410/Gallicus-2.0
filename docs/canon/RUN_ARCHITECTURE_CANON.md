# CANON — RUN ARCHITECTURE CANON

Status: Single source of truth

If another doc conflicts, this doc wins.

Last merged from: legacy:run_architecture_ledger, legacy:runtime_architecture_split, legacy:flow_wiring_contract, legacy:run_ui_phase_paths_and_names

## Canon Contract

12 dicembre 2026. SaveManager delega i checkpoint a SaveSystem. Durante
Continue il RunManager passa il controllo di SaveContinueBoundary, che
prova ogni candidato su uno stato temporaneo prima di applicarlo al vivo.
Ordine e limiti in [data schema](../data_schema.md). Un errore di riscrittura
non mette in quarantena la copia da cui si sta recuperando.

RunManager prepara `receipt_preview` per l'incasso. La UI riceve importo,
trattenuta, bonus, scadenza, quota, scarto, Denari e indicazione di percorso
breve. La liquidazione continua a usare Gloria netta, scadenza e stato del
debito precedente al premio. Nessun intento, checkpoint o fase aggiuntiva.

Ultima Era (30 ottobre 2026): `get_campaign_dialogue()` sceglie la scena
d'Era con `_final_scene_due()` secondo `FINAL_ERA_SCENES` e `era_runs`, solo
se nessuna scena e' stata ascoltata nel percorso. `RunManager` valida
`request_final_ledger_choice` e `request_final_copy_choice` (fase
`BET_PRESENT`, prima arena, scena gia' vista, decisione non presa) e invia
`final_ledger_resolved` e `final_copy_resolved`; SaveManager scrive scelta e
saldo in un'unica operazione su `meta.final_era`. La conferma di `final_bando`
segna l'ultimo bando come aperto; la chiusura del percorso, in `_sing_gesta`,
lo registra chiuso o mancato insieme alla strofa. Dopo la chiusura del conto
`_ledger_change` non modifica piu' il saldo, `get_banco_view` non offre voci e
`_open_bando_for_run` non apre bandi dopo l'ultimo. La UI riusa il foglio del
posto senza rinvio e il Banco mostra la chiusura; non decide nulla.

I tre passi dell'arco del posto (caso, confronto, copia) sono aperti da
`RunManager` solo dall'Era indicata in `SEAT_STEP_ERAS` e dopo il loro
richiamo, che `get_campaign_dialogue()` propone dopo scene d'Era e racconti, e solo quando
`RunState.campaign_scenes_heard` e' vuoto. La conferma di una scena
(`request_dismiss_campaign_dialogue`) la aggiunge a quella lista del percorso e
salva il checkpoint, cosi' la ripresa non accoda un richiamo dopo una scena
gia' ascoltata. La UI non decide l'ordine: interroga RunManager.
Il caso `seat_kept` si presenta al primo `BET_PRESENT` di un percorso, dopo
il dialogo eventuale. `RunManager` valida `request_seat_case_choice` e invia
`seat_case_resolved`; la UI mostra il foglio e invia gli intenti. Il profilo
registra scelta, Era e addebito in un'unica scrittura. La pressione della
testimonianza viene applicata all'apertura dei percorsi successivi nella
stessa Era e viene conservata nei checkpoint ordinari della run.
L'esito seleziona un seguito narrativo, presentato tramite il checkpoint
dialogo esistente dopo la conferma; se la sessione si interrompe prima, il
seguito non letto riappare al resume. I dialoghi letti restano nel profilo.
Il confronto delle tracce usa `request_seat_inquiry_action` e
`seat_inquiry_changed`: RunManager verifica la fase e le due letture prima
di accettare la conclusione. Il rinvio appartiene al checkpoint della run;
letture e conclusione appartengono al profilo.
Dopo la conclusione, il gesto `ASCOLTA LA RISPOSTA` propone subito la scena
coerente con la via scelta, prima di riprendere il rito. L'id letto e'
conservato nel profilo con gli altri dialoghi; interrompere la scena non la
segna come letta e la ripresa la ripropone.
Dopo tale risposta, `request_seat_copy_choice` permette di pagare 5 Denari
per trascrivere l'annotazione anche per Nerio, lasciarla solo a Dima senza
pagare o rinviare. RunManager valida la fase, SaveManager scrive la scelta e
l'eventuale addebito insieme, e `seat_copy_resolved` aggiorna la UI. Il rinvio
appartiene al checkpoint; la scelta al profilo. Un dialogo e l'Archivio mostrano
la destinazione senza identificare l'assente. La copia pagata registra anche
l'Era: RunManager deriva il prezzo della polizza ridotto di 1 Denaro solo in
quella stessa Era, senza modificare la copertura o applicare lo sconto al resume
come nuovo addebito. I profili precedenti con copia pagata migrano nell'Era
corrente se la campagna non e' terminata.
Negli scambi della prima arena la query di presentazione puo' usare due
battute dipendenti da `meta.seat_copy`, una sola volta: dal 31 ottobre 2026
`_prepare_seat_copy_echo()`, all'apertura del primo percorso dopo la scelta,
segna `RunState.seat_copy_echo` e `meta.seat_copy_echoed`; il checkpoint
conserva il percorso dell'eco per il resume. La query resta pura, muta in
Silenzio e dopo il congedo.

This document is authoritative for its category.
No other file may redefine these concepts.
All changes to systems described here must update this document in the same PR.


## Index

- [Core authority](#core-authority)
- [Phase contract](#phase-contract)
- [Event rules (GameEvents)](#event-rules-gameevents)
- [GameEvents signals](#gameevents-signals-required-for-level-3-flow)
- [Runtime L3 (active path)](#runtime-l3-active-path)

## SOURCE: legacy:run_architecture_ledger

# Run Architecture Ledger

**Status:** CANON  
**Scope:** Authoritative run architecture ownership ledger and extension rules.  
**Legacy source lineage:** legacy:CODEX_GOLDEN_CHECKLIST  
**Last updated:** 2026-02-11  
**Notes:** Overlaps with: legacy:flow_wiring_contract, legacy:FLOW_OFFICIAL_EA.

## Overlap
- Overlaps with: legacy:flow_wiring_contract, legacy:FLOW_OFFICIAL_EA.

## Core authority

- `RunManager` (`res://scripts/systems/run_manager.gd`) is the **only** flow authority.
- `RunManager` is the only runtime owner allowed to:
  - advance phases,
  - apply outcomes to `RunState`,
  - emit global outcome events through `GameEvents`.
- No parallel flow controller is allowed.

## RunManager Responsibilities (Current Canon)

`RunManager` currently owns and coordinates the following runtime responsibilities:

### Owns

- Phase state machine ownership (`RunPhase`) and progression authority.
- Request handling via `GameEvents` request signals.
- `RunState` mutation as the single source of gameplay state changes.
- Phase transitions exclusively via `_set_phase(...)`.
- UI trigger authority (`emit payload` / `show_phase`), while keeping UI reactive.
- Watchdog activity tracking and stall monitoring hooks.
- Session/run correlation id lifecycle used by `FlowLogger` traces.

### Does NOT Own

- Rendering and visual composition.
- Direct UI node mutation as gameplay authority.
- Economy/progression legacy systems (`coins`/`tokens`/`xp`/`level`): partially purged; intro token-shop request/cost API and progression event-bus signal wiring are removed from active Level 3 flow and must not be reintroduced as RunManager authority.
- Run save payload for active Level 3 excludes legacy progression/shop keys (`level`, `xp`, `difficulty_tier`, `upgrade_tokens`, `upgrade_costs`) and keeps only runtime-required fields (`arena_index`, `coins`, `corruption`, `upgrades`).
- In active Level 3, `run.corruption` is an integer runtime field with hard cap `100`; it initializes at `0` on new run and is clamped on load.
- In active Level 3, `RunState` also serializes passive Scar runtime fields: `scar_double_count`, `scar_pact_count`, `volatility`, `scar_rng_state`, `scar_roll_index`, `last_pact_corruption_arena_index`, `last_pact_corruption_bet_id` (save/load deterministic Scar RNG continuity + idempotent pact corruption ingestion guard).
- In active Level 3, `RunState` serializes push-luck pressure/echo/threshold state (`audience_pressure`, `audience_pressure_peak`, `signature_echo_bonus_pending`, `signature_echo_note`, `escalation_threshold_3_fired`, `escalation_threshold_5_fired`, `escalation_threshold_7_fired`) and `RunManager` remains sole authority for mutating them.
- In active Level 3, `run.upgrades` is sanitized to an empty schema (`{}`) on init/load/save; legacy stat keys are ignored.
- In active Level 3, combat authority is disabled (`Player`/enemy damage-death runtime is inert) and run termination must not originate from player-death signals.
- In active Level 3, enemy instantiation runtime is removed from `Arena`; `Player` is a visual-only `Node2D` (no CharacterBody2D physics authority), and player/enemy collision-combat runtime is not authoritative.
- In active Level 3, no combat/health/enemy gameplay authority is active; groups and scene nodes remain visual/passive runtime surfaces only.
- In active Level 3, enemy combat HUD assets/wiring (enemy health bars) are removed from active UI runtime path.
- In active Level 3, outcome payload semantics are ritual-only: legacy combat keys are deprecated, and UI bindings must target ritual keys only (no exposed enemy/damage/HP semantics).
- In active Level 3, `resolve_level3_arena` payload no longer emits legacy aliases (`enemy_profile`, `damage_mod`, `damage_chance`, `took_damage`); runtime flow consumes canonical ritual keys (`risk_profile`, `pressure_mod`, `failure_chance`, `condemnation_flag`, `outcome_tier`, `outcome_reason`) plus flow keys (`won`, `notes`).
- In active Level 3, RunManager flow consumes `condemnation_flag` as authoritative adverse/condanna signal; legacy `took_damage` alias is non-authoritative and must not drive flow branches.
- In active Level 3 loss ingestion, RunManager consumes canonical consequence keys `corruption_gain` and `end_reason`; legacy combat/action aliases (`hp_loss`, `provoke_failed`, `double_or_die_failed`) are removed from active Level 3 consequence contract.
- In active Level 3 run save payload, `run.level3_schema = 2` marks the hard-sealed canonical loss contract boundary.
- Continue-load is strict-sealed: payloads missing `run.level3_schema` or with `run.level3_schema != 2` are rejected without migration, run save is cleared, and flow returns to `MAIN_MENU` via RunManager phase setter.
- Serialized `run_state.scars` must be canonical `Array[Dictionary]`; legacy scalar scar forms are rejected and trigger the same clear-to-menu gate.
- Logging internals: delegated to `FlowLogger`.

## Flow Observability Stack

### FlowLogger

- `RefCounted` helper dedicated to run-flow observability.
- Multi-level logging support for flow diagnostics.
- In-memory ring buffer tail (bounded size) for recent events.
- Structured logging entry points:
  - `log_phase(...)`
  - `log_request(...)`
  - `log_ui(...)`
- `dump_last(...)` support for targeted tail inspection.

### SmokeDriver

- `RefCounted` helper at `res://scripts/systems/run/smoke_driver.gd` dedicated to smoke scenario decisions/flags.
- Consumes environment inputs and phase snapshots only.
- Must not call `get_tree()` and must not emit `GameEvents`.
- `RunManager` remains the sole smoke flow authority for timer node ownership, quit gate, and event emission.
- Runtime smoke validation entrypoint: `scripts/ci/run_headless_smoke.py` (scenarios: `BET_PRESENT`, `FULL_RUN`, `ROUTE_CASHOUT`, `ROUTE_DOUBLE`, `ROUTE_CONDANNA`, `ROUTE_REGISTER_FINAL`).
- CI runtime smoke workflow: `.github/workflows/godot_smoke_runtime.yml` bundles the four route scenarios in one lean runner; the manual `full` profile also runs the two historical scenarios. Every profile fails on missing milestones or disallowed warnings/errors.

### Watchdog

- `RefCounted` helper at `res://scripts/systems/run/flow_watchdog.gd` encapsulates watchdog diagnostics logic (stall hint + snapshot string composition).
- `RunManager` remains the sole authority for timing source (`Time.get_ticks_msec()`), phase gating, and watchdog enable/disable lifecycle.
- Tracks activity markers generated during flow progression.
- Single-shot stall detection for dead-flow diagnosis.
- Snapshot capture via `_flow_snapshot()`.
- No automatic gameplay state mutation when watchdog signals are emitted.

### FlowDiagnostics

- `RefCounted` helper at `res://scripts/systems/run/flow_diagnostics.gd` encapsulates diagnostics formatting/composition for fail-fast runtime errors and flow-watchdog messages.
- Helper is pure formatting: no phase mutation, no `GameEvents` emission, no scene-tree access.
- Runtime/UI debug overlay wiring has been removed; diagnostics remain internal and non-player-facing.

### FinaleBuilder

- `RefCounted` helper at `res://scripts/systems/run/finale_builder.gd` encapsulates finale payload construction/report text composition from read-only inputs.
- `RunManager` remains the sole authority for finale timing, ending selection, phase/end-flow decisions, and `GameEvents.run_finale_selected` emission.
- Helper must remain pure: no `GameEvents` emission, no scene-tree access, no `RunState` mutation.

### BettingPolicy

- `RefCounted` helper at `res://scripts/systems/run/betting_policy.gd` encapsulates deterministic betting contract computations.
- Scope includes weighted offer selection, registry-precedent weight policy, and audience/cashout reward text dictionary building used by push-luck payload assembly.
- `RunManager` remains sole authority for: phase transitions (`_set_phase(...)`), deciding when bet UI opens/commits, all `GameEvents` emissions, and all `RunState` mutation application.
- Helper invariants: no `GameEvents` emission, no scene-tree access, no direct `RunState` mutation.

### BettingPayloadFactory

- `RefCounted` helper at `res://scripts/systems/run/betting_payload_factory.gd` encapsulates deterministic UI payload dictionary assembly for bet offer and push-your-luck payloads.
- Accepts only explicit primitive/dictionary inputs and returns dictionaries with no side effects.
- `RunManager` remains sole authority for payload emission timing, phase gating, `GameEvents` emission, and `RunState` mutation.
- Helper invariants: no `GameEvents` emission, no `_set_phase(...)`, no scene-tree access.
- Payload stability rule: helper output schema is fixed and keys are always emitted with explicit defaults (no optional/missing output keys for declared payload contracts).

### RunEndPayloadBuilder

- `RefCounted` helper at `res://scripts/systems/run/run_end_payload_builder.gd` encapsulates end-run summary payload assembly (run summary dictionary projection from `RunState` + finale snapshot).
- `RunManager` remains sole authority for finale selection, terminal phase gating, and `GameEvents` terminal emissions (`run_finale_selected`, `run_ended`, `run_failed`).
- END_RUN is not always terminal: it becomes terminal only when finale payload meta sets `register_final=true`.
- In END_RUN terminal mode, RunManager emits meta contract keys `register_message`, `register_final`, `register_ending_key`, `next_bet_enabled=false`, emits `GameEvents.meta_progress_unlocked(register_ending_key)` exactly once per run, and triggers achievements unlock via existing Condanne/SaveManager mapping keyed by `register_ending_key` (single emission, idempotent per run).
- Helper invariants: no scene-tree access, no `GameEvents` emission, no phase transitions.

### RequestRouter

- `RefCounted` helper at `res://scripts/systems/run/request_router.gd` executes shared guarded request-routing boilerplate (`guard current phase -> handler request classification -> mutation-plan apply`).
- `RunManager` injects guard/handler/apply callables and remains sole authority for phase transitions, `RunState` mutation authority, and all `GameEvents` emissions.
- Helper invariants: no scene-tree access, no direct `GameEvents` emission, no independent flow decisions.

### RunFlowMutationRegistry

- `RefCounted` helper at `res://scripts/systems/run/run_flow_mutation_registry.gd` owns mutation-name -> mutation-handler callable dispatch for `APPLY_STATE_MUTATION` plan steps.
- `RunManager` registers authorized mutation handler callables and remains sole authority for concrete `RunState` mutation side effects and flow orchestration.
- Helper invariants: no scene-tree access, no `GameEvents` emission, no independent flow decisions.

### RunFlowEventRouter

- `RefCounted` helper at `res://scripts/systems/run/run_flow_event_router.gd` owns mutation/event-name -> emitter callable dispatch for flow-plan event intents.
- `RunManager` registers authorized emitter callables and remains sole authority over `GameEvents` emission ownership.
- Helper invariants: no scene-tree access, no direct `GameEvents` authority, fail-fast (`push_error`) on unknown event names.

### RunFlowExecutor

- `RefCounted` helper at `res://scripts/systems/run/run_flow_executor.gd` executes mutation-plan step dispatch (`LOG`, `AUTOSAVE`, `SET_PHASE`, `EMIT_EVENT`, `APPLY_STATE_MUTATION`, `END_RUN`) from `PhaseResult` contracts.
- `RunManager` injects a typed hook bundle (`res://scripts/systems/run/run_flow_executor_hooks.gd`) plus `RunFlowEventRouter` and `RunFlowMutationRegistry` into `RunFlowExecutor` and remains sole authority for phase transitions (`_set_phase(...)`), `RunState` mutation application decisions, and `GameEvents` emission side effects.
- Helper invariants: no scene-tree access, no direct `GameEvents` ownership, no independent phase progression decisions.

### Phase Handlers (pilot RUN_INIT + BET_PRESENT payload-only)

- `RunPhaseHandlerBase` (`res://scripts/systems/run/phase_handlers/run_phase_handler_base.gd`) defines a `RefCounted` phase-helper contract for local UI payload dictionary assembly only.
- `PhaseRunInitHandler` (`res://scripts/systems/run/phase_handlers/phase_run_init_handler.gd`) builds RUN_INIT UI payload metadata.
- RUN_INIT is a view-only presentation phase: there is no canonical dedicated request that advances RUN_INIT -> BET_PRESENT; interactive progression requests remain in BET_PRESENT or other existing request paths.
- `PhaseBetPresentHandler` (`res://scripts/systems/run/phase_handlers/phase_bet_present_handler.gd`) builds BET_PRESENT UI payload metadata.
- `PhaseIntermediateChoiceHandler` (`res://scripts/systems/run/phase_handlers/phase_intermediate_choice_handler.gd`) builds INTERMEDIATE_CHOICE UI payload metadata.
- `PhasePushYourLuckHandler` (`res://scripts/systems/run/phase_handlers/phase_push_your_luck_handler.gd`) builds PUSH_YOUR_LUCK UI payload metadata.
- No dedicated `PhaseResolutionHandler` is active in current runtime; resolve ritual UI is event-driven from RunManager.
- `PhaseGameOverHandler` (`res://scripts/systems/run/phase_handlers/phase_game_over_handler.gd`) builds GAME_OVER/finale payload input metadata consumed by RunManager finale emission.
- `PhaseResult` (`res://scripts/systems/run/phase_handlers/phase_result.gd`) is the standardized non-authoritative handler return contract (`handled`, `action`, optional payload/event intent metadata) interpreted by RunManager.
- `PhasePushYourLuckHandler.handle_request(...)` currently supports delegated intent classification for `request_pyl_cashout` and `request_pyl_double`; RunManager remains responsible for executing state mutation, event emission, and phase/end-run sequencing.
- `PhaseIntermediateChoiceHandler.handle_request(...)` currently supports delegated intent classification for `request_mid_choice_select`; RunManager remains responsible for applying gesture selection state mutation/autosave/phase progression.
- `request_place_bet` and `request_intro_select_bet` both call RunManager's `select_bet` directly. It guards BET_PRESENT once, checks the waiting/live gates and membership in the current offer, then commits through the existing pact operation. The intro request preserves its active-runtime confirmation semantics; it is not a preview-only selection.
- `PhaseBetPresentHandler.handle_request(...)` retains only `request_intro_confirm`; the unused BETP_PLACE_BET and INTRO_SELECT_BET mutation adapters are removed. Other phase handlers and the shared executor/router keep their existing roles.
- `_open_level3_bet_ui` prepares the complete offer (including stake gain and seal conditions), request gates and state before entering BET_PRESENT. It is the only publisher of `bet_ui_opened`, once per opening, including same-phase reopen and BET_OFFER Continue. `_enter_bet_present` records the phase marker without emitting an intermediate offer.
- `betting_opened` and `bet_opened` remain public lifecycle events. They do not independently open a Registry view; the UI opens from the prepared `bet_ui_opened` payload. Save names, timing and schema remain unchanged.
- `PhaseMainMenuHandler.handle_request(...)` currently supports delegated intent classification for `request_new_run`, `request_continue_run`, and `request_show_main_menu`; RunManager remains responsible for run reset/continue/menu-return authority, phase progression, and event emission ordering.
- `RunManager` resolves request handlers via an internal phase-handler map (`RunPhase` -> handler) and `_dispatch_phase_request(...)`; routing stays non-authoritative and includes a MAIN_MENU-handler fallback for menu-intent requests (`request_new_run`, `request_continue_run`, `request_show_main_menu`) when current-phase handler does not classify them.
- For phase payload handlers requiring runtime values outside `RunState` (for example `coins`), `RunManager` passes explicit primitive inputs into `build_ui_payload(...)`; handlers remain non-authoritative and do not read scene tree or mutate flow.
- Handlers are non-authoritative helpers only: no `GameEvents` emission, no `_set_phase(...)`, no scene-tree access, and no independent flow transitions.
- `RunManager` remains the sole authority for phase transitions, all `GameEvents` emissions, request dispatch, and final flow outcomes.

### RunStateKernel

- `RefCounted` helper at `res://scripts/systems/run/runstate_kernel.gd` encapsulates deterministic RunState mutation kernel operations (math/clamps/invariants/history appends plus pure scar state upsert/reset/recompute).
- Helper must remain pure: no `GameEvents` emission, no `_set_phase(...)`, no scene-tree access.
- `RunManager` remains sole authority for mutation timing, flow branching, phase transitions, and all `GameEvents` emissions.

### ScarPolicy

- `RefCounted` helper at `res://scripts/systems/run/scar_policy.gd` encapsulates deterministic scar eligibility/selection decision logic from read-only snapshots.
- Helper must remain pure: no `RunState` mutation, no `GameEvents` emission, no `_set_phase(...)`, no scene-tree access.
- `RunManager` remains sole authority for trigger sequencing (`_try_register_*` / `_try_apply_*`), scar application via kernel, phase control, and event emission.

### Removed Debug Overlay

- Removed from live UI.
- Flow inspection remains in internal diagnostics, CI smoke logs, and fail-fast error messages only.
- No player-facing debug overlay, debug hotkey, manual seed control, or skip-control surface is active.

## Phase Contract

- `request_ritual_advance(kind)` is an optional UI intent (`kind` = `pact` / `resolve`) consumed by RunManager to shorten ritual wait loops; RunManager remains sole authority for close timing and phase progression.

The phase contract is explicit and mandatory:

- RunPhase identity source of truth is `res://scripts/contracts/run_phase_contract.gd`.
- Consumer mirrors (for example `RunManager` local typed enum) must reference `RunPhaseContract` constants and must not redefine numeric ids.
- UI render consumers should reference `RunPhaseContract` constants directly; local `RUN_PHASE_*` alias constants are forbidden unless explicitly marked compatibility-only.
- Runtime/UI/tools diagnostics must resolve phase names via `RunPhaseContract.get_phase_name(...)`; consumer-local phase-name maps/stringification are non-authoritative and forbidden.
- UI lifecycle consumption is reactive-only: `ui_root.gd` keeps a single primary handler for `run_started` and `run_failed` each; duplicate auxiliary handlers for the same signal are contract drift.
- UI payload rendering uses one authoritative entrypoint (`apply_run_ui_payload(...)`); local wrapper aliases are non-authoritative.
- Standard `GameEvents` runtime->UI wiring in `ui_root.gd` must use declarative spec tables and one guarded connect helper; avoid repeated per-signal inline connect branches in `_ready()`.
- UI outbound `request_*` intent emissions must route through one guarded helper (`_emit_game_event_signal_if_available(...)`) rather than scattered `has_signal + direct emit` branches.
- UI modal telemetry (`modal_opened` / `modal_closed`) must route through `_emit_modal_telemetry(...)` to keep instrumentation deterministic and non-duplicated.
- `_set_phase()` is the **only** method allowed to mutate `RunPhase`.
- Legacy `set_phase(...)` wrapper is non-authoritative and fail-fast: it logs + errors and must never mutate `RunPhase`.
- Boot must enter `MAIN_MENU` via `_set_phase(...)` before any `request_new_run` handling.
- Any gameplay enable/disable gate phase must be stored in a separate non-authoritative runtime variable and must not mutate `RunPhase` directly.
- Every `_enter_*()` must trigger exactly one UI render.
- Every request handler must, in order:
  1. guard current phase validity,
  2. mutate `RunState`,
  3. call `_set_phase(next)`.

Canonical Level 3 post-bet sequence (active flow authority):
1. `BET_COMMITTED` emits `pact_sealed_opened/closed` ritual.
2. On `pact_sealed_closed`, `RunManager` opens `INTERMEDIATE_CHOICE` directly.
3. `INTERMEDIATE_CHOICE` accepts gesture request and starts the resolve ritual overlay (`resolve_ritual_opened/closed`).
4. After ritual close, RunManager resolves arena outcome and opens `PUSH_YOUR_LUCK`.
5. `POST_BET_MESSAGES` is legacy/unreachable in active Level 3 flow and must not gate `INTERMEDIATE_CHOICE`; enum slot value `14` remains reserved (`POST_BET_MESSAGES`) while active gesture phase is `INTERMEDIATE_CHOICE=15` for UI contract alignment.
6. `POST_BET_MESSAGES` must not appear in live UI phase maps or active phase-driven runtime consumer routing (request guards/handlers/audio routing); any retained mention is compatibility-only residue.
7. Active Level 3 flow must not depend on `arena_message_queue_completed` callback or fallback timer paths for post-bet progression.

## Module boundaries

- `res://scripts/systems/run/*` = pure-ish run systems.
  - Operate on passed state/data.
  - No `get_tree()` traversal.
  - No direct `GameEvents` emission.
- `res://scripts/content/*` = catalogs / lookup content.
  - Data lookup only.
  - No flow decisions.
  - Bet definitions (IDs + UI copy metadata) are centralized in `res://scripts/content/bet_catalog.gd` and must not be duplicated in RunManager, UI, or outcome systems.
- Active Level 3 BET_PRESENT offers come from the current BetCatalog identities and RunManager eligibility filters through BettingPolicy. The Registry displays the first two offered pages; it does not hardcode two legacy behavior IDs.
- `res://scripts/ui/run_ui_payload.gd` = UI projection contract.
  - `RunManager` builds payloads.
  - UI consumes payloads reactively.
- `SaveSystem` (`res://scripts/systems/run/save_system.gd`)
  - serializes/deserializes `RunState` and performs low-level persistence read/write.
  - no phase orchestration, no `GameEvents` emission, and no UI authority.
- `SaveContinueBoundary` (`res://scripts/systems/run/save_continue_boundary.gd`)
  - builds Level 3 save payloads, validates continue payload seal/boundary, and applies pure payload-to-state mapping before RunManager orchestration/routing.
  - owns boundary-only normalization of legacy `run_save_flow_step` values to canonical live values.
  - no phase orchestration, no scene-tree access, and no `GameEvents` emission.

## Event rules (GameEvents)

- `request_*` events are **inputs** (intent from UI/external triggers).
- Outcome/global events are emitted only by `RunManager` after state transitions.
- Systems do not publish global events directly.
- `INFRA_FAILURE` is treated as infrastructure termination: emit `run_ended` but do not emit `run_failed`.

## Dependency direction (allowed)

- `RunManager` → `RunState`
- `RunManager` → `scripts/systems/run/*`
- `RunManager` → `scripts/content/*`
- `RunManager` → `RunUiPayload` → UI render scripts
- `RunManager` ↔ `GameEvents` (request in, outcome out)
- `RunManager` → `SaveSystem` (`RunState` persistence)

Forbidden direction examples:

- UI → phase mutation
- systems/run/* → `GameEvents.emit_*`
- systems/run/* → scene-tree authority (`get_tree`) for flow control
- catalogs → gameplay mutation

## Where to add things

- **New gameplay rule:** add/update a run system under `scripts/systems/run/*`, then integrate in `RunManager`.
- **New content (bets/scars/outcomes data):** add/update catalogs under `scripts/content/*` (for example `scar_catalog.gd`, `bet_catalog.gd`).
- **New UI presentation:** extend `RunUiPayload` and update UI render scripts; keep decisions in `RunManager`.

## Recipe: add a new phase

1. Add id/name in `res://scripts/contracts/run_phase_contract.gd` (authoritative source of truth).
2. Update the `RunManager` `RunPhase` typed mirror to reference the new contract constant.
3. Implement matching `_enter_*` in `RunManager`.
4. Build/update `RunUiPayload` for that phase.
5. Add UI render handling for the new payload/phase.
6. Add `request_*` handler(s) in `RunManager`.
7. Hook outcome + catalog usage if the phase needs new data/effects.

## SOURCE: legacy:runtime_architecture_split

# Runtime Architecture Split (Phase 3)

**Status:** SUPPORTING  
**Scope:** High-level split between canonical runtime and legacy/non-runtime code surfaces.  
**Legacy source lineage:** legacy:run_architecture_ledger, docs/support/repo_map.md  
**Last updated:** 2026-02-11  
**Notes:** Overlaps with: docs/support/repo_map.md.

## Overlap
- Overlaps with: docs/support/repo_map.md.

## Runtime L3 (active path)

Runtime L3 includes the active boot and orchestration path used by the game flow:

- `res://scenes/Main.tscn`
- `res://scripts/systems/run_manager.gd` (single RunManager)
- `res://scripts/systems/game_events.gd` (Autoload event bus)
- Active UI scenes/scripts under `res://scenes/ui/` and `res://scripts/ui/`
- L3 visual core kept in active path:
  - `res://scripts/scenes/arena/arena.gd`
  - Legacy avatar script removed in Level 3 ritual-board runtime

## Legacy runtime (non-L3, storico/rimosso)

`res://legacy-runtime/` is no longer present in the repository. Legacy gameplay assets were removed from active storage.

## Rule

References to `res://legacy-runtime/*` are prohibited in active runtime surfaces (including `res://scenes/Main.tscn` and `res://scripts/systems/run_manager.gd`).

Any reintroduction of legacy artifacts must be documented in canon before wiring and must not create parallel flow authority.

## SOURCE: legacy:flow_wiring_contract

# Flow Wiring Contract (Level 3)

**Status:** CANON  
**Scope:** Official runtime wiring contract for flow events, ownership boundaries, and phase transitions.  
**Legacy source lineage:** legacy:run_architecture_ledger, legacy:CODEX_GOLDEN_CHECKLIST  
**Last updated:** 2026-02-11  
**Notes:** Overlaps with: legacy:FLOW_OFFICIAL_EA, legacy:game_flow_v2.

## Overlap
- Overlaps with: legacy:FLOW_OFFICIAL_EA, legacy:game_flow_v2.

This document is a repo-only wiring contract for debugging the Level 3 flow without Godot.
It records the expected UI paths, required GameEvents signals, and connection points that
RunManager depends on.

## UI Root

* **Expected path:** `UI` under the current scene (`res://scenes/Main.tscn`).
* **Fallback path:** `/root/Main/UI`.
* **Resolution in RunManager:** `_refresh_sanity_ui_root()` stores the resolved node in `_sanity_ui_root`.

## Critical UI Panels (Level 3 flow)

These panels must exist and must not be freed while a run is active.

| Panel | Expected path | Scene | Notes |
| --- | --- | --- | --- |
| Bet UI panel | `Modals/BetModal` | `res://scenes/UI.tscn` | **must exist** / **must not be freed** |
| Pact sealed panel | `Modals/PactSealedModal` | `res://scenes/UI.tscn` | **must exist** / **must not be freed** |
| Resolve ritual panel | `Modals/ResolveRitualModal` | `res://scenes/UI.tscn` | **must exist** / **must not be freed** |
| Ending panel | `Modals/GameOverModal` | `res://scenes/UI.tscn` | **must exist** / **must not be freed** |

## GameEvents Signals (required for Level 3 flow)

> If a signal’s emitter/listener cannot be proven from code, it is marked as:
> **UNKNOWN (needs editor validation)**.

| Signal | Emitted by | Listened by | Connection (file/func) |
| --- | --- | --- | --- |
| `request_new_run` | MainMenu UI | RunManager | `scripts/ui/main_menu.gd::_on_new_game_pressed` → `scripts/systems/run_manager.gd::_ready` |
| `request_continue_run` | MainMenu UI | RunManager | `scripts/ui/main_menu.gd::_on_continue_pressed` → `scripts/systems/run_manager.gd::_ready` |
| `continue_rejected` | RunManager | MainMenu UI | `scripts/systems/run_manager.gd::_reject_invalid_continue_payload` → `scripts/ui/main_menu.gd::_ready` |
| `request_place_bet` | UI Root | RunManager | `scripts/ui/ui_root.gd::_on_intro_bet_selected` → `scripts/systems/run_manager.gd::_ready` |
| `bet_ui_opened` | RunManager | UI Root | `scripts/systems/run_manager.gd::_open_level3_bet_ui` → `scripts/ui/ui_root.gd::_ready` |
| `bet_placed` | RunManager | UI Root, RunManager | `scripts/systems/run_manager.gd::select_bet` → `scripts/ui/ui_root.gd::_ready`, `scripts/systems/run_manager.gd::_ready` |
| `pact_sealed_opened` | RunManager | UI Root | `scripts/systems/run_manager.gd::_start_pact_sealed_ritual` → `scripts/ui/ui_root.gd::_ready` |
| `pact_sealed_closed` | RunManager | UI Root | `scripts/systems/run_manager.gd::_start_pact_sealed_ritual` → `scripts/ui/ui_root.gd::_ready` |
| `resolve_ritual_opened` | RunManager | UI Root | `scripts/systems/run_manager.gd::_start_resolve_ritual` → `scripts/ui/ui_root.gd::_ready` |
| `resolve_ritual_closed` | RunManager | UI Root | `scripts/systems/run_manager.gd::_start_resolve_ritual` → `scripts/ui/ui_root.gd::_ready` |
| `arena_started` | RunManager | UI Root | `scripts/systems/run_manager.gd::_resolve_ritual_outcome` → `scripts/ui/ui_root.gd::_ready` |
| `arena_completed` | RunManager | UNKNOWN (needs editor validation) | `scripts/systems/run_manager.gd::_resolve_ritual_outcome` |
| `request_mid_choice_select` | UI Root | RunManager | `scripts/ui/ui_root.gd::_on_phase_mid_choice_select` → `scripts/systems/run_manager.gd::_ready` |
| `push_luck_opened` | RunManager | UI Root | `scripts/systems/run_manager.gd::_open_push_luck_choice` → `scripts/ui/ui_root.gd::_ready` |
| `request_pyl_cashout` | UI Root | RunManager | `scripts/ui/ui_root.gd::_on_phase_push_luck_action` → `scripts/systems/run_manager.gd::_ready` |
| `request_pyl_double` | UI Root | RunManager | `scripts/ui/ui_root.gd::_on_phase_push_luck_action` → `scripts/systems/run_manager.gd::_ready` |
| `run_finale_selected` | RunManager | UI Root | `scripts/systems/run_manager.gd::_emit_run_finale` → `scripts/ui/ui_root.gd::_ready` |
| `run_failed` | RunManager | UI Root, Arena | `scripts/systems/run_manager.gd::_emit_run_failed` (gameplay failure reasons only; excludes `INFRA_FAILURE`) → `scripts/ui/ui_root.gd::_ready`, `scripts/scenes/arena/arena.gd::_ready` |
| `request_show_main_menu` | UI Root | MainMenu UI, RunManager (log-only) | `scripts/ui/ui_root.gd::_on_quit_pressed` → `scripts/ui/main_menu.gd::_ready`, `scripts/systems/run_manager.gd::_ready` |

## SOURCE: legacy:run_ui_phase_paths_and_names

# Run UI — Phase Paths and Node Names

This document lists the canonical run UI phase containers and their key node names after the phase-based rename.

Scene: `res://scenes/UI.tscn`

## UI root

- `UI_RunRoot`

## Phase containers

- `UI_RunRoot/Phase_INTRO`
- `UI_RunRoot/Phase_FIRST_REACTION`
- `UI_RunRoot/Phase_MID_CHOICE`
- `UI_RunRoot/Phase_PUSH_YOUR_LUCK`
- `UI_RunRoot/Phase_RESOLUTION`
- `UI_RunRoot/Phase_END_RUN`

## Key nodes by phase

### INTRO

- `UI_RunRoot/Phase_INTRO/Panel_INTRO`
- `UI_RunRoot/Phase_INTRO/Panel_INTRO/BetMargin/BetScroll/Box_INTRO/Lbl_INTRO_TITLE`
- `UI_RunRoot/Phase_INTRO/Panel_INTRO/BetMargin/BetScroll/Box_INTRO/Lbl_INTRO_SUBTITLE`
- `UI_RunRoot/Phase_INTRO/Panel_INTRO/BetMargin/BetScroll/Box_INTRO/Lbl_INTRO_HINT`
- `UI_RunRoot/Phase_INTRO/Panel_INTRO/BetMargin/BetScroll/Box_INTRO/StakeRow/Lbl_INTRO_BODY_STAKE`
- `UI_RunRoot/Phase_INTRO/Panel_INTRO/BetMargin/BetScroll/Box_INTRO/BetConfirmRow/Lbl_INTRO_FOOTER`
- `UI_RunRoot/Phase_INTRO/Panel_INTRO/BetMargin/BetScroll/Box_INTRO/BetButtons/Btn_INTRO_SELECT_WIN`
- `UI_RunRoot/Phase_INTRO/Panel_INTRO/BetMargin/BetScroll/Box_INTRO/BetButtons/Btn_INTRO_SELECT_NO_HIT`
- `UI_RunRoot/Phase_INTRO/Panel_INTRO/BetMargin/BetScroll/Box_INTRO/BetButtons/Btn_INTRO_SELECT_FAST`
- `UI_RunRoot/Phase_INTRO/Panel_INTRO/BetMargin/BetScroll/Box_INTRO/BetConfirmRow/Btn_INTRO_CONFIRM`

### FIRST_REACTION

- `UI_RunRoot/Phase_FIRST_REACTION/Panel_FIRST_REACTION`
- `UI_RunRoot/Phase_FIRST_REACTION/Panel_FIRST_REACTION/Box_FIRST_REACTION/Lbl_FIRST_REACTION_TITLE`
- `UI_RunRoot/Phase_FIRST_REACTION/Panel_FIRST_REACTION/Box_FIRST_REACTION/Lbl_FIRST_REACTION_BODY`

### MID_CHOICE

- `UI_RunRoot/Phase_MID_CHOICE/Panel_MID_CHOICE`
- `UI_RunRoot/Phase_MID_CHOICE/Panel_MID_CHOICE/Box_MID_CHOICE/Lbl_MID_CHOICE_TITLE`
- `UI_RunRoot/Phase_MID_CHOICE/Panel_MID_CHOICE/Box_MID_CHOICE/Box_MID_CHOICE_CHOICES/Btn_MID_CHOICE_SELECT_0`
- `UI_RunRoot/Phase_MID_CHOICE/Panel_MID_CHOICE/Box_MID_CHOICE/Box_MID_CHOICE_CHOICES/Btn_MID_CHOICE_SELECT_1`

### PUSH_YOUR_LUCK

- `UI_RunRoot/Phase_PUSH_YOUR_LUCK/Panel_PUSH_YOUR_LUCK`
- `UI_RunRoot/Phase_PUSH_YOUR_LUCK/Panel_PUSH_YOUR_LUCK/Box_PUSH_YOUR_LUCK/Lbl_PUSH_YOUR_LUCK_TITLE`
- `UI_RunRoot/Phase_PUSH_YOUR_LUCK/Panel_PUSH_YOUR_LUCK/Box_PUSH_YOUR_LUCK/Lbl_PUSH_YOUR_LUCK_BODY`
- `UI_RunRoot/Phase_PUSH_YOUR_LUCK/Panel_PUSH_YOUR_LUCK/Box_PUSH_YOUR_LUCK/Lbl_PUSH_YOUR_LUCK_SUBTITLE`
- `UI_RunRoot/Phase_PUSH_YOUR_LUCK/Panel_PUSH_YOUR_LUCK/Box_PUSH_YOUR_LUCK/Lbl_PUSH_YOUR_LUCK_HINT`
- `UI_RunRoot/Phase_PUSH_YOUR_LUCK/Panel_PUSH_YOUR_LUCK/Box_PUSH_YOUR_LUCK/Lbl_PUSH_YOUR_LUCK_FOOTER`
- `UI_RunRoot/Phase_PUSH_YOUR_LUCK/Panel_PUSH_YOUR_LUCK/Box_PUSH_YOUR_LUCK/Box_PUSH_YOUR_LUCK_CHOICES/Box_PUSH_YOUR_LUCK_CHOICE_0/Btn_PUSH_YOUR_LUCK_CASHOUT`
- `UI_RunRoot/Phase_PUSH_YOUR_LUCK/Panel_PUSH_YOUR_LUCK/Box_PUSH_YOUR_LUCK/Box_PUSH_YOUR_LUCK_CHOICES/Box_PUSH_YOUR_LUCK_CHOICE_0/Lbl_PUSH_YOUR_LUCK_CHOICE_0`
- `UI_RunRoot/Phase_PUSH_YOUR_LUCK/Panel_PUSH_YOUR_LUCK/Box_PUSH_YOUR_LUCK/Box_PUSH_YOUR_LUCK_CHOICES/Box_PUSH_YOUR_LUCK_CHOICE_1/Btn_PUSH_YOUR_LUCK_CONDANNA`
- `UI_RunRoot/Phase_PUSH_YOUR_LUCK/Panel_PUSH_YOUR_LUCK/Box_PUSH_YOUR_LUCK/Box_PUSH_YOUR_LUCK_CHOICES/Box_PUSH_YOUR_LUCK_CHOICE_1/Lbl_PUSH_YOUR_LUCK_CHOICE_1`
- `UI_RunRoot/Phase_PUSH_YOUR_LUCK/Panel_PUSH_YOUR_LUCK/Box_PUSH_YOUR_LUCK/Box_PUSH_YOUR_LUCK_CHOICES/Box_PUSH_YOUR_LUCK_CHOICE_2/Btn_PUSH_YOUR_LUCK_DOUBLE`
- `UI_RunRoot/Phase_PUSH_YOUR_LUCK/Panel_PUSH_YOUR_LUCK/Box_PUSH_YOUR_LUCK/Box_PUSH_YOUR_LUCK_CHOICES/Box_PUSH_YOUR_LUCK_CHOICE_2/Lbl_PUSH_YOUR_LUCK_FOOTER_CHOICE`

### RESOLVE_RITUAL_OVERLAY_CONTAINER (Phase_RESOLUTION)

- `UI_RunRoot/Phase_RESOLUTION/Panel_RESOLUTION`
- `UI_RunRoot/Phase_RESOLUTION/Panel_RESOLUTION/Box_RESOLUTION/Lbl_RESOLUTION_TITLE`
- `UI_RunRoot/Phase_RESOLUTION/Panel_RESOLUTION/Box_RESOLUTION/Lbl_RESOLUTION_BODY`

### END_RUN

- `UI_RunRoot/Phase_END_RUN/Panel_END_RUN`
- `UI_RunRoot/Phase_END_RUN/Panel_END_RUN/Box_END_RUN/Lbl_END_RUN_TITLE`
- `UI_RunRoot/Phase_END_RUN/Panel_END_RUN/Box_END_RUN/Lbl_END_RUN_SUBTITLE`
- `UI_RunRoot/Phase_END_RUN/Panel_END_RUN/Box_END_RUN/Lbl_END_RUN_BODY`
- `UI_RunRoot/Phase_END_RUN/Panel_END_RUN/Box_END_RUN/Lbl_END_RUN_HINT`
- `UI_RunRoot/Phase_END_RUN/Panel_END_RUN/Box_END_RUN/Box_END_RUN_DETAILS/Box_END_RUN_PACTS/Lbl_END_RUN_PACTS_TITLEPanel/Lbl_END_RUN_PACTS_TITLE`
- `UI_RunRoot/Phase_END_RUN/Panel_END_RUN/Box_END_RUN/Box_END_RUN_DETAILS/Box_END_RUN_PACTS/Lbl_END_RUN_PACTS_BODYPanel/Lbl_END_RUN_PACTS_BODY`
- `UI_RunRoot/Phase_END_RUN/Panel_END_RUN/Box_END_RUN/Box_END_RUN_DETAILS/Box_END_RUN_CONDANNE/Lbl_END_RUN_CONDANNE_TITLEPanel/Lbl_END_RUN_CONDANNE_TITLE`
- `UI_RunRoot/Phase_END_RUN/Panel_END_RUN/Box_END_RUN/Box_END_RUN_DETAILS/Box_END_RUN_CONDANNE/Lbl_END_RUN_CONDANNE_BODYPanel/Lbl_END_RUN_CONDANNE_BODY`
- `UI_RunRoot/Phase_END_RUN/Panel_END_RUN/Box_END_RUN/Box_END_RUN_DETAILS/Box_END_RUN_CROWD/Lbl_END_RUN_CROWD_TITLE`
- `UI_RunRoot/Phase_END_RUN/Panel_END_RUN/Box_END_RUN/Box_END_RUN_DETAILS/Box_END_RUN_CROWD/Lbl_END_RUN_CROWD_BODY`
- `UI_RunRoot/Phase_END_RUN/Panel_END_RUN/Box_END_RUN/Box_END_RUN_SCROLL/Box_END_RUN_MARGIN/Lbl_END_RUN_FOOTER`
- `UI_RunRoot/Phase_END_RUN/Panel_END_RUN/Box_END_RUN/EndRunRouteTabs/Btn_END_RUN_RESTART`
- `UI_RunRoot/Phase_END_RUN/Panel_END_RUN/Box_END_RUN/EndRunRouteTabs/Btn_END_RUN_NEXT_BET`
- `UI_RunRoot/Phase_END_RUN/Panel_END_RUN/Box_END_RUN/EndRunRouteTabs/Btn_END_RUN_QUIT`

## Script mapping references

- `scripts/ui/ui_root.gd`
  - onready path bindings for renamed nodes
  - phase map (`_phase_node_map`) and `show_phase(phase: int)`
- `scripts/systems/run_manager.gd`
  - sanity checks and `_ensure_flow_panel(...)` paths updated to `UI_RunRoot/Phase_*`
# Level 3 — Resolution Phase Contract Clarification

## Mainline vs Alternate Path

In Level 3, the canonical “mainline” run progression is:

INTRO -> FIRST_REACTION -> INTERMEDIATE_CHOICE (MID_CHOICE UI) -> PUSH_YOUR_LUCK -> END_RUN

The user-facing “resolution moment” between MID_CHOICE and PUSH_YOUR_LUCK is implemented as a
**resolve-ritual overlay** (event-driven), not as a dedicated mainline RunPhase step.


## Resolve Ritual Overlay (Mainline)

After MID_CHOICE selection, RunManager starts the resolve ritual sequence and emits:

- resolve_ritual_opened (with payload for the overlay)
- resolve_ritual_closed (after the timed sequence)

This overlay is presented via UI event/queue payload (kind/title/subtitle or ritual payload),
and it does not require entering RunPhase.RESOLUTION as a mainline phase.


## RunPhase.RESOLUTION (Compatibility Residue, Non-Mainline)

RunPhase.RESOLUTION remains only as compatibility residue (enum slot + legacy save normalization
at continue/load boundary) and is **not part of the current Level 3 mainline** progression.

Guardrail:

- Do not assume RunPhase.RESOLUTION is entered in the mainline.
- Do not gate PUSH_YOUR_LUCK on “having been in RunPhase.RESOLUTION”.
- Any future change that reactivates RESOLUTION as a runtime-entered phase must update this canon section
  and the corresponding UI boundary rules.


## run_save_flow_step Contract (Strict Live Set)

Canonical live values are centralized in:
`res://scripts/contracts/run_save_flow_step_contract.gd`

Live runtime must carry only:

- `BET_SIGNED`
- `INTERMEDIATE_CHOICE`
- `PUSH_LUCK`
- `BET_OFFER`

Boundary-only legacy accepted values (load/continue normalization only):

- `RESOLUTION`
- `RUN_FLOW_RESOLUTION`
- `PHASE_RESOLUTION`
- `POST_BET_MESSAGES`
- `RUN_FLOW_POST_BET_MESSAGES`
- `PHASE_POST_BET_MESSAGES`
- `"14"`
- `"18"`

Normalization policy:

- Legacy values above -> `INTERMEDIATE_CHOICE`.
- Legacy non-mainline phase ids in saved boundary fields are normalized at continue/load boundary:
  - `run.phase`/`run_state.phase` = `14` (`POST_BET_MESSAGES`) -> `INTERMEDIATE_CHOICE`
  - `run.phase`/`run_state.phase` = `18` (`RESOLUTION`) -> `INTERMEDIATE_CHOICE`
- Empty step or step requiring missing bet id -> deterministic fallback `BET_OFFER`.
- Unknown non-mappable values -> hard reject continue payload (`invalid_run_save_flow_step:*`).





## Registry meta-state persistence

- Profile-level autosave stores hidden registry drift keys under `meta`:
  - `registry_pressure` (float)
  - `registry_era` (int)
- RunManager remains sole authority for mutating these values on run closure.
- Compatibility rule: if keys are missing in existing profiles, runtime defaults are applied (`0.0`, `0`) and persisted on next profile save.
- Migration clamp rule for compatibility: `registry_era` is bounded to `0..4` (legacy values >=5 cap to 4).
- No new phase routing, no new GameEvents contract, no UI authority changes.

## Finite campaign closure and terminal guard (September 2026)

RunManager alone samples completed histories, commits evolution once and
chooses Silence at the existing closure boundary. `registry_evolution.gd`
is a pure RefCounted helper, never a manager or event/persistence owner.
SaveManager writes profile v5. Ending identity selection is separate from
report construction; signature evaluation does not mutate resources or odds.
REGISTRY_SILENCE/REGISTRY_ABSENCE reuse GameEvents.run_ended with
`{classified_terminal: false, terminal: bool, registry_status: String}`.
`registry_status` is a localization key chosen by RunManager for the
Silence surface (empty for Absence); it never names or numbers an Era. These closures emit no
run_failed, run_finale_selected, closing annotation or closing unlock.
The reactive terminal view cannot advance eras. Era 4 rejects new/continued
runs, survives restart and does not instantiate RegisterState. No UI reset,
extra era or hidden cycle exists. Settings apply settings only: input setup
belongs to _ready, and settings must never defer another _boot.

## Signed pact resume correction - 2026-09-08

When resuming the BET_SIGNED checkpoint, RunManager restores BET_COMMITTED
before opening the sealed-pact ritual. The existing pact-advance request
accepts only this phase. Restoring the view while leaving MAIN_MENU active
would ignore the player's action until the ritual timeout. Checkpoint names,
payload shape and authority remain unchanged. The AV integration regression
resumes via the menu and advances through the actual pact button.

## Campaign closure and checkpoints - 2026-09-12

The first offered pair writes BET_OFFER. Entering the public gesture writes
INTERMEDIATE_CHOICE before the choice; resume therefore does not replay the
acknowledged pact. Existing checkpoint identities and phase authority are unchanged.
The optional scar_rng_state field is now written as a decimal string to
preserve its 64 bits through JSON; the reader also accepts legacy numbers.
Envelope versions and runtime int64 semantics are unchanged.
RunManager snapshots the ending identity from completed evidence before
closure acknowledgments add archival unlocks. Evolution and the dossier use
that same identity. The local closure cache is reset on new run and load;
it is not a new save field. Silence still emits no classificatory payload.
Terminal presentation is reactive and cannot restart classification; reboot
restores the final black surface directly, with credits and exit utilities.

Loss consequences and arena modifiers use the existing ScarCatalog identities
(`CRACKED_BONES`, `OPEN_WOUND`, `DEBT_BRAND`, `SHAME_MARK`, `RUSTED_ARMOR`,
`ONE_EYE`). The obsolete `SCAR_` value prefix prevented consequence insertion
and matching active modifiers. Removing that prefix restores the declared
costs; coefficients, catalog definitions and save identities do not change.

Character dialogue is a pure RunManager query through RunManagerUiPort.
Selection uses the saved run seed modulo the context pool size plus arena index; the existing
environmental progress selects concise variants from progress 2.0 onward.
It consumes no RNG, changes no state and adds no save field. Terminal state
and active Silence suppress all exchanges. Only presentation consumers use it.

## Illustrated campaign dialogue - 2026-09-12

RunManager.get_campaign_dialogue supplies an immutable presentation payload
only at arena 1 / BET_PRESENT, after the existing BET_OFFER checkpoint.
The eligible id is entry at era 0 with zero completed samples, middle from
era 2, departure from era 3. Later stages take precedence. Already seen
scenes, active Silence and era 4 yield no payload. No RNG or outcome changes.
Before departure, due empty-seat tales and already-earned bando tales take
precedence in catalog order; after departure, earlier tales do not replay.
OpeningPrologue reacts after run_started or a successful Continue; no new
phase is introduced. request_dismiss_campaign_dialogue(id) reaches RunManager,
which validates the eligible id and persists acknowledgment through SaveManager.
Menu interruption is not acknowledgment; Continue reopens an unfinished scene
from its beginning. Completed or skipped scenes do not repeat.
The terminal departure after Absence remains six seconds of unclassified
environment, black and heartbeat; the dialogue belongs to the final stretch
before that boundary, not to terminal state.

Dettaglio e prove: `docs/support/illustrated_dialogues_2026-09-12.md`.

## Loop rivisto - 2026-10-06

Fasi, segnali e checkpoint non cambiano. RunManager resta l'unica autorita':

- `RunState` salva `stake_glory`, `risky_decisions` e `safe_decisions`; i save
  precedenti li leggono a zero.
- `level3_target_arenas` vale `PERCORSO_MAX_ARENAS` (7) e la quietanza non ha
  piu' una soglia minima d'arena. Le run salvate prima mantengono il loro valore.
- Dopo il primo percorso concluso con almeno un responso, RunManager scrive
  `settings.rite_learned` nel profilo e da allora apre la tavoletta del patto con
  l'avanzamento gia' richiesto: `pact_sealed_closed` arriva dopo
  `PACT_SEALED_SECONDS` senza input. La UI nasconde `Btn_FIRST_REACTION_NEXT`; `request_ritual_advance` resta il
  solo canale verso RunManager.
- Arena attiva (ottobre 2026): durante il rito di giudizio
  `request_ritual_advance("strike")` chiede un colpo e RunManager risponde con
  `seal_strike_resolved`; `request_ritual_advance("resolve")` (`ALZA LA MANO`,
  `Btn_RESOLUTION_NEXT`) chiude il sigillo con cio' che ha retto. Un sigillo
  incrinato o pieno si chiude da solo dopo `SEAL_VERDICT_HOLD_SECONDS`.
  `request_ritual_advance("show_scar")` salva un sigillo incrinato quando
  RunManager lo offre (`can_show_scar`).
  Scambi con la gradinata: `INTERMEDIATE_CHOICE` accoglie tre
  `request_mid_choice_select` di fila; dopo ognuno RunManager applica il
  prezzo, emette `crowd_favor_changed` e un nuovo payload della fase (con
  `meta.exchange`), oppure, al terzo, apre il rito di giudizio. Il checkpoint
  `INTERMEDIATE_CHOICE` viene riscritto dopo ogni scambio.
  `RunState.crowd_intent`, `crowd_exchange_index`, `crowd_arena_challenges`,
  `crowd_exchange_challenges`, `crowd_exchange_bows`, `crowd_triumphs`,
  `crowd_riots` e `scar_shown_this_run` sono salvati; i save precedenti li
  leggono vuoti.
  La fase resta la stessa e il checkpoint di ripresa ripete il primo colpo con
  lo stesso seme.
- Economia di fondo (ottobre 2026): in `BET_PRESENT`, a Registro chiuso,
  `request_banco_purchase(item_id)` compra al banco di Vessa; RunManager
  scrive il conto nel profilo (`SaveManager.set_ledger_denari`), riscrive il
  checkpoint `BET_OFFER` ed emette `ledger_changed`. `RunState.banco_insured`,
  `ledger_earned` e `ledger_lost` sono salvati con il percorso.
- Bando e catena (ottobre 2026): RunManager apre il bando dopo il conto a ogni
  nuovo percorso, ne controlla la scadenza in `start_arena` e lo chiude prima
  della quietanza in `_settle_ledger_at_run_end`. Il profilo salva
  `bando_step` (0-99, sanificato) e `bando_acclaim`; il percorso salva
  `bando_quota`, `bando_deadline`, `bando_status` e `seal_chain`, letti vuoti
  dai save precedenti (un percorso senza bando chiude come prima).
  La gesta di Lauro (ottobre 2026) aggiunge `seal_chain_peak` al percorso
  (letto da `seal_chain` nei save precedenti) e `gesta_best` (`glory`,
  `arenas`) al profilo, vuoto nei profili precedenti; RunManager lo scrive in
  `_sing_gesta` e lo consegna nel payload `run_finale_selected` (`gesta`). La UI riceve
  `bando_changed` e legge `get_bando_view()` dal port.
- Regole di posta e firma: `docs/canon/MECHANICS_UNIFIED.md` ("Loop rivisto") e
  `docs/canon/REGISTRY_SYSTEM_SPEC.md` ("Evidenza e chiusura delle Ere").
