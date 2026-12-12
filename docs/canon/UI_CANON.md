# UI Boundary Model — Level 3

## Quietanza e rilancio · 12 dicembre 2026

La posta mostra la trattenuta della folla e il bonus quando presenti.
Durante la scelta la fascia confronta la quietanza netta con la quota di
Orvo e conserva la scadenza. La ricevuta indica anche i Denari complessivi
incluso l'eventuale premio, salvo conto già chiuso. Prima di due arene
superate avverte che una sola arena non fa prova. Vessa distingue blocco,
quota raggiunta, scarto e conto chiuso. RILANCIA conserva la posta.
Le stesse azioni e gli stessi blocchi restano accessibili dalla tastiera.
L'ultimo bando annuncia la strofa. Dopo la sua uscita la fascia tace.

## Apertura autorevole del Registro del 3 novembre 2026

`bet_ui_opened` contiene l'offerta completa del manager e apre il Registro
una sola volta. `betting_opened` resta un evento di lifecycle, consumato anche
dall'audio, e non apre una seconda vista UI con pagine vuote. I due intenti
`request_place_bet` e `request_intro_select_bet` mantengono la firma immediata
tramite RunManager; la UI non decide esito o fase.

Prima del primo payload, il catalogo puo' alimentare un'anteprima di boot o
campionario. Dopo `set_offers`, solo le pagine ricevute sono firmabili: un
array vuoto, un ID assente o sconosciuto lascia i comandi disabilitati e una
diagnostica. Reset, riapertura e cambio lingua non devono ricostruire pagine
autorevoli dal catalogo. Lock, apertura confermata, scrittura, focus e gesto
della firma restano invariati.

## Il posto misurato - 28 ottobre 2026

Un foglio riprende la carta del Banco e contiene le due testimonianze, il
saldo, due scelte e la possibilita' di rimandare. Il comando non pagabile e'
disabilitato; la testimonianza resta disponibile in debito. Un riscontro
diverso per scelta precede il ritorno al rito. L'Archivio ricorda la via.
La superficie e' reattiva: eleggibilita', addebito e conseguenze sono decisi
da RunManager e persistiti da SaveManager.
Lo stesso foglio presenta le due tracce, ne mostra il contenuto quando sono
esaminate e abilita il confronto dopo entrambe. La conclusione non sostenuta
mostra una spiegazione e consente di rileggere e correggere; la conclusione sostenuta viene
registrata e il rinvio mantiene le letture gia' fatte. Lo stesso foglio offre
poi la trascrizione per Nerio o la custodia
di Dima, indica costo e destinazione prima della scelta e permette il rinvio.
In debito il comando a pagamento e' disabilitato; quello gratuito resta attivo.
La trascrizione dichiara anche lo sconto di 1 Denaro sulla polizza fino al
prossimo Silenzio e che la sua data non e' fissata. Il Banco mostra il prezzo
effettivo e segnala lo sconto; l'Archivio lo ricorda soltanto mentre e' attivo.
Dal 30 ottobre il foglio si apre un passo per Era, dopo il richiamo mostrato
dalla conversazione esistente; la UI non sceglie quando: chiede a RunManager
se il passo e' disponibile dopo la chiusura della scena.
Nell'ultima Era lo stesso foglio presenta `L'ULTIMA CIFRA` e `L'ULTIMO
FOGLIO`: tre scelte a piena larghezza (due in debito), nessun rinvio, Esc non
chiude la scelta. Le voci non disponibili sono disabilitate o nascoste; il
riscontro mostra l'esito e chi conserva le memorie non copiate. Il Banco
chiuso nasconde le voci e lo dichiara nella nota; il fascicolo intitola
`L'ULTIMA STROFA` la gesta del percorso dell'ultimo bando; l'Archivio aggiunge
la sezione `L'ULTIMA ERA`.

## Incasso/Rilancio: arena viva, 22 ottobre 2026

La UI resta reattiva: Posta, Gloria, Corruzione, conversione della quietanza,
Pressione e blocchi derivano dai payload esistenti. Il presenter
`scripts/ui/manifesto_verdict.gd` dispone gli oggetti e il contesto;
`scripts/ui/verdict_object.gd` disegna la pelle dei Button nativi;
`scripts/ui/verdict_atmosphere.gd` anima livelli passivi con tempo locale
deterministico, senza consumare RNG gameplay.

Incasso imprime la quietanza; Rilancio aggiunge una seconda incisione
parallela nella cera, senza crepa e senza acclamazione di vittoria.
Un movimento di approvazione o cedimento puo' derivare solo dall'ultimo
`seal_strike_resolved` autorevole. Nessun ritardo della fase e nessun
premio, tiro o esito sono introdotti dalla presentazione. Le richieste
`request_pyl_cashout`, `request_pyl_double` e `request_pyl_condanna`,
il lock e il watchdog esistenti restano invariati. L'accesso ai Segni
riusa il dettaglio gia' presente. Le nuove battute di Vessa sono in IT/EN/ES.

## Phase Containers vs Event Queue Overlays

Level 3 UI distingue esplicitamente tra:

### 1. Phase-driven Containers (Phase_*)

Questi pannelli sono controllati esclusivamente da:

- RunManager._set_phase(...)
- RunManager._emit_ui(payload)
- payload.phase + show_phase(...)

Esempi:

- Phase_INTRO
- Phase_FIRST_REACTION (solo quando phase-driven)
- Phase_MID_CHOICE
- Phase_PUSH_YOUR_LUCK
- Phase_END_RUN

Regola:

La UI non decide la fase.
La UI reagisce al payload.phase autoritativo.


### 2. Event-Queue Overlays (Modal / Ritual UI)

Alcune superfici UI non sono phase containers,
ma overlay attivati tramite eventi e payload "kind".

In Level 3 attuale:

- FIRST_REACTION post-bet messaging utilizza queue/event payload (kind/title/subtitle)
- Resolve ritual overlay (container `Phase_RESOLUTION`) utilizza resolve_ritual_opened / resolve_ritual_closed

Questi NON sono guidati da payload.phase,
ma da eventi GameEvents e queue payload.


## Contract Rule

Lo split tra:

- phase containers
- event-driven overlays

è intenzionale e fa parte del contract Level 3.

Non deve essere unificato o refactorizzato
senza task esplicita di redesign.


## Anti-Regression Guardrail

È vietato:

- sostituire overlay event-driven con show_phase(...)
- aprire phase container tramite signal paralleli
- creare doppie vie di apertura per la stessa superficie UI


## Authority Reminder

Solo RunManager può:

- cambiare fase
- emettere payload UI autoritativi

La UI:

- non muta fase
- non prende decisioni di flow
- non apre pannelli phase-driven senza payload

# CANON — UI CANON

Status: Single source of truth

If another doc conflicts, this doc wins.

Last merged from: legacy:ui_official_ledger, legacy:ui_audio_map, legacy:audio_paths

## Canon Contract

This document is authoritative for its category.
No other file may redefine these concepts.
All changes to systems described here must update this document in the same PR.


## Index

- [Object-First Player-Facing Contract](#object-first-player-facing-contract)
- [Scope](#scope)
- [Run flow payload contract (INTERMEDIATE_CHOICE)](#run-flow-payload-contract-intermediate_choice)
- [Non-negotiable visual rules](#non-negotiable-visual-rules)
- [Theme assignment point](#theme-assignment-point-single-authority)
- [Main menu / idle ambience](#main-menu-idle-ambience)
- [Arena tension](#arena-tension)

## Object-First Player-Facing Contract

### Uniformazione richiesta - 24 ottobre 2026

L'utente autorizza il raccordo artistico completo dopo l'audit. La fascia
persistente comune sostituisce rail/colonna laterale e l'eccezione della sola
posta: Arena, Pressione (dieci tacche), Catena, Favore, Denari, Segni e Bando
mantengono posizione nelle fasi attive. I consumer dati esistenti conservano
payload e owner; il nuovo header li legge senza calcolare economia o outcome.
Le schermate narrative e terminali conservano copertura e focus esclusivi.

Il 26 ottobre la fascia adotta la reference GDR approvata: stemma Arena,
scala di bronzo con dieci incavi della Pressione, Catena, borsa Denari,
Favore, tessera Segni e Bando su pergamena. La pelle e' un raster passivo;
testi localizzati, valori e riempimento restano nativi. Il contatore Segni
usa metadata numerico della vista esistente, senza estrarlo dal testo
tradotto. Nessun nuovo intent, economia, campo persistente o fase.
La tessera pulita e' disabilitata con causa nel tooltip; quando contiene
Segni apre il dettaglio esistente e ne recupera il focus alla chiusura.
La posizione resta fissa anche con Movimento ridotto. Geometria e prove:
`docs/layout_rules.md`, `docs/support/hud_insegne_2026-10-26.md`.

Serif regolare condivisa, corpo sans, materiali carta/inchiostro/cera, focus
a regola da 4 px e blocco con due barre e causa scritta valgono anche per
gli oggetti pittorici della posta e le utility terminali. La consultazione
Segni restituisce focus al suo comando. Font fisso OFL e vedute originali
mantengono rispettivamente la forma della Roboto Serif adottata e lo stesso
luogo. Dettagli: `docs/art_direction.md`, `docs/layout_rules.md`.

Nessun effetto sposta CanvasLayer, testo o target abilitati. Le entrate
usano dissolvenza; il libro puo' aprirsi mentre i comandi sono disabilitati.
Impatto = breve luce e polvere locale. Movimento ridotto interrompe anche
conteggio, gauge, particelle, pip, accenti e tween in corso, con valori finali
immediati e dissolvenze al massimo 0,08 s. Il trattamento materiale comune
legge soltanto la presentazione autorevole; non cambia ramp, Ere, flow,
segnali o save. Le descrizioni storiche incompatibili sotto sono superate.
Prove: `docs/support/art_unification_2026-10-24.md`.

Le azioni gameplay devono essere progettate secondo:

```text
intento -> oggetto -> gesto -> feedback -> registrazione
```

Regole canoniche:

- il bottone puo' essere l'input tecnico, ma non il concept primario;
- l'oggetto deve portare scelta, stato, rischio o memoria;
- il gesto deve produrre un feedback visivo, audio e testuale;
- la UI emette solo l'intento e reagisce al payload autoritativo;
- l'oggetto non puo' introdurre una meccanica non posseduta da RunManager;
- focus, disabled, attivato e registrato devono essere distinguibili;
- la diegesi non puo' ridurre leggibilita' o accessibilita';
- settings, lingua, volume, risoluzione, back e quit possono usare controlli
  convenzionali senza metafora rituale.
- Nel menu principale `ENTRA NELL'ARENA` e' presentato come soglia fisica:
  l'input tecnico resta `NewGameButton`, lo stato crossed e' presentazionale
  e precede l'emissione invariata di `request_new_run`; `RunManager` conserva
  avvio e transizione.

Le Ere non sono nominate o numerate nella UI. La loro deriva si manifesta
gradualmente attraverso materiale, copy, suono e composizione. L'Assenza del
Registro rimuove le normali superfici classificatorie e non presenta una nuova
modalita' UI.

Il contratto operativo e' dettagliato in `docs/object_grammar.md`; in caso di
conflitto questo canon prevale.

## SOURCE: legacy:ui_official_ledger

# UI Official Ledger (Foundation Patch)

**Status:** CANON  
**Scope:** Official UI asset and theme ledger, including authority and replacement policy.  
**Legacy source lineage:** legacy:CODEX_GOLDEN_CHECKLIST, docs/support/repo_map.md  
**Last updated:** 2026-02-11  
**Notes:** Overlaps with: docs/support/repo_map.md.

## Overlap
- Overlaps with: docs/support/repo_map.md.

## Scope
- Original raster source: `res://assets/ui/generated/`, with generation manifest.
- Previous MainMenu, StonePixel, RPG UI and official_source graphics are
  retired from runtime and export, retained only as source history.
- Authoritative theme: `res://assets/ui/theme/official_theme.tres`.
- Body wrappers use `res://assets/ui/fonts/engine_sans.tres`, Godot's embedded
  fallback. Short titles use Libre Baskerville via font_title_outline.tres;
  TTF and SIL OFL license live in `res://assets/ui/official/typography/`.

## Run flow payload contract (INTERMEDIATE_CHOICE)
- `RunManager` remains sole authority for phase progression and emits `RunUiPayload` for `INTERMEDIATE_CHOICE`.
- Active Level 3 contract: `INTERMEDIATE_CHOICE` payload carries both gesture options and a public reaction message via `meta.audience_message`.
- UI remains reactive: it must render the provided payload and must not gate this phase through queue/callback side flows.
- Active runtime UI contract does not expose or emit a post-bet queue completion signal for phase progression authority.

## END_RUN payload contract
- END_RUN payload meta keys are canonical and always emitted by RunManager:
  - `meta.register_message: String` (sempre mostrato)
  - `meta.register_final: bool`
  - `meta.register_ending_key: String` (`""` quando l'aggiornamento non è finale)
  - `meta.next_bet_enabled: bool`
- END_RUN UI map rule (UI-only, reactive):
  - se `meta.register_final=false` -> titolo `AGGIORNAMENTO DEL REGISTRO`, icona nascosta/placeholder, Next Bet governato da `meta.next_bet_enabled`
  - se `meta.register_final=true` -> titolo derivato da `meta.register_ending_key` (mappa UI-only):
    - `ending_corruption` -> `FASCICOLO CHIUSO - COMPROMISSIONE`
    - `ending_glory` -> `FASCICOLO CHIUSO - ASCESA`
    - `ending_scars` -> `FASCICOLO CHIUSO - CONSUMO`
    - `ending_pattern` -> `FASCICOLO CHIUSO - PATTERN`
    - fallback titolo `FASCICOLO CHIUSO`
  - Ending icons use `res://assets/ui/generated/registry_emblem.png`; the caption carries the ending identity.
- UI must derive END_RUN `Next Bet` visibility/enabled state **only** from `meta.next_bet_enabled` (reactive rule, no local gameplay decision).
- UI must not infer ending category locally: `meta.register_ending_key` is RunManager authority.
- UI must not unlock achievements or perform meta-save side effects: achievements wiring is a RunManager -> meta-system side effect only.

## Non-negotiable visual rules
1. Original basalt, bronze, wax and paper materials form one visual family.
2. Gameplay and localized text are rendered by Godot. The invariant GALLICUS
   title wordmark is the sole baked brand exception; font and focus remain readable.
3. Legacy and original assets must not be mixed in a finalized runtime screen.

## Import standard (UI PNG)
Track PNG and .png.import together. Generated raster sources are full-frame
RGB rectangles; wordmark, dust, portraits and registered wax trace preserve
 their generated RGBA alpha.
All are filtered linearly by controls; no old pixel-art/alpha rule
applies. Preserved full-frame object textures use zero texture margins.
Receipt and open/updated dossier use registry_paper with 12 px nine-slice
margins. Native styles replace ornamental frames on Registry, signatures,
gesture tesserae, second incision and dossier tabs. All states preserve
explicit content margins and control geometry. The .godot cache stays ignored. Provenance and dimensions are
checked by `scripts/ci/generated_art_contract.py`.

## Resolution/stretch baseline (UI hardening)
- Project display baseline keeps the existing canonical 16:9 internal viewport (`1280x720`) with `window/stretch/mode="viewport"` and `window/stretch/aspect="keep"` to prevent cross-screen distortion.
- Runtime root UI controls in `res://scenes/Main.tscn` and `res://scenes/UI.tscn` must remain full-rect (`anchor_left/top=0`, `anchor_right/bottom=1`) with expand/fill size flags where applicable for menu/run root containers.
- `res://scenes/UI.tscn` includes an always-on fallback `ColorRect` background at root level to avoid white-screen output when higher UI layers are hidden.

## Theme assignment point (single resource)
Menu and run scene roots assign official_theme.tres explicitly; children
inherit one resource. No global theme/custom loads imported textures before
a cold editor import. Native property names are required, such as
Label/colors/font_color and Button/styles/normal; theme_types dictionaries
are not supported Theme serialization.

Outer panels have explicit material StyleBoxes. Nested PanelContainers use
StyleBoxEmpty to avoid repeated frames and dark boxes behind dossier text.
Utilities use native focus, slider handles and dropdown behavior. Object
bindings stay in assets/ui/official/objects and target the generated family.

## Visual binding audit baseline
Active texture bindings must resolve to original textures. Do not fill a
missing texture with an unrelated diagnostic icon. Retired optional menu
overlays are removed, not represented by empty animated sprites.

## SOURCE: legacy:ui_audio_map

# UI Audio Map

**Status:** SUPPORTING  
**Scope:** UI-to-audio mood mapping for menu, rite, push-your-luck, dossier and story overlays.\
**Legacy source lineage:** legacy:audio_paths, legacy:ui_official_ledger  
**Last updated:** 2026-11-01\
**Notes:** Overlaps with: legacy:audio_paths. Owner: `docs/audio_direction.md`.

## Overlap
- Overlaps with: legacy:audio_paths.

The UI never picks a track. `MusicDirector` maps sections to the loops of the
Sabbia e Bronzo collection in `res://assets/audio/score/`:

- Menu: `atrium.ogg`
- Arena and pact: `registry.ogg`
- Seal and ritual: `inscription.ogg`
- Push your luck: `threshold.ogg`
- Dossier: `dossier.ogg`
- Dialogue and seat sheets: `racconto.ogg`, held by the overlay while visible
- Under arena, seal and push your luck: `registry_ombra.ogg`,
  `inscription_ombra.ogg`, `threshold_ombra.ogg`, raised by the run's risk
  (pact family, Pressione, debt, Segni); presentation only

The 2026-02-11 MP3 mapping (action/horror tracks without documented
provenance) was retired and the files removed on 2026-11-01.

## SOURCE: legacy:audio_paths

# Audio path hygiene

**Status:** SUPPORTING  
**Scope:** Canonical runtime audio path policy and tracked Music assets.  
**Legacy source lineage:** docs/support/repo_map.md, legacy:ui_audio_map  
**Last updated:** 2026-11-01\
**Notes:** Overlaps with: legacy:ui_audio_map.

## Overlap
- Overlaps with: legacy:ui_audio_map.

Canonical runtime audio location: `res://assets/audio/`.

Rules:
- Loops live in `res://assets/audio/score/<name>.ogg`, cues in
  `res://assets/audio/sfx/<name>.wav`.
- Root-level references like `res://<file>.ogg` are not allowed.
- Every shipped file is listed with hash and provenance in
  `res://assets/audio/manifest.json`; sources and licences are in
  `docs/audio_credits.md`.
- No MP3 files remain under `res://assets/audio/`; the export preset still
  excludes `assets/audio/*.mp3` and the pack check rejects any MP3 found.


## Run/HUD sprite-backed overlay labels (Patch 2 scope)
- Runtime scene `res://scenes/UI.tscn` keeps object states and wraps high-visibility overlays in PanelContainer nodes using the original shared material family.
- Wrapped runtime labels: arena resolution, audience context, register annotation, arena theme title/subtitle, countdown, and fast-countdown.
- Binding contract: `res://scripts/ui/ui_root.gd` remains the only authority for toggling these nodes; when a wrapped label visibility changes, the matching wrapper panel visibility must change in the same branch.
- HUD includes a sprite-backed `GloryPanel` with numeric `GloryValueLabel` at `HUD/SafeMargin/TopRow/LeftColumn/GloryPanel/...`; UI updates it reactively from RunManager-emitted state payloads without adding gameplay authority to UI.
- Player-facing pressure contract: the only numeric pressure meter shown to players is `PRESSIONE X/10`, sourced from RunManager `RunState.escalation_level` via `GameEvents.escalation_changed(level, max_value)`.
- Pressure HUD placement is the bottom `HUD/PressureRail`, not the top-left stat stack; the meter should read as ritual risk feedback, not debug telemetry.
- Balance row (October 2026): `HUD/PressureRail` opens with `BalanceRow`, built in `ui_root.gd`, six cells in a fixed order shown in every run phase, betting and banco included: `In posta N Gloria`, `Pressione X/10`, `Favore +N`, `Segni N`, `Conto N Denari`, `Arena N di M`. Each cell carries a tooltip saying what the value does; Pressione 6+, negative Favore and debt take the lightened wax. The old `PRESSIONE X/10` caption line stays in the scene but hidden; `PressureStateLabel` below the bar keeps the crowd mood and the chain. The Push Your Luck corner label stays empty, since the row already carries its numbers. The right column (Bando, Gradinata, Segni) stays visible while choosing the pact.
- `RunState.audience_pressure` remains runtime-internal push-your-luck policy state. It must not be presented as numeric `Pressione` in HUD, Push Your Luck, or END_RUN surfaces.
- Player-facing text follows `docs/canon/GLOSSARY_ENTITIES.md`: `run`, `escalation`, `cashout`, and `double` remain technical terms; visible UI copy should use `percorso`, `pressione`, `incassa/incasso`, and `rilancia`/button `RILANCIA`.
- Pressure presentation thresholds are UI-only labels: `0-2` under control, `3-5` warming crowd, `6-8` high risk, `9-10` out of control. These labels do not define gameplay rules.
- Push Your Luck must show current `PRESSIONE X/10` plus the threshold label and must describe `RILANCIA` as `Pressione +1`; `INCASSA` must state that it closes/records the result.
- Push Your Luck must expose a compact receipt for `Posta` and `Gloria`. `Posta` is player-facing calculated value, not persisted state; it represents the Glory currently collectable from the active wager. `Corruzione` stays hidden (decided October 2026): it still moves under the hood and shapes the Registry's closing, but no Push Your Luck line, cashout note, or tooltip shows its number or its relief.
- UI resta reattiva per la ricevuta Push Your Luck: `res://scripts/ui/ui_root.gd` consumes RunManager payload fields such as `stake_glory`, `cashout_glory_delta`, and `double_next_stake_glory`; it must not recompute reward tiers, cashout modifiers, or corruption relief.
- Push Your Luck maps its three existing intents to object-first surfaces: cashout uses the quietanza, condanna uses the condemnation mark, and double uses the second-incision wax tablet. The double CTA remains `RILANCIA`; activation seals the presentational second-incision state synchronously before emitting the unchanged `request_pyl_double` intent and never delays the intent for motion.
- END_RUN must show peak pressure as `Pressione massima: X/10`, derived from run stats `max_escalation` when available.
- Motion Contract:
  - UI motion is presentational-only; it must not emit `GameEvents`, mutate run state, or create phase authority.
  - Motion helpers in `res://scripts/ui/ui_root.gd` are local UI helpers and must not block outbound gameplay intents.
  - Button intent handlers must not `await` animation before emitting `request_*` signals.
  - Standard modal motion kinds are `standard`, `ritual`, and `ending`; ritual motion is reserved for pact, resolve, intermediate choice, Push Your Luck, and END_RUN surfaces.
  - The `BettingCircle` instance in `scenes/UI.tscn` declares full-rect anchors (`layout_mode = 3`) and `betting_circle_ui.gd` re-applies `PRESET_FULL_RECT` in `_ready`: without them the exported (binary) scene reset the instance to zero size and the Registry book opened in the top-left corner (Windows build of 2026-10-07; guarded by `test_ui_motion_contract.py`).
  - Panel, book and page motion moves anchored surfaces through their declared offsets, never through a cached absolute `position` (fix of 2026-10-07 for panels reported off centre): a layout pass, a window change or an interrupted tween cannot strand a panel away from its declared work area.
- Betting-circle book reveal is player-confirmed: the closed-book intro exposes only `APRI`, and the open animation remains presentational-only with no `GameEvents` emission.
- Betting-circle open pages do not use idle bob/page drift. Pact text reveal is handled as a presentational writing animation (`visible_characters`) after the book opens; sign buttons remain disabled until the writing reveal completes.
  - Shake/glitch/flash remain bounded to existing ritual or quick-cut feedback surfaces, not generic hover states.
- `Phase_INTRO` Level 3 contract excludes upgrade-token shop controls: no BUY TOKEN button/panel, no token-cost lookup, and no token purchase request emission from `res://scripts/ui/ui_root.gd`.
- `Phase_INTRO` bet selection contract (L3 active): exactly 2 buttons (`Btn_INTRO_SELECT_WIN`, `Btn_INTRO_SELECT_FAST`) in `BetButtons` with centered HBox layout; UI emits `request_place_bet(bet_id, 0)` using `BetCatalog.level3_bet_ids()` slots `[0]` and `[1]` (no `Btn_INTRO_SELECT_NO_HIT`/third-option wiring).
- Active Level 3 HUD contract excludes legacy XP/level-up/token-progression reactive wiring and related level-up SFX/popup handling.
- Active Level 3 UI<->RunManager contract uses `res://scripts/ui/run_manager_ui_port.gd` as a typed adapter for read-only UI queries, avoiding direct UI-side `has_method` branching while keeping RunManager authority unchanged.
- `res://scripts/ui/ui_root.gd` keeps a small runtime group-ref cache (`run_manager` via adapter, `arena`, `player`) with explicit refresh on `_ready` and run-start handlers; missing refs must still surface as `push_error` (no silent masking).
- During pre-`BET_COMMITTED` phases (`BET_PRESENT` and earlier), missing `arena`/`player` group refs are non-invariant and must not emit ERROR logs; from later phases where those refs are required by runtime wiring, missing refs remain ERROR-level.

Runtime enforcement note (Level 3): enemy health-bar UI wiring/assets are removed from active runtime path (no enemy combat HUD authority).
- Runtime enforcement note (Level 3): player HP UI reactive wiring is removed from active runtime path (no `health_changed`/`get_health` bindings in UIRoot).
- MenuAmbience contains only the original Base chamber with slow drift
  controlled by menu_ambience.gd. It listens to settings_changed solely to
  disable motion; it has no flow authority. Legacy fog, torch, flag and
  statue nodes are removed.
- CP-02 accessibility contract: `settings_changed` keeps its single additive
  dictionary payload and includes `sfx_volume` and `reduced_motion`; no new
  signal or flow authority is introduced.
- Reduced Motion suppresses continuous drift/fog/flag/flame/bob/pulse/flicker,
  transforms, shake and progressive writing. State, copy, visible focus,
  selection and consequence remain authoritative feedback; any remaining fade
  is at most 0.08 seconds.
- Keyboard focus is deterministic and follows reading order. Dynamic bet and
  signature controls use `FOCUS_ALL`; `Escape` is a back action only in
  Options, Credits and Archive, never inside ritual decisions.
- Runtime SFX players use the `SFX` bus routed to `Master`; the persistent bus
  volume must not rewrite the canonical per-cue dB map.

## UI boot-failure fallback surface (Patch: UX robustness)
- Runtime scene `res://scenes/UI.tscn` includes `UI_RunRoot/Overlays/BootFailOverlay` as a user-facing fallback surface, hidden by default in healthy runs.
- Runtime script `res://scripts/ui/ui_root.gd` performs a UI-side wiring contract check with `has_node()` for critical modal paths (`Modals/BetModal`, `Modals/PactSealedModal`, `Modals/ResolveRitualModal`, `Modals/GameOverModal`) and activates the overlay only if the contract is broken.
- Boot-fail mode is presentation-only: the overlay does not attempt runtime repair, does not call RunManager, and does not mutate phase authority.
- Allowed escape intent is only `GameEvents.request_show_main_menu`; no new `request_*` signals are introduced.

## BettingCircle pact card readability baseline (Patch: minimal UI visibility)
- Runtime scene: `res://scenes/ui/BettingCircle.tscn`.
- Pact option buttons `BetOption1`, `BetOption2`, `BetOption3` use `custom_minimum_size = Vector2(0, 240)` to preserve vertical room for descriptive lines.
- Each bet card root `CardVBox` uses vertical expand/fill (`size_flags_vertical = 3`) so label content consumes available height instead of compressing.
- Descriptive labels `CondannaLabel`, `CondizioneLabel`, `PattoLabel` use smart wrapping (`autowrap_mode = 3`) with `clip_text = false` to avoid silent truncation of pact text.
- `CondannaIcon` remains present but non-dominant (`custom_minimum_size = Vector2(0, 32)`, non-expanding stretch mode), so iconography does not displace label readability.
- Scope guard: this baseline is visual-only and does not change `RunManager`, `GameEvents`, bet payload content, or flow authority.

## BettingCircle Registry table contract (OF-05)
- Runtime scene: `res://scenes/ui/BettingCircle.tscn`.
- The Registry uses the authorized volumetric pixel-art book (2026-10-26):
  layered ivory pages, red leather, bronze corners and a fixed avian arena.
  It must not be replaced by generic modal cards. A passive projected cover
  opens in 1.25 seconds; reduced motion shows the readable open book immediately.
- Opening the table is UI-only presentation: it emits no new intent and does not
  alter the prepared offer payload. Signing still emits the existing
  `request_place_bet` intent.
- Each page renders one unified `RichTextLabel` contract block (`Rtl_Left_Contract`, `Rtl_Right_Contract`) containing title, odds/reward, loss, complete mechanical consequence and current seal conditions. The compact paper layout omits the atmospheric subtitle and doom preamble; catalog content is retained.
- The 2026-10-26 handwriting pass uses bundled Fondamento Regular/Italic
  on these page blocks and signature actions: 18 px body, 20 px headings,
  28 px titles, 24 px signature. Display headings use sentence case after
  localization; source keys and contract data stay unchanged. Dark sepia
  ink has faint stationary density variation, with no shadows, blur or glyph
  movement. The accepted-signature echo uses the same text adapter.
- Local fragmented render paths (`Lbl_*_Title`, `Rtl_*_Bet`, `Rtl_*_Explain`) are retired because they create scrollbars, duplicated spacing, and overlay-like text drift.
- Manifesto Registry contracts use ink on ivory inside the two-leaf ink
  support (2026-10-09). Body copy retains contrast in every state; selection
  adds a rule instead of tinting the whole page. The shared reading surface
  has no registered mark. Contracts must fit without scrolling, ellipsis
  or smaller type; the reading area uses the top 85% of each page, with
  the signature fixed below it. Passive text passes input to the page
  selector and does not enter keyboard focus. Validate all active offers
  in IT/EN/ES, including adverse conditions, at 720p and 1080p.
- Scope guard: this is presentation-only. BettingCircle still consumes prepared offer payloads and does not own bet selection authority beyond emitting the existing sign intent.

## BettingCircle promise signature contract (OF-06)

- Runtime scene: `res://scenes/ui/BettingCircle.tscn`.
- `Btn_Sign_Left` and `Btn_Sign_Right` are technical input nodes presented as
  ink subscription rules directly on the two pages (2026-10-26).
- States are normal, focus, pressed, selected, signed and disabled. They share
  identical geometry; selection and signing must not scale or move the target.
- A thin rule identifies selection, a thicker rule identifies focus/hover,
  and disabled has two bars. Native Button text is the single CTA; the legacy
  Lbl_Sign bindings stay hidden. Selection never prints a signature.
  The existing accepted `bet_placed` event starts a passive 0.65-second
  stylus/ink echo, after immediate intent emission. It owns no phase or save
  timing. Reduced motion displays the completed ink for 0.15 seconds.
  Menu, new run, run end and pact close cancel the echo. It blocks click-through
  only while visible; confirm skips it and reaches the existing pact input
  in the same frame. It never postpones a manager transition, and is shorter
  than the existing 0.7-second minimum pact ritual.
- `FIRMA`, `SIGN` and `FIRMAR` remain Godot-rendered CTA copy, never baked into
  the textures.
- On activation the selected subscription enters signed state, the existing
  decision lock is applied, cue `registry_promise_sign` plays and the unchanged
  `request_place_bet` intent is emitted. No presentation `await` may delay the
  intent.
- Opening, new offer payload, reset, recovery and close restore blank states.
- Scope guard: this is presentation-only. `RunManager` remains the sole owner
  of bet validation, flow and pact registration; no signal, payload or save
  field is added.

## Sealed pact tablet contract (OF-07)

- Runtime scene: `res://scenes/UI.tscn`; technical input node:
  `Btn_FIRST_REACTION_NEXT`.
- The Manifesto reading tablet is an ivory `660x390` document with ink type
  and one native `320x88` ink action. Shared document/action adapters replace
  the earlier basalt texture bindings; historical assets remain preserved.
  The CTA remains Godot-rendered as
  `MOSTRA IL PATTO`, `SHOW THE PACT` and `MUESTRA EL PACTO`. The CTA appears
  only in the first percorso; afterwards the tablet passes by itself.
- States are normal, focus, pressed, validated and disabled. They share
  identical margins and geometry; validation must not scale or move the
  target.
- On activation the tablet enters validated state, the existing decision lock
  is applied without generic click feedback, cue `registry_pact_validate`
  plays and the unchanged `request_ritual_advance("pact")` intent is emitted.
  No presentation `await` may delay the intent.
- Opening, new payload, close, phase change, failed emission, recovery and
  watchdog restore the initial state and clear the local lock.
- Scope guard: this is presentation-only. `RunManager` remains the sole owner
  of ritual flow; no signal, payload, save field, manager or transition is
  added.

## Post-bet ritual subtitle contract (Patch L3: remove post-bet text layer)
- `Phase_FIRST_REACTION` (`IL PATTO È SIGILLATO.`) uses a fixed title and an empty subtitle payload; no per-bet subtitle selection layer is active in UI runtime.
- Resolve ritual overlay container `Phase_RESOLUTION` (`RITO DI GIUDIZIO`) keeps the existing condanna subtitle behavior unchanged.
- Scope guard: this contract removes only legacy post-bet copy selection (`POST_BET_TEXTS`) and does not alter phase/event sequencing authority.

## Arena gesture tesserae contract (OF-08)

- Runtime scene: `res://scenes/UI.tscn`; technical input nodes:
  `Btn_MID_CHOICE_SELECT_0` and `Btn_MID_CHOICE_SELECT_1`.
- `placa` and `provoca` use the shared Manifesto response adapter: paper for
  restraint, wax for exposure. The native Button keeps its complete semantic
  text; passive title and consequence labels separate the verb from the price.
  Their Godot-rendered CTAs remain descriptive in
  IT/EN/ES and expose the authoritative exchange price before activation.
- Each control has a `350x180` minimum inside a transparent `764x444` panel,
  separated by 16 px. Voices sit above an elastic open arena space; intent and
  aligned responses occupy the lower edge. Normal, focus, pressed, selected
  and disabled share identical margins and never scale or move. Selected
  remains an outlined imprint; it must not become a registered full imprint.
- Activation guards duplicate input, exposes selected, applies decision lock
  without generic click feedback, plays the dedicated gesture cue and emits
  the unchanged `request_mid_choice_select(0/1)` intent. No presentation
  `await` may delay the intent.
- Opening, new payload, phase change, new run, failed emission, recovery and
  watchdog restore both tesserae and clear the local lock.
- All visible modal copy, including the eight audience lines delivered by the
  existing payload, is localized in UI without changing `RunManager`.
- Scope guard: presentation only. `RunManager` remains the sole owner of
  pressure, consequences and flow; no signal, payload, save field, manager or
  transition is added.

## Judgment seal contract (OF-09)

- Since 2026-10-09 the transparent `820x400` panel has fixed columns:
  left title/record, right wrapped prompt, original `360x144` seal and
  `300x60` auxiliary. `ManifestoKit.apply_judgment` shares 26/17/15/22 px
  type and supports with the gallery, preserving all native seal skins.
  Long record or Segno copy cannot reposition the seal. Auxiliary hover and
  focus keep scale one. The three sockets are strike counts, not the
  Manifesto identity engraving.
- Both focused native Buttons own keyboard acceptance before the generic
  strike shortcut. Raising the hand or showing a Segno must never become
  a strike through `_unhandled_input`. Locks and existing public intents
  remain unchanged. Windows evidence: `docs/support/manifesto_judgment_2026-10-09.md`.

- Runtime scene: `res://scenes/UI.tscn`; technical input node:
  `Btn_RESOLUTION_STRIKE`.
- The resolve ritual strike control is presented as a text-free 5:2 basalt,
  bronze and red-wax seal. The Godot-rendered CTA remains `COLPISCI`,
  `STRIKE` and `GOLPEA`.
- States are normal, focus, pressed, strike_1, strike_2, resolved and disabled.
  They share identical margins and geometry; no strike may scale or move the
  target.
- Each activation fills one of the three bronze sockets under the wax with a
  Godot-drawn wax drop (`SealPip1..3`, children of `Btn_RESOLUTION_STRIKE`,
  mouse-transparent). The count lives on the seal; there is no separate row
  of marks. Reduced motion shows the drop without the settle tween.
- Each activation applies the local lock, plays
  `registry_judgment_seal_strike` and emits `request_ritual_advance("strike")`.
  RunManager answers with `seal_strike_resolved`: a held drop is red wax, a
  cracked drop is dark. When the seal holds and can take another strike, the
  CTA reads `COLPISCI ANCORA` and `Btn_RESOLUTION_NEXT` reads `ALZA LA MANO`,
  which plays `registry_judgment_seal_resolve` and emits
  `request_ritual_advance("resolve")`. A cracked or full seal plays the resolve
  cue and waits for RunManager to close it. When RunManager offers
  `can_show_scar`, the seal reads `LASCIA CEDERE` (emits `resolve`) and
  `Btn_RESOLUTION_NEXT` reads `MOSTRA UN SEGNO` (emits `show_scar`). No presentation
  `await` may delay an intent.
- Opening, close and phase change restore the intact state and clear the
  local lock. Failed emission, recovery and watchdog unlock the available
  choice; after an answered strike they preserve the wax already filled.
- Scope guard: `RunManager` remains the sole owner of judgment, outcome and
  flow; the UI never decides whether a strike holds (Arena attiva, October 2026).

## Crowd exchanges and favour panel (October 2026)

- The gesture panel hosts one exchange per arena, three in exposed arenas
  (`get_crowd_exchange_view().total`). Its title reads `Scambio N di M:` followed by what the crowd is about to do (from
  `meta.exchange.line`); each tile keeps its name and Registry note and prints
  the exact price of that answer (`placa_text`, `provoca_text`). After each
  answer RunManager sends the next exchange as a new payload: the tiles unlock
  after the normal modal read delay, which is the beat between exchanges.
- `HUD/CrowdFavorPanel`, in the fixed right context column: title
  `LA GRADINATA`, a favour bar from -5 to +5 (`CrowdFavorBar`, pressure-bar
  styles), the favour with its band as body (`Favore +2. Ben disposta: ...`)
  and the last price paid as a one-line note with full tooltip. A triumph or a riot replaces the note with
  `LA GRADINATA TI PORTA: il favore resta a +4.` or
  `LA GRADINATA SI RIVOLTA: un Segno, Pressione +1.` It is hidden outside a
  percorso and in ending mode.
- Reactive only: it renders `crowd_favor_changed` and never computes favour.

## Vessa's banco and the ledger (October 2026)

- The closed Registry hosts `BancoPanel` under `APRI IL REGISTRO`: title
  `BANCO DI VESSA  ·  Conto N Denari`, three buttons (`Btn_Banco_favor`,
  `Btn_Banco_pressure`, `Btn_Banco_insure`) reading title, effect and price, and
  a note with the last ledger movement. In debt or without funds the buttons
  are disabled and the note says why.
- The HUD rail adds `Conto N Denari` after the posta. Coins burst from the rail
  when the account grows; a loss shakes and flashes ash.
- Reactive only: both render `ledger_changed`; a press emits
  `request_banco_purchase(item_id)` and nothing else.

## Orvo's bando and the chain (October 2026)

- `HUD/BandoPanel`, first in the right column (270 px wide, shared surface
  and thin divider): title `BANDO DI ORVO`, a bar of the posta against the quota
  (`BandoBar`, pressure-bar styles), the body by status
  (`%d di %d Gloria entro l'arena %d.`, `Bando chiuso: Denari +%d e un gradino.`,
  `Bando scaduto: nessun gradino.`, `Bando mancato: nessun gradino.`) and a note
  with the ladder (`Gradino %d di %d.` plus the racconto or pacts at stake).
  Closing the bando bursts coins and flashes; a lapsed bando shakes the panel.
  It is hidden outside a percorso and in ending mode.
- On the closed Registry the intro reads `IL BANDO DI ORVO` with
  `Incassa %d Gloria entro l'arena %d.` and the reward; the seal panel reads
  `Gradino %d di %d`.
- The dossier adds a third line: the bando closed or missed, then the next
  bando and the racconto at stake.
- The chain appears in the rail as the worth of the next held seal
  (`Catena x1,5`, decimal point in English) and in the seal text
  (`Catena %d: posta %s.`) from the second held arena seal on.
- Reactive only: everything renders `bando_changed` and the seal payload
  (`chain`, `chain_multiplier`); the UI never computes quota, step or chain.

## Impact feedback (October 2026)

- `scripts/ui/impact_feedback.gd` gives the player's gestures weight: a brief
  shake of the whole UI layer (`CanvasLayer.offset`), a full-screen flash
  (`ImpactFlash`) and one-shot wax, ash, bone or sand bursts.
- Triggers: pact signing (`bet_placed`), the gesture buttons (placa is light,
  provoca is strong), each seal strike (held strikes grow stronger, a crack
  shakes hardest and bursts ash, a shown Segno flashes bone) and the favour
  (a rise flashes sand, a fall shakes; a triumph flashes bone and bursts sand
  from the panel, a riot shakes hard, flashes ash and bursts ash).
- Presentation only: it runs after RunManager has answered and never changes
  flow, outcome or the seal geometry. Reduced motion disables the shake, keeps
  the flash at 40% and a quarter of the particles.

## Final dossier contract (OF-10/OF-11)

- Runtime scene: `res://scenes/UI.tscn`; `Panel_END_RUN` is presented as a
  fixed `1120x640` dossier, not as a generic modal card.
- The dossier keeps a fixed rectangular control across open, updated
  and closed; original paper serves open/updated and a native dark surface
  serves closed. `meta.register_final=false` maps to updated;
  `meta.register_final=true` maps to closed. The UI does not infer either
  state from outcome copy.
- `EndRunRouteTabs` contains fixed `280x64` text-free tabs (row `864x64`) for
  `NUOVO PERCORSO`, `PROSSIMA SCOMMESSA` and `TORNA AL MENU`. Normal, focus,
  pressed, selected and disabled share identical geometry and never scale.
- `meta.next_bet_enabled` remains the sole owner of next-bet visibility and
  availability.
- Activation exposes selected, applies the local lock, plays
  `registry_dossier_route` and emits the unchanged END_RUN intent. Failed
  emission and watchdog restore the tabs; no presentation `await` delays the
  intent.
- All final report, Register message, condanna title and last-crowd-line copy
  is translated at the UI boundary. `RunManager` payloads remain unchanged.
- Scope guard: presentation only. `RunManager` remains the owner of final
  classification and route flow; `GameEvents` remains the intent bus.

## Silence and Absence presentation

REGISTRY_SILENCE and REGISTRY_ABSENCE suppress the normal END_RUN dossier.
The reactive view covers HUD/menu with black. Intermediate Silence offers
menu return after two seconds. Absence has no CTA, era name, classification
or postgame; RunManager independently rejects restart/Continue. Environment
fade never reduces text or focus contrast. The ritual instruction is
IMPRIMI IL SIGILLO, with no timing-based outcome promise; every strike is
answered on the seal (Arena attiva, October 2026). From the second percorso
(`rite_learned`) the sealed pact tablet stays on screen for the ritual time
without its CTA (loop review, October 2026).

## Menu identity revision

GALLICUS is the principal visual element, using the transparent original
wordmark `res://assets/ui/generated/gallicus_wordmark.png` at 740x247.
The localized tagline is "L'arena dimentica. Il Registro no." No objective
panel appears on an empty profile. The 480x72 arena threshold keeps the same
intent, sound and states. Resume appears only with a valid save; the obsolete
unavailable Load button stays hidden. Archive, Settings and Credits occupy
one smaller utility row. Save errors remain readable native text. Menu hit
areas do not bob with the title light pulse; reduced motion stops that pulse.

Resume emits the GameEvents autoload intent after hiding the menu. A rejected
resume restores the menu with the specific save reason after quarantine.
Autoloads are not tested with Engine.has_singleton. Resume visibility follows
the saved-run availability; errors must not be overwritten by return copy.

### Audiovisual presentation pass - 2026-09-06

The explicitly requested audiovisual pass retains the presentational-only
Motion Contract and all gameplay ownership. `RitualFeedback` is a local
CanvasLayer under Main, called by the existing UI cue methods. It uses two
reusable, input-transparent sprites, never gameplay state or randomness.
Effects expire after 0.41 seconds and clear on phase/end/reduced-motion events.
Persistent style states, labels and focus remain the accessible feedback.

Reading headers are steady. The judgment prompt pulses once, not indefinitely.
Ritual panel enter: scale 0.99, travel 4 px, duration 0.22 seconds. Registry
open timings and soundtrack ownership are documented in
`docs/cinematic_direction.md` and `docs/audio_direction.md`. No new flow delay,
save schema, outcome rule or input authority is introduced by this pass.

### Screen consistency and opening presentation - 2026-09-08

The approved opening is a local Main presentation layer, eight seconds,
with native IT/EN/ES captions and skip after 0.5 seconds. RunManager starts
the valid run before presentation; no cinematic phase or intermediate run
save is introduced. A SaveManager presentation preference prevents repeat
viewing, including across restarts. Continue never arms it. Reduced motion
retains both captions and reading time. Completion restores registry focus;
menu, resume and end cancel it. See `docs/cinematic_direction.md`.

Scar detail is a secondary overlay, not a replacement phase/modal. Closing
it preserves the underlying ritual. Its text scrolls, focus remains in the
detail, Escape closes it. Scar notices expire in both motion settings.
Silence return is anchored within the viewport; Absence offers no return.
Music consumes the same existing RunUiPayload as UI plus emitted ritual
events; runtime gate IDs do not stand in for semantic UI phases.

## Pre-human campaign presentation - 2026-09-12

Archive consultation pairs available pact titles with existing localized
catalogue descriptions and removes technical crowd-line counts. It does not
expose hidden signature or era data. Environmental fading is reapplied when
reactive payloads restore a saved phase; text and focus keep their contrast.
Absence has a six-second unclassified departure, then black, heartbeat and
credits/exit utilities. Input cannot reach the covered dossier. Reduced motion
keeps the same reading interval with a still image. Terminal boot goes directly
to black; no presentation control can restart the Registry.

## Arena character dialogue - 2026-09-12

The sealed-pact body presents a labelled two-line exchange between named
arena inhabitants (three Owls, Rugo the rooster and Dima the hen). The public-gesture header preserves its audience line and adds two
speaker-labelled lines. Existing buttons, focus, timings and geometry stay
unchanged. No extra modal or response tree is introduced. Archive entries
describe the same five characters before the pact catalogue. The UI localizes
source keys from RunManager's read-only query; Silence and Absence return
no character lines. Language changes refresh the current exchange in place.

## Illustrated conversations - 2026-09-12

The user-requested conversation surface replaces the automatic opening captions.
RunManager selects entry/middle/departure; the UI renders its six live localized
beats with portrait left, speaker/role/body right and manual reading controls.
Enter advances, Escape skips, mouse activates the displayed controls and
Tab/arrows remain within them. Initial input guard is 0.5 seconds; subsequent
debounce is 0.18 seconds. The entire covered ritual input is consumed.
There is no automatic advance, typewriter or timed disappearance. Reduced
motion retains the static art and manual timing. Language changes preserve
beat index. Closing returns focus to Btn_Open_Book; menu cancellation hides
the surface without marking it seen. Silence and Absence have no conversation.

Dettaglio e prove: `docs/support/illustrated_dialogues_2026-09-12.md`.

## Character and material presentation - 2026-10-08

Closed Registry presentation pairs Orvo's announcement with his portrait,
and Vessa's bank with hers. The existing five Archive biographies now pair
with the same portraits. These images ignore input, never indicate an
outcome, and disappear with their owning surface. No dialogue eligibility,
reading interval, phase, signal or save schema changes. Bank controls show
service, effect and authoritative price on separate lines. Generic ritual,
HUD, dialogue and utility panels originally shared worked basalt; the later
counter revision replaces shared ornamental frames with restrained native
surfaces. Interaction ownership remains unchanged. Details and local evidence:
`docs/support/claude_review_2026-10-08.md`.

The five avian portraits use genuine transparent silhouettes on their owning
stone surface, with no separate portrait cards. A shared static material
softens the cropped bottom of the bust. Conversation feathers overlap only
the panel's left margin, with body text and controls unobstructed. This is a
presentation change; the Registry machine remains an impersonal object.

## Counter composition - 2026-10-08

Registry and pact retain the counter. The subsequent illustrated arena sample
replaces the backdrop for judgment, gestures and push-your-luck; these phases
share `arena_illustrated_sample.png`. The dossier still uses the earlier counter
pending the portico treatment. No phase or interaction ownership changes.
Primary work occupies the left field; Bando, crowd and Segni occupy a fixed
right column; pressure, stake, account and arena share the footer. The large
stake comes from the existing payload. The pressure caption names its metric.
Scar notices show name and effect; narrative remains in the scrollable detail.
The dossier preserves 1120x640 geometry with 70 px side margins. Available
continuation receives initial focus; utility routes preserve their availability.
Wax trace observes existing registered presentation states and introduces no
new gameplay result. All node paths, intents and RunManager authority remain.
Geometry and evidence: `docs/layout_rules.md`, `docs/support/counter_ui_2026-10-08.md`.

The arena sample uses a shared native vertical reading shade below controls.
It ignores input, introduces no new object or result, and keeps all text live.
Its geography comes from spatial references; their photorealistic treatment
is excluded from runtime. Cross-game art alignment remains unfinished.
Current sample: `docs/support/illustrated_arena_2026-10-08.md`.

## Manifesto del Verdetto - selected identity, 2026-10-08

The user's refined third proposal is the UI identity. The first implementation
places the numeric stake on a red left strip, receipt and second incision on
low ivory/red printed surfaces, and Registry information on a black right field.
The existing illustrated arena stays exposed in this decision. The strip is
specific to push-your-luck; other phases keep their own composition.

Native text consumes authoritative payload fields, with separate localized
stake caption and explicit scar count/names. Three fixed cuts identify the
Registry; they do not count scars. Prepared outlines fill in the existing
registered states. The dossier keeps the same three-cut identifier after its
existing updated/closed state. Availability and request recovery remain owned
by the existing UI flow; decorative drawing never emits game intents.

The full printed action is clickable, including the area under descriptions.
Focus adds a line and hover does not scale these actions. Existing pressure
adds at most three static edge traces; it does not move the controls. The
third condemnation action remains available when the receipt is blocked.
The HUD's prior anchors and offsets are restored when leaving the decision.
Scope and evidence: `docs/support/manifesto_verdict_2026-10-08.md`.

The material refinement retains these geometries and native controls.
Notes align at the top with bottom padding; sparse edge cuts replace the
repeated jagged outline. Hover adds an inset underline, focus retains the
bottom line, and pressed changes the surface with an inset outline.
Blocked choices retain their reason and add two bars in the mark margin;
confirmed choices fill the three wider cuts only from existing registered
metadata. Palette is shared with the dossier imprint. No new state or
intent is introduced. Evidence: `docs/support/manifesto_material_2026-10-08.md`.

### Atto a stampa - menu, utilities and reading surfaces (2026-10-10)

Menu, settings, credits, Archive, dossier type, HUD counters, Scars detail
and the prologue consume `scripts/ui/manifesto_kit.gd`. Hover and focus
share one accent: an incised line traced along the lower edge (left to
right, 0.12 s, instant with reduced motion) plus the empty three-cut mark
on compact commands. No control scales or moves on hover/focus; the main
menu's former 1.02 hover scale is removed. A consulted tab or entry is
`selected` (rule), never `registered` (filled mark). Locked Archive entries
lose the paper sheet and use the muted role, so state never relies on colour
alone. Era 4 / Absence and object skins are unchanged.
Evidence: `docs/support/manifesto_atto_a_stampa_2026-10-10.md`.
