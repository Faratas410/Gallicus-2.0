extends Node

# -----------------------------------------------------------------------------
# ROLE / OWNERSHIP
# - This script is responsible for: Run state machine authority and progression.
# - This script must NOT: own UI rendering or menu navigation decisions.
#
# FLOW CONTRACT (high level)
# - Inputs (signals/events it listens to): GameEvents.request_* intents from UI and smoke tooling.
# - Outputs (signals/events it emits): GameEvents.run_started/run_failed/etc. for UI/systems.
# - Critical invariants: single RunManager in group "run_manager"; RunManager is authority.
# -----------------------------------------------------------------------------

@export var arena_path: NodePath
@export var arena_clear_reward: int = 5
@export var arena_scene: PackedScene

const RunPhaseContractScript = preload("res://scripts/contracts/run_phase_contract.gd")
const RegistryEvolutionScript = preload("res://scripts/systems/run/registry_evolution.gd")

# RUN FLOW (contract)
# MAIN_MENU -> RUN_INIT -> BET_PRESENT -> BET_COMMITTED
# -> INTERMEDIATE_CHOICE -> ritual resolve sequence -> PUSH_YOUR_LUCK (or NEXT_BET)
#
# IMPORTANT: RunPhase numeric identity is owned by RunPhaseContractScript.
# This enum is a typed local mirror only (consumer surface for readability/type hints).
enum RunPhase {
	NONE = RunPhaseContractScript.NONE,
	PREP = RunPhaseContractScript.PREP,
	LIVE = RunPhaseContractScript.LIVE,
	GAME_OVER = RunPhaseContractScript.GAME_OVER,
	MAIN_MENU = RunPhaseContractScript.MAIN_MENU,
	RUN_INIT = RunPhaseContractScript.RUN_INIT,
	BET_PRESENT = RunPhaseContractScript.BET_PRESENT,
	BET_COMMITTED = RunPhaseContractScript.BET_COMMITTED,
	POST_BET_MESSAGES = RunPhaseContractScript.POST_BET_MESSAGES, # RESERVED (removed in L3)
	INTERMEDIATE_CHOICE = RunPhaseContractScript.INTERMEDIATE_CHOICE,
	PUSH_YOUR_LUCK = RunPhaseContractScript.PUSH_YOUR_LUCK,
	NEXT_BET = RunPhaseContractScript.NEXT_BET,
	RESOLUTION = RunPhaseContractScript.RESOLUTION, # LEGACY COMPAT SLOT (non-mainline in active L3 flow)
}

const PACT_SEALED_SECONDS: float = 0.7
const RESOLVE_RITUAL_SECONDS: float = 0.6
# The seal answers each strike: a cracked or full seal stays on screen this long.
const SEAL_VERDICT_HOLD_SECONDS: float = 0.8
const SEAL_MAX_STRIKES: int = 3
const SCAR_SHOWN_ORIGIN: String = "Segno mostrato alla gradinata"
# Scambi con la gradinata: the gesture is a short exchange with the stands.
# Each exchange shows what the crowd is about to do and the exact price of
# both answers; the answer moves the crowd's favour (audience_score), which
# stays for the whole percorso and tilts the first strike of every seal.
const CROWD_EXCHANGES_PER_ARENA: int = 3
# Ordinary arenas ask the stands once; the exposed ones (the bando's last useful
# arena, the special arena) ask CROWD_EXCHANGES_PER_ARENA times.
const CROWD_EXCHANGES_ORDINARY: int = 1
const CROWD_FAVOR_SEAL_STEP: float = 0.02
const CROWD_RIOT_RESET: int = -2
const CROWD_TRIUMPH_SETTLE: int = 4
const CROWD_RIOT_ORIGIN: String = "Rivolta della gradinata"
const CROWD_SAND_ORIGIN: String = "Sabbia della gradinata"
const CROWD_INTENT_ORDER: Array[String] = ["blood", "sand", "bored", "breath"]
const CROWD_INTENTS: Dictionary = {
	"blood": {
		"line": "La gradinata vuole sangue.",
		"placa": {"favor": -1, "pressure": 0, "stake": 0, "scar": "", "text": "Favore -1."},
		"provoca": {"favor": 1, "pressure": 1, "stake": 1, "scar": "", "text": "Favore +1, Pressione +1. Se il patto regge, posta +1."},
	},
	"sand": {
		"line": "La gradinata raccoglie la sabbia.",
		"placa": {"favor": 0, "pressure": 0, "stake": 0, "scar": "", "text": "Ti ripari: non cambia nulla."},
		"provoca": {"favor": 2, "pressure": 0, "stake": 0, "scar": "ONE_EYE", "text": "Favore +2, ma la sabbia lascia un Segno."},
	},
	"bored": {
		"line": "La gradinata si annoia.",
		"placa": {"favor": -2, "pressure": 0, "stake": 0, "scar": "", "text": "Favore -2."},
		"provoca": {"favor": 1, "pressure": 1, "stake": 0, "scar": "", "text": "Favore +1, Pressione +1."},
	},
	"breath": {
		"line": "La gradinata trattiene il fiato.",
		"placa": {"favor": 1, "pressure": -1, "stake": 0, "scar": "", "text": "Favore +1, Pressione -1."},
		"provoca": {"favor": -2, "pressure": 1, "stake": 1, "scar": "", "text": "Favore -2, Pressione +1. Se il patto regge, posta +1."},
	},
}
# The sand finds an eye already lost: the price becomes pressure.
const CROWD_SAND_REPEAT_TEXT: String = "Favore +2, Pressione +1: l'occhio è già perduto."
# Economia di fondo: i Denari di Vessa. The account outlives the percorso
# (SaveManager ledger): the stands and the quietanza pay into it; a riot, the
# marchio and a fall put it in debt. It is spent at the banco before the
# Registry opens; in debt the banco is closed and a percorso starts with
# Pressione +1, deep debt brands the body.
const LEDGER_PERSISTS: bool = true
const LEDGER_TRIUMPH_DENARI: int = 3
const LEDGER_RIOT_DENARI: int = -3
const LEDGER_CASHOUT_GLORY_PER_DENARO: int = 3
const LEDGER_RUN_END_DENARI: Dictionary = {
	"CONDANNA": -5,
	"DOUBLE_OR_DIE": -5,
	"PROVOCA_FAIL": -5,
}
const LEDGER_DEBT_PRESSURE: int = 1
const LEDGER_DEBT_BRAND_THRESHOLD: int = -10
const LEDGER_DEBT_BRAND_ORIGIN: String = "Debito con Vessa"
# Vessa lends no further: the debt stops here so a campaign can always climb out.
const LEDGER_DEBT_FLOOR: int = -20
# While the account is in debt Vessa takes the quietanza at double weight: the
# way out of debt is the same gesture, and it is quick enough to be felt.
const LEDGER_DEBT_DEPOSIT_MULTIPLIER: int = 2
const BANCO_ITEM_ORDER: Array[String] = ["favor", "pressure", "insure"]
const BANCO_ITEMS: Dictionary = {
	"favor": {"price": 3, "title": "COMPRA IL FAVORE", "text": "Favore +2."},
	"pressure": {"price": 3, "title": "PAGA LA PRESSIONE", "text": "Pressione -2."},
	"insure": {"price": 5, "title": "ASSICURA LA POSTA", "text": "Se il sigillo cede, la posta resta. Non copre la Via dell'Hybris."},
}
# Each Era the Registry asks one Denaro more for every service.
const BANCO_ERA_SURCHARGE: int = 1
# The empty-seat arc takes one step per Era: the case, the comparison of the
# traces, the copy. Each step opens an entry of its own with a short recall.
const SEAT_STEP_ERAS: Dictionary = {"case": 1, "inquiry": 2, "copy": 3}
# The last Era dismantles the apparatus, one piece per percorso and never before
# its percorso of the Era (registry era_runs). The seat copy, paid in Denari,
# takes the first one. An Era lasts at least five percorsi, so the farewell
# always comes before the last Silence.
const FINAL_ERA: int = 3
const FINAL_ERA_SCENES: Array[Array] = [["final_ledger", 1], ["final_bando", 2], ["final_copy", 3], ["departure", 4]]
const FINAL_CROWD_FAVOR: int = 2
const FINAL_VOICE_PRESSURE: int = 2

# Hold chance of the second and third strike; the first strike is the arena roll.
const SEAL_EXTRA_STRIKE_HOLD: Array[float] = [0.6, 0.45]
const SEAL_EXTRA_STRIKE_ODDS: Array[String] = ["Regge spesso", "Regge a volte"]
# While Orvo's bando is still open, every further strike that holds is worth
# this many arena gains: the bando is the reason to strike again.
const SEAL_BANDO_STRIKE_GAINS: int = 2
const RITUAL_STEP_SECONDS: float = 0.05
const RITUAL_MAX_SECONDS: float = 30.0
const QUICK_CUT_RESOLVE_BUFFER_SECONDS: float = 0.08
const QUICK_CUT_DURATION_MIN_SECONDS: float = 0.8
const QUICK_CUT_DURATION_MAX_SECONDS: float = 1.2
const QUICK_CUT_DURATION_HOLD_SECONDS: float = 1.0
const QUICK_CUT_CHANCE_ERA2: float = 0.25
const QUICK_CUT_CHANCE_ERA3: float = 0.45
const QUICK_CUT_CHANCE_ERA3_FIXED: float = 0.60
const QUICK_CUT_NO_TEXT_MAX_ERA3_FIXED: float = 0.15
const QUICK_CUT_GLITCH_CHANCE: float = 0.35
const INTERMEDIATE_PROVOCA_BONUS_TIER: int = 1
const BetCatalogScript = preload("res://scripts/content/bet_catalog.gd")
const CantastorieScript = preload("res://scripts/content/cantastorie.gd")
const BET_CASH_OUT: StringName = BetCatalogScript.BET_CASH_OUT
const BET_DOUBLE_OR_DIE_L3: StringName = BetCatalogScript.BET_DOUBLE_OR_DIE
const BET_DEBT_CHAIN: StringName = BetCatalogScript.BET_DEBT_CHAIN
const BET_BLOOD_TAX: StringName = BetCatalogScript.BET_BLOOD_TAX
const BET_CROW_PLEASER: StringName = BetCatalogScript.BET_CROW_PLEASER
const BET_LAST_BREATH: StringName = BetCatalogScript.BET_LAST_BREATH
const BET_P3_WAX_SEAL: StringName = BetCatalogScript.BET_P3_WAX_SEAL
const BET_P3_BLOOD_LEDGER: StringName = BetCatalogScript.BET_P3_BLOOD_LEDGER
const BET_P3_DEBT_MIRROR: StringName = BetCatalogScript.BET_P3_DEBT_MIRROR
const BET_P3_CROWD_FEAST: StringName = BetCatalogScript.BET_P3_CROWD_FEAST
const BET_P3_LAST_WAGER: StringName = BetCatalogScript.BET_P3_LAST_WAGER
const BET_P3_RED_VERDICT: StringName = BetCatalogScript.BET_P3_RED_VERDICT
const BET_P3_CHAIN_OATH: StringName = BetCatalogScript.BET_P3_CHAIN_OATH
const BET_P3_TITHE_OF_BONE: StringName = BetCatalogScript.BET_P3_TITHE_OF_BONE
const BET_P3_GLORY_TAX: StringName = BetCatalogScript.BET_P3_GLORY_TAX
const BET_P3_MERCY_BAIT: StringName = BetCatalogScript.BET_P3_MERCY_BAIT
const BET_P3_SILENCE_BRIBE: StringName = BetCatalogScript.BET_P3_SILENCE_BRIBE
const BET_P3_FINAL_APPLAUSE: StringName = BetCatalogScript.BET_P3_FINAL_APPLAUSE
const BET_P3_LIE_MERCY: StringName = BetCatalogScript.BET_P3_LIE_MERCY
const BET_P3_LIE_DEBT: StringName = BetCatalogScript.BET_P3_LIE_DEBT
const BET_P3_LIE_APPLAUSE: StringName = BetCatalogScript.BET_P3_LIE_APPLAUSE
const ArenaThemes = preload("res://data/arena_themes.gd")
const SmokeDriverScript = preload("res://scripts/systems/run/smoke_driver.gd")
const FlowWatchdogScript = preload("res://scripts/systems/run/flow_watchdog.gd")
const BetSystemScript = preload("res://scripts/systems/run/bet_system.gd")
const BettingPolicyScript = preload("res://scripts/systems/run/betting_policy.gd")
const BettingPayloadFactoryScript = preload("res://scripts/systems/run/betting_payload_factory.gd")
const ScarSystemScript = preload("res://scripts/systems/run/scar_system.gd")
const OutcomeSystemScript = preload("res://scripts/systems/run/outcome_system.gd")
const ScarPolicyScript = preload("res://scripts/systems/run/scar_policy.gd")
const RunUiPayloadScript = preload("res://scripts/ui/run_ui_payload.gd")

const LEVEL3_BET_BEHAVIOR: Dictionary[StringName, StringName] = BetCatalogScript.LEVEL3_BET_BEHAVIOR
const LEVEL3_PACT_UNLOCKS: Dictionary[StringName, StringName] = BetCatalogScript.LEVEL3_PACT_UNLOCKS
const SaveSystemScript = preload("res://scripts/systems/run/save_system.gd")
const SaveContinueBoundaryScript = preload("res://scripts/systems/run/save_continue_boundary.gd")
const RunSaveBoundaryHelperScript = preload("res://scripts/systems/run/run_save_boundary_helper.gd")
const RunSaveFlowStepContractScript = preload("res://scripts/contracts/run_save_flow_step_contract.gd")
const RunFlowExecutorScript = preload("res://scripts/systems/run/run_flow_executor.gd")
const RunFlowExecutorHooksScript = preload("res://scripts/systems/run/run_flow_executor_hooks.gd")
const RunFlowCatalogScript = preload("res://scripts/systems/run/run_flow_catalog.gd")
const RequestRouterScript = preload("res://scripts/systems/run/request_router.gd")
const RunEndPayloadBuilderScript = preload("res://scripts/systems/run/run_end_payload_builder.gd")
const RunArenaThemePolicyScript = preload("res://scripts/systems/run/run_arena_theme_policy.gd")
const RunUiPayloadFactoryScript = preload("res://scripts/systems/run/run_ui_payload_factory.gd")
const RunRegisterAnnotationPolicyScript = preload("res://scripts/systems/run/run_register_annotation_policy.gd")
const LanguagesScript = preload("res://assets/i18n/languages.gd")

const CORRUPTION_MAX: int = 100
# October 2026 rebalance (A): Corruzione is no longer a hidden accumulator. It is
# read off the visible Segni, on the scale the finale rules already use
# (data/ending_rules.gd: 5 tainted, 8 corrupt, 10 damned), so 2/3/4 Segni.
const CORRUPTION_PER_SEGNO: int = 3
const SCAR_DOUBLE_BASE_CHANCES: Array[float] = [0.10, 0.20, 0.35, 0.50]
const SCAR_PACT_BASE_MIN: float = 0.25
const SCAR_PACT_BASE_MAX: float = 0.55
const SCAR_PACT_STEP: float = 0.05
const SCAR_VOLATILITY_SHIFT_CAP: int = 3

const CONDANNA_NON_MI_FERMERO: StringName = &"CONDANNA_NON_MI_FERMERO"
const CONDANNA_ANCORA: StringName = &"CONDANNA_ANCORA"
const CONDANNA_FINCHE_REGGE: StringName = &"CONDANNA_FINCHE_REGGE"
const CONDANNA_NON_DOVEVO_PROVARCI: StringName = &"CONDANNA_NON_DOVEVO_PROVARCI"
const CONDANNA_FIRMATO: StringName = &"CONDANNA_FIRMATO"
const CONDANNA_SAPEVO_COSA_STAVO_FACENDO: StringName = &"CONDANNA_SAPEVO_COSA_STAVO_FACENDO"
const CONDANNA_L_HO_ACCETTATO: StringName = &"CONDANNA_L_HO_ACCETTATO"
const CONDANNA_ERA_IL_PREZZO: StringName = &"CONDANNA_ERA_IL_PREZZO"
const CONDANNA_SO_COME_FINISCE: StringName = &"CONDANNA_SO_COME_FINISCE"
const CONDANNA_NON_OGGI: StringName = &"CONDANNA_NON_OGGI"
const CONDANNA_HO_VISTO_ABBASTANZA: StringName = &"CONDANNA_HO_VISTO_ABBASTANZA"
const CONDANNA_MI_SONO_FERMATO: StringName = &"CONDANNA_MI_SONO_FERMATO"
const CONDANNA_E_FINITA_COSI: StringName = &"CONDANNA_E_FINITA_COSI"
const CONDANNA_NON_ABBASTANZA: StringName = &"CONDANNA_NON_ABBASTANZA"
const CONDANNA_TROPPO_TARDI: StringName = &"CONDANNA_TROPPO_TARDI"
const CONDANNA_NON_E_COLPA_LORO: StringName = &"CONDANNA_NON_E_COLPA_LORO"
const CONDANNA_RICORDATO: StringName = &"CONDANNA_RICORDATO"
const CONDANNA_VISTO_DAL_PUBBLICO: StringName = &"CONDANNA_VISTO_DAL_PUBBLICO"
const CONDANNA_IL_TUO_NOME: StringName = &"CONDANNA_IL_TUO_NOME"
const CONDANNA_NON_SARA_L_ULTIMA: StringName = &"CONDANNA_NON_SARA_L_ULTIMA"
const CONDANNA_REGISTRO_COMPROMISSIONE: StringName = &"CONDANNA_REGISTRO_COMPROMISSIONE"
const CONDANNA_REGISTRO_ASCESA: StringName = &"CONDANNA_REGISTRO_ASCESA"
const CONDANNA_REGISTRO_CONSUMO: StringName = &"CONDANNA_REGISTRO_CONSUMO"
const CONDANNA_REGISTRO_PATTERN: StringName = &"CONDANNA_REGISTRO_PATTERN"

const AUDIENCE_SCORE_MIN: int = -5
const AUDIENCE_SCORE_MAX: int = 5
const AUDIENCE_ATTENTION_THRESHOLD: int = 3
const AUDIENCE_CASHOUT_DISABLE_THRESHOLD: int = -3
const AUDIENCE_CASHOUT_PENALTY_THRESHOLD: int = 0
const AUDIENCE_CASHOUT_PENALTY_MULTIPLIER: float = 0.8
const AUDIENCE_PRESSURE_MAX: int = 5
const AUDIENCE_PRESSURE_PENALTY_THRESHOLD: int = 2
const AUDIENCE_PRESSURE_PENALTY_STEP: float = 0.05
const AUDIENCE_CONTEXT_PACT_SIGNED: StringName = &"PACT_SIGNED"
const AUDIENCE_CONTEXT_GESTURE_CHOSEN: StringName = &"GESTURE_CHOSEN"
const AUDIENCE_CONTEXT_CASH_OUT: StringName = &"CASH_OUT"
const AUDIENCE_CONTEXT_CONTINUE: StringName = &"CONTINUE"
const AUDIENCE_CONTEXT_RUN_LOSS: StringName = &"RUN_LOSS"
const AUDIENCE_MOOD_FURY: StringName = &"FURY"
const AUDIENCE_MOOD_COLD: StringName = &"COLD"
const AUDIENCE_MOOD_DELIRIUM: StringName = &"DELIRIUM"
const AUDIENCE_POOL_SAFE: Array[String] = [
	"La gradinata si quieta: il Registro vede prudenza.",
	"Trattieni il gesto. L'arena concede ancora margine.",
	"Non cercano vanto: aspettano se saprai durare.",
]
const AUDIENCE_POOL_MID: Array[String] = [
	"La folla resta sospesa tra misura e sfida.",
	"Ogni sguardo chiede se terrai il passo.",
]
const AUDIENCE_POOL_HIGH: Array[String] = [
	"La gradinata batte ferro: vuole vederti oltre.",
	"Il rischio sale e il Registro non distoglie gli occhi.",
	"Se cedi ora, il silenzio pesera piu della ferita.",
]

const AUDIENCE_PHRASES: Dictionary = {
	"FURY": [
		"La gradinata rifiuta la tua uscita.",
		"Ogni passo indietro diventa accusa.",
		"Il brusio non concede riparo.",
		"Non ti credono degno di chiudere il patto.",
		"Vogliono vedere il conto saldato in arena.",
		"Qui la cautela viene letta come debito.",
		"Il Registro sente una folla senza indulgenza.",
		"Se esiti, la pressione ti stringe.",
		"Per loro sei garanzia, non campione.",
		"La folla in furia pretende una caduta registrata.",
	],
	"COLD": [
		"Ti osservano e aspettano l'errore.",
		"Il silenzio pesa più dell'acciaio.",
		"Non applaudono, registrano.",
		"Nessun calore, solo misura.",
		"Ti seguono senza pietà né favore.",
		"Ogni mossa apre un conto.",
		"Nessun grido, solo occhi fissi.",
		"Ti concedono spazio, non rispetto.",
		"Il pubblico calcola, non parteggia.",
		"L'arena ti pesa addosso.",
	],
	"DELIRIUM": [
		"Ti vogliono oltre il limite, senza ritorno.",
		"Ogni colpo chiede di più.",
		"Non cercano vittoria: cercano il prezzo.",
		"Ti spingono al gesto che lascia segno.",
		"Se rallenti, ti strappano la gloria.",
		"Il delirio ti brucia addosso.",
		"Vogliono che tu rischi tutto, ora.",
		"La folla chiama sangue, non prudenza.",
		"Ti alzano in alto per pesare la caduta.",
		"Il tuo nome urla, ma il prezzo sale.",
	],
}

func _flow_log(tag: String, details: String = "") -> void:
	_flow_logger.log(tag, details)

func _smoke_mark(tag: String) -> void:
	if OS.has_environment("GALLICUS_SMOKE_SCENARIO"):
		print("SMOKE:MILESTONE=" + tag)

func _smoke_mark_kv(tag: String, key: String, value: String) -> void:
	if OS.has_environment("GALLICUS_SMOKE_SCENARIO"):
		print("SMOKE:MILESTONE=" + tag + " " + key + "=" + value)
const AUDIENCE_CONTEXT_PHRASES: Dictionary = {
	AUDIENCE_CONTEXT_PACT_SIGNED: {
		AUDIENCE_MOOD_FURY: [
			"Hai firmato. Ora non ti vogliono intero.",
			"Il patto ti lega. La folla annusa il sangue.",
			"Hai segnato il destino. Ti vogliono a terra.",
			"Firma fatta. Aspettano il tuo crollo.",
		],
		AUDIENCE_MOOD_COLD: [
			"Il patto è inciso. Ti misurano.",
			"Hai firmato. Nessuno ti dà tregua.",
			"La firma pesa. Il pubblico resta in giudizio.",
			"Patto chiuso. L'arena ti osserva.",
		],
		AUDIENCE_MOOD_DELIRIUM: [
			"Hai firmato forte. L'arena vuole vedere.",
			"Il patto accende la folla. Spingi ora.",
			"Firma e alza il rischio. Ti chiedono il salto.",
			"La folla ti vuole oltre. La firma è l'inizio.",
		],
	},
	AUDIENCE_CONTEXT_GESTURE_CHOSEN: {
		AUDIENCE_MOOD_FURY: [
			"Il tuo gesto li irrita. Ora vogliono il prezzo.",
			"Hai mostrato il fianco. Ti puniscono col silenzio.",
			"Un gesto non basta. Vogliono vederti cedere.",
			"Ti sei esposto. Ti vogliono spezzare.",
		],
		AUDIENCE_MOOD_COLD: [
			"Un gesto segnato, il debito resta.",
			"Il gesto è registrato. La pressione è cambiata.",
			"Il gesto pesa poco. La folla resta ferma.",
			"Scelta fatta. Ti valutano senza voce.",
		],
		AUDIENCE_MOOD_DELIRIUM: [
			"Hai scelto il gesto. Ora spingono di più.",
			"La folla ti segue. Vogliono il prossimo strappo.",
			"Il gesto accende l'arena. Ti vogliono oltre.",
			"Hai mosso la folla. Non fermarti ora.",
		],
	},
	AUDIENCE_CONTEXT_CASH_OUT: {
		AUDIENCE_MOOD_FURY: [
			"Ti sei fermato. Troppo presto per essere pulito.",
			"Incassi e scappi. Non ti lasciano respirare.",
			"Ti sei tirato indietro. La folla non dimentica.",
			"Hai scelto l'uscita. La folla ti mette il conto.",
		],
		AUDIENCE_MOOD_COLD: [
			"Incassi e vai. Il giudizio resta.",
			"Ti fermi qui. Nessuno ti segue.",
			"Hai chiuso la mano. Il silenzio pesa.",
			"Incasso preso. Il pubblico non si muove.",
		],
		AUDIENCE_MOOD_DELIRIUM: [
			"Ti fermi mentre urlano. Ora è delusione.",
			"Hai spento la corsa. La folla voleva il salto.",
			"Incassi mentre vogliono di più. Ti giudicano.",
			"Ti sei fermato in alto. Ti lasciano cadere.",
		],
	},
	AUDIENCE_CONTEXT_CONTINUE: {
		AUDIENCE_MOOD_FURY: [
			"Hai scelto di restare. Non chiamarla coraggio.",
			"Continui. Ora ti vogliono sanguinare.",
			"Resti dentro. La folla pretende il tuo errore.",
			"Hai rifiutato l'uscita. Ti puniscono con occhi feroci.",
		],
		AUDIENCE_MOOD_COLD: [
			"Resti. Nessuno ti salva.",
			"Hai scelto di continuare. L'arena prende nota.",
			"Rimani. Il pubblico ti pesa addosso.",
			"Continui. Nessun applauso, solo attesa.",
		],
		AUDIENCE_MOOD_DELIRIUM: [
			"Continui. La folla vuole il prossimo taglio.",
			"Ti spingi avanti. L'arena grida il rischio.",
			"Hai rilanciato. Ora vogliono il colpo finale.",
			"Resti dentro. Ti chiedono l'eccesso.",
		],
	},
	AUDIENCE_CONTEXT_RUN_LOSS: {
		AUDIENCE_MOOD_FURY: [
			"Così finisci. La folla non ti piange.",
			"Sei caduto. Ti volevano in ginocchio.",
			"È finita. Il pubblico prende il tuo nome.",
			"Perduto. Il loro giudizio resta addosso.",
		],
		AUDIENCE_MOOD_COLD: [
			"Sei crollato. Nessun suono.",
			"Fine della corsa. Il silenzio resta.",
			"Caduta secca. Il pubblico non reagisce.",
			"È finita. Solo occhi fermi.",
		],
		AUDIENCE_MOOD_DELIRIUM: [
			"Sei caduto. Hanno avuto il sangue.",
			"Fine violenta. La folla ha ciò che voleva.",
			"Hai perso. L'arena resta accesa.",
			"Caduta finale. Hanno avuto il rischio.",
		],
	},
}
const AUDIENCE_CONTEXT_PHRASES_HARSH: Dictionary = {
	AUDIENCE_CONTEXT_PACT_SIGNED: {
		AUDIENCE_MOOD_FURY: [
			"Hai firmato male. Ora ti vogliono spezzato.",
		],
		AUDIENCE_MOOD_COLD: [
			"Firma asciutta. Ti contano come errore.",
		],
		AUDIENCE_MOOD_DELIRIUM: [
			"Hai firmato troppo forte. Ora vogliono la tua rovina.",
		],
	},
	AUDIENCE_CONTEXT_GESTURE_CHOSEN: {
		AUDIENCE_MOOD_FURY: [
			"Un gesto debole. Ora ti strappano il rispetto.",
		],
		AUDIENCE_MOOD_COLD: [
			"Il gesto è sterile. Ti tengono in debito.",
		],
		AUDIENCE_MOOD_DELIRIUM: [
			"Il gesto li accende, ma chiedono il crollo.",
		],
	},
	AUDIENCE_CONTEXT_CASH_OUT: {
		AUDIENCE_MOOD_FURY: [
			"Hai incassato per paura. Ora paghi doppio.",
		],
		AUDIENCE_MOOD_COLD: [
			"Incasso facile. Il silenzio ti pesa addosso.",
		],
		AUDIENCE_MOOD_DELIRIUM: [
			"Hai spento il delirio. Ora ti chiedono sangue.",
		],
	},
	AUDIENCE_CONTEXT_CONTINUE: {
		AUDIENCE_MOOD_FURY: [
			"Continui per orgoglio. Ti vogliono in ginocchio.",
		],
		AUDIENCE_MOOD_COLD: [
			"Continui. Nessuno ti deve niente.",
		],
		AUDIENCE_MOOD_DELIRIUM: [
			"Continui e li nutri. Vogliono il tuo errore.",
		],
	},
	AUDIENCE_CONTEXT_RUN_LOSS: {
		AUDIENCE_MOOD_FURY: [
			"Hai perso come volevano. Non ti lasciano il nome.",
		],
		AUDIENCE_MOOD_COLD: [
			"Caduta nuda. Nessuno ti ricorda.",
		],
		AUDIENCE_MOOD_DELIRIUM: [
			"Sei crollato. Hanno avuto il sacrificio.",
		],
	},
}

const SCAR_OPEN_WOUND: StringName = &"OPEN_WOUND"
const SCAR_CRACKED_BONES: StringName = &"CRACKED_BONES"
const SCAR_SHAME_MARK: StringName = &"SHAME_MARK"
const SCAR_RUSTED_ARMOR: StringName = &"RUSTED_ARMOR"
const SCAR_DEBT_BRAND: StringName = &"DEBT_BRAND"
const SCAR_ONE_EYE: StringName = &"ONE_EYE"
const TAG_BLOOD: StringName = &"BLOOD"
const TAG_EGO: StringName = &"EGO"
const TAG_SOCIAL: StringName = &"SOCIAL"

const RISK_HEAVY_PRESSURE: StringName = &"HEAVY_PRESSURE"
const RISK_EDGE_BALANCE: StringName = &"EDGE_BALANCE"
const RISK_CROWD_PRESSURE: StringName = &"CROWD_PRESSURE"
const RISK_SEVERE_JUDGMENT: StringName = &"SEVERE_JUDGMENT"
const RISK_VOLATILE_RECORD: StringName = &"VOLATILE_RECORD"
const SPECIAL_ARENA_SILENCE: StringName = &"ARENA_OF_SILENCE"
const SPECIAL_ARENA_ASH: StringName = &"ARENA_OF_ASH"
const SPECIAL_ARENA_DISPREZZO: StringName = &"ARENA_DISPREZZO"
const SPECIAL_ARENA_VERGOGNA: StringName = &"ARENA_VERGOGNA"
const ESCALATION_MAX: int = 10
# Loop 2026-10: a percorso has a visible limit, the posta grows with each held
# seal and the quietanza is open after every response.
const PERCORSO_MAX_ARENAS: int = 7
const STAKE_GESTURE_CHALLENGE_BONUS: int = 2
const STAKE_GESTURE_BOW_PENALTY: int = 1
const STAKE_DEPTH_BONUS: int = 1
# Il bando di Orvo (ottobre 2026): every percorso opens with a quota of Gloria
# to bank by a given arena. Closing it pays Denari, makes the stands cheer at
# the next percorso and climbs one step of a visible ladder; the steps pay out
# the racconti and, every third step, a sealed page of pacts. A quietanza under
# the quota pays as usual: missing the bando costs only the step.
const BANDO_LADDER: Array[int] = [10, 12, 14, 17, 20, 23, 26, 29, 32, 35, 38, 42]
const BANDO_FIRST_DEADLINE: int = 4
const BANDO_STEPS_PER_EXTRA_ARENA: int = 3
const BANDO_DENARI: int = 5
const BANDO_ACCLAIM_FAVOR: int = 2
const BANDO_PACT_STEPS: Dictionary = {
	CONDANNA_ANCORA: 3,
	CONDANNA_MI_SONO_FERMATO: 6,
	CONDANNA_NON_DOVEVO_PROVARCI: 9,
}
# The first signed pages are the base book: the Registry offers them from the
# first arena, so a newcomer always has a page between prudence and hybris.
const BASE_PACT_UNLOCKS: Array[StringName] = [CONDANNA_FIRMATO]
# La catena: arena seals held in a row this percorso multiply what the next
# held seal puts in posta (index = its place in the chain, capped). A broken
# seal resets it; the extra strikes of one arena are a single link.
const SEAL_CHAIN_MULTIPLIERS: Array[float] = [1.0, 1.0, 1.5, 2.0, 3.0]
# Percorsi shorter than this many responses are not evidence for the Registry.
const REGISTRY_EVIDENCE_MIN_ARENAS: int = 2
const ESCALATION_HIGH_THRESHOLD: int = 6
const SCAR_REFUSE_CASHOUT_THRESHOLD: int = 3
const UNLOCK_REGISTRY_PRECEDENT: StringName = &"registry_precedent"
const LIBERTY_THRESHOLD: int = 8
const MORAL_THRESHOLD: int = 8
const FALL_THRESHOLD: int = 5
# Registry closings read only what the player sees (October 2026 rebalance, E):
# Segni, the Gloria banked and Vessa's account.
const SEGNI_COMPROMISE_THRESHOLD: int = 4
const GLORY_FINAL_THRESHOLD: int = 40
const SCARS_FINAL_THRESHOLD: int = 3
const MIN_BETS_FOR_SENTENCE: int = 3
const REGISTRY_PRESSURE_GLORY_WEIGHT: float = 0.25
const REGISTRY_PRESSURE_CORRUPTION_WEIGHT: float = 0.75
const REGISTER_ENDING_CORRUPTION: String = "ending_corruption"
const REGISTER_ENDING_GLORY: String = "ending_glory"
const REGISTER_ENDING_SCARS: String = "ending_scars"
const REGISTER_ENDING_PATTERN: String = "ending_pattern"
const ENDING_TO_ACHIEVEMENT_CONDANNA: Dictionary = {
	REGISTER_ENDING_CORRUPTION: CONDANNA_REGISTRO_COMPROMISSIONE,
	REGISTER_ENDING_GLORY: CONDANNA_REGISTRO_ASCESA,
	REGISTER_ENDING_SCARS: CONDANNA_REGISTRO_CONSUMO,
	REGISTER_ENDING_PATTERN: CONDANNA_REGISTRO_PATTERN,
}
const ENDING_TO_ARCHIVE_ENTRY: Dictionary = {
	REGISTER_ENDING_CORRUPTION: "archive_corruption_case",
	REGISTER_ENDING_GLORY: "archive_glory_case",
	REGISTER_ENDING_SCARS: "archive_scars_case",
	REGISTER_ENDING_PATTERN: "archive_pattern_case",
}
const SCAR_RISK_ESCALATION_THRESHOLD: int = 7
const SCAR_MIN_ARENA_INTERVAL: int = 1
const REGISTER_POOL_PROVISIONAL: Array[String] = [
	"Fascicolo aggiornato. Valutazione sospesa.",
	"Atto registrato. Campione insufficiente.",
	"Dati acquisiti. Analisi in corso.",
	"Aggiornamento completato. Nessuna conclusione emessa.",
	"Il soggetto resta in osservazione.",
	"Archiviazione parziale. Raccolta incompleta.",
	"Evento conforme. Interpretazione rinviata.",
	"Nuova evidenza inserita. Profilo non definito.",
	"Registrazione valida. Sentenza non autorizzata.",
	"Traiettoria non stabilizzata. Attendere ulteriori eventi.",
	"Documento acquisito. Il Registro non conclude.",
	"Pattern non consolidato. Prosecuzione richiesta.",
]
const REGISTER_POOL_FINAL_CORRUPTION: Array[String] = [
	"Soglia di deviazione superata. Fascicolo chiuso.",
	"Corruzione confermata. Archiviazione definitiva.",
	"Indice di compromissione: critico. Sentenza emessa.",
	"Integrità del soggetto: insufficiente. Caso concluso.",
	"Deriva irreversibile rilevata. Il Registro conclude.",
	"Evidenza prevalente: debito. Fascicolo definito.",
	"Profilo compromesso. Non sono richiesti ulteriori dati.",
	"Scostamento oltre limite. Atto finale registrato.",
]
const REGISTER_POOL_FINAL_GLORY: Array[String] = [
	"Indice di gloria: eccedente. Fascicolo chiuso.",
	"Rilevanza confermata. Archiviazione definitiva.",
	"Profilo di eccezione registrato. Sentenza emessa.",
	"Valore del soggetto: determinato. Caso concluso.",
	"Evidenza prevalente: ascesa. Il Registro conclude.",
	"Traccia storica sufficiente. Fascicolo definito.",
	"Comportamento coerente con grandezza. Atto finale registrato.",
	"Risultato consolidato. Non sono richiesti ulteriori dati.",
]
const REGISTER_POOL_FINAL_SCARS: Array[String] = [
	"Danno permanente rilevato. Fascicolo chiuso.",
	"Cicatrici critiche registrate. Archiviazione definitiva.",
	"Stato del soggetto: degradato. Sentenza emessa.",
	"Accumulo irreversibile. Caso concluso.",
	"Integrità fisica compromessa. Il Registro conclude.",
	"Evidenza prevalente: consumo. Fascicolo definito.",
	"Segni sufficienti. Non sono richiesti ulteriori dati.",
	"Profilo stabilizzato su consumo. Atto finale registrato.",
]
const REGISTER_POOL_FINAL_PATTERN: Array[String] = [
	"Campione minimo raggiunto. Fascicolo chiuso.",
	"Pattern confermato. Archiviazione definitiva.",
	"Coerenza comportamentale stabilita. Sentenza emessa.",
	"Traiettoria consolidata. Caso concluso.",
	"Dati sufficienti per definizione. Il Registro conclude.",
	"Ripetizione significativa rilevata. Fascicolo definito.",
	"Profilo determinato per frequenza. Atto finale registrato.",
	"Analisi completata. Non sono richiesti ulteriori dati.",
]
const IRREVERSIBLE_BET_IDS: Array[StringName] = [
	BET_DOUBLE_OR_DIE_L3,
	BET_LAST_BREATH,
	BET_DEBT_CHAIN,
	BET_BLOOD_TAX,
]
const SCAR_TRIGGER_IRREVERSIBLE_BET: StringName = &"IRREVERSIBLE_BET"
const SCAR_TRIGGER_REFUSED_CLOSURE: StringName = &"REFUSED_CLOSURE"
const SCAR_TRIGGER_RISK_THRESHOLD: StringName = &"RISK_THRESHOLD"
const SCAR_EVENT_IRREVERSIBLE_PACT: StringName = &"SCAR_EVENT_IRREVERSIBLE_PACT"
const SCAR_EVENT_REFUSED_CLOSURE: StringName = &"SCAR_EVENT_REFUSED_CLOSURE"
const SCAR_EVENT_RISK_THRESHOLD: StringName = &"SCAR_EVENT_RISK_THRESHOLD"

const PACT_OUTCOME_UNKNOWN: int = 0
const PACT_OUTCOME_WIN: int = 1
const PACT_OUTCOME_LOSS: int = 2

class PactLogEntry:
	var bet_id: StringName = &""
	var bet_name: String = ""
	var arena_index: int = 0
	var outcome: int = PACT_OUTCOME_UNKNOWN

	func to_dict() -> Dictionary:
		return {
			"bet_id": String(bet_id),
			"bet_name": bet_name,
			"arena_index": arena_index,
			"outcome": outcome,
		}

class Scar:
	var id: StringName = &""
	var origin: String = ""
	var trigger: StringName = &""
	var arena_index: int = 0
	var escalation_level: int = 0

	func to_dict() -> Dictionary:
		return {
			"id": String(id),
			"origin": origin,
			"trigger": String(trigger),
			"arena_index": arena_index,
			"escalation_level": escalation_level,
		}

	static func from_dict(value: Dictionary) -> Scar:
		var scar: Scar = Scar.new()
		scar.id = StringName(str(value.get("id", "")))
		scar.origin = str(value.get("origin", ""))
		scar.trigger = StringName(str(value.get("trigger", "")))
		scar.arena_index = int(value.get("arena_index", 0))
		scar.escalation_level = int(value.get("escalation_level", 0))
		return scar

class RegisterState:
	const FLOW_PHASE_STABLE: StringName = &"STABLE"
	const FLOW_PHASE_ATTRITO: StringName = &"ATTRITO"
	const FLOW_PHASE_DERIVA: StringName = &"DERIVA"
	const FLOW_PHASE_MEMORIA: StringName = &"MEMORIA"
	const FLOW_PHASE_SOSPENSIONE: StringName = &"SOSPENSIONE"
	const DERIVA_REFUSED_CLOSURE_THRESHOLD: int = 2
	const DERIVA_SCAR_THRESHOLD: int = 2
	const MEMORIA_REFUSED_CLOSURE_THRESHOLD: int = 3
	const MEMORIA_SCAR_THRESHOLD: int = 3
	const MEMORIA_RISK_THRESHOLD: int = 6
	const SOSPENSIONE_REFUSED_CLOSURE_THRESHOLD: int = 4
	const SOSPENSIONE_SCAR_THRESHOLD: int = 4
	const SOSPENSIONE_RISK_THRESHOLD: int = 7

	var scar_events_recorded: int = 0
	var run_end_events_recorded: int = 0
	var last_annotation_text: String = ""
	var introduced_after_irreversible_choice: bool = false
	var felix_precedent_emitted: bool = false
	var flow_phase: StringName = FLOW_PHASE_STABLE
	var _annotation_policy: RunRegisterAnnotationPolicy = RunRegisterAnnotationPolicyScript.new()

	func _update_flow_phase(metrics: Dictionary) -> void:
		var irreversible_count: int = int(metrics.get("irreversible_scar_count", 0))
		var refused_count: int = int(metrics.get("refused_closure_count", 0))
		var risk_threshold_count: int = int(metrics.get("risk_threshold_scar_count", 0))
		var scar_count: int = int(metrics.get("scar_count", 0))
		var max_escalation: int = int(metrics.get("max_escalation", 0))
		if irreversible_count < 1:
			flow_phase = FLOW_PHASE_STABLE
			return
		if refused_count < 1:
			flow_phase = FLOW_PHASE_STABLE
			return
		if scar_count < 1:
			flow_phase = FLOW_PHASE_STABLE
			return

		flow_phase = FLOW_PHASE_ATTRITO
		if refused_count < DERIVA_REFUSED_CLOSURE_THRESHOLD:
			return
		if scar_count < DERIVA_SCAR_THRESHOLD:
			return
		if risk_threshold_count < 1:
			return

		flow_phase = FLOW_PHASE_DERIVA
		if refused_count < MEMORIA_REFUSED_CLOSURE_THRESHOLD:
			return
		if scar_count < MEMORIA_SCAR_THRESHOLD:
			return
		if max_escalation < MEMORIA_RISK_THRESHOLD:
			return

		flow_phase = FLOW_PHASE_MEMORIA
		if refused_count < SOSPENSIONE_REFUSED_CLOSURE_THRESHOLD:
			return
		if scar_count < SOSPENSIONE_SCAR_THRESHOLD:
			return
		if max_escalation < SOSPENSIONE_RISK_THRESHOLD:
			return

		flow_phase = FLOW_PHASE_SOSPENSIONE

	func record_scar_annotation(scar_id: StringName, _arena_index: int, metrics: Dictionary) -> Dictionary:
		_update_flow_phase(metrics)
		if introduced_after_irreversible_choice:
			return {}
		if scar_id != SCAR_EVENT_IRREVERSIBLE_PACT:
			return {}
		scar_events_recorded += 1
		introduced_after_irreversible_choice = true
		last_annotation_text = _annotation_policy.build_register_annotation_text("SCAR_APPLIED", {
			"flow_phase": String(flow_phase),
		})
		return {
			"text": last_annotation_text,
			"duration": 1.2,
			"blocking": true,
			"flow_phase": String(flow_phase),
		}

	func record_run_end_annotation(reason: String, scar_count: int, metrics: Dictionary) -> Dictionary:
		_update_flow_phase(metrics)
		if not introduced_after_irreversible_choice:
			return {}
		run_end_events_recorded += 1
		var emit_reason: String = reason
		if emit_reason.strip_edges() == "":
			emit_reason = "unknown"
		last_annotation_text = _annotation_policy.build_register_annotation_text("RUN_END", {
			"flow_phase": String(flow_phase),
			"emit_reason": emit_reason,
			"scar_count": scar_count,
			"felix_precedent_emitted": felix_precedent_emitted,
		})
		if flow_phase == FLOW_PHASE_MEMORIA and not felix_precedent_emitted:
			felix_precedent_emitted = true
		return {
			"text": last_annotation_text,
			"duration": 1.4,
			"blocking": true,
			"flow_phase": String(flow_phase),
		}

class ArenaResult:
	var won: bool = false
	var condemnation_flag: bool = false
	var notes: Array[StringName] = []

const ARCH_DEBT: StringName = &"DEBT"
const ARCH_EGO: StringName = &"EGO"
const ARCH_TIME: StringName = &"TIME"

const LEVEL3_BETS: Array[Dictionary] = BetCatalogScript.LEVEL3_BETS

const LYING_PACT_REVEALS: Dictionary = {
	BET_P3_LIE_MERCY: "VERITÀ: La folla pretende spettacolo: ogni esitazione si paga.",
	BET_P3_LIE_DEBT: "VERITÀ: Il debito si rinnova: ciò che prendi oggi lo restituisci domani.",
	BET_P3_LIE_APPLAUSE: "VERITÀ: L'applauso è una trappola: più ti esaltano, più ti consumano.",
}

const LEVEL3_RISK_PROFILES: Array[Dictionary] = [
	{
		"id": RISK_HEAVY_PRESSURE,
		"name": "PRESSIONE PESANTE",
		"desc": "Scambi lunghi e Registro piu severo.",
		"win_mod": -0.05,
		"pressure_mod": 0.12,
		"weight": 3,
	},
	{
		"id": RISK_EDGE_BALANCE,
		"name": "EQUILIBRIO TESO",
		"desc": "Esito piu netto: o pulito o disastroso.",
		"win_mod": 0.05,
		"pressure_mod": 0.08,
		"weight": 3,
	},
	{
		"id": RISK_CROWD_PRESSURE,
		"name": "PRESSIONE DELLA FOLLA",
		"desc": "La folla aumenta l'attrito della sentenza.",
		"win_mod": -0.02,
		"pressure_mod": 0.16,
		"weight": 3,
	},
	{
		"id": RISK_SEVERE_JUDGMENT,
		"name": "GIUDIZIO SEVERO",
		"desc": "Condanne piu dure.",
		"win_mod": -0.08,
		"pressure_mod": 0.1,
		"weight": 2,
	},
	{
		"id": RISK_VOLATILE_RECORD,
		"name": "REGISTRO VOLATILE",
		"desc": "Volatilita estrema.",
		"win_mod": 0.0,
		"pressure_mod": 0.0,
		"weight": 2,
	},
]

@export var bet_coward_glory_reward: int = 1
@export var bet_pure_reserve_bonus: int = 30

const BET_COWARD: String = "COWARD"
const BET_PURE_BLOOD: String = "PURE_BLOOD"
const BET_DOUBLE_OR_DIE: String = String(BetCatalogScript.BET_DOUBLE_OR_DIE)
const SCAR_OPEN_WOUND_ADVERSE_COST: int = 20

var run: Dictionary = {
	"arena_index": 0,
	"corruption": 0,
	"upgrades": {},
}

var _arena: Node
var _waiting_for_bet: bool = false
var _waiting_for_push_luck: bool = false
var _waiting_for_intermediate_choice: bool = false
var _run_failed_emitted: bool = false
var _run_ended_emitted: bool = false
var _meta_unlock_emitted_this_run: bool = false
var _end_run_meta_emitted: bool = false
var _is_game_over: bool = false
var _phase: RunPhase = RunPhase.NONE
var _gameplay_phase: RunPhase = RunPhase.PREP
var _has_started_run: bool = false
var _modal_lock_count: int = 0
var _arena_suspended: bool = false
var _arena_visual_only: bool = false
var _resolving_arena: bool = false
var _resolving_ritual: bool = false
var _pact_sealed_sequence_id: int = 0
var _resolve_ritual_sequence_id: int = 0
var _resolve_ritual_reward_applied: bool = false
var _ritual_advance_pact_requested: bool = false
var _ritual_advance_resolve_requested: bool = false
var _seal_strike_count: int = 0
var _seal_extra_strikes_held: int = 0
var _seal_pending_result: ArenaResult = null
var _seal_awaiting_scar_choice: bool = false
var _seal_hold_until_seconds: float = 0.0
var _resolve_ritual_elapsed_seconds: float = 0.0
var _run_state: RunState = RunState.new()
var _save_system: SaveSystem = SaveSystemScript.new()
var _save_continue_boundary: SaveContinueBoundary = SaveContinueBoundaryScript.new()
var _save_boundary: RunSaveBoundaryHelper = RunSaveBoundaryHelperScript.new()
var _arena_theme_policy: RunArenaThemePolicy = RunArenaThemePolicyScript.new()
var _ui_payload_factory: RunUiPayloadFactory = RunUiPayloadFactoryScript.new()
var _register_state: RegisterState = null
var _level3_rng: RandomNumberGenerator = RandomNumberGenerator.new()
var _boot_valid: bool = true
var _sanity_ui_root: Node = null
var _arena_themes: RefCounted = null
var _bet_system: RunBetSystem = BetSystemScript.new()
var _betting_policy: BettingPolicy = BettingPolicyScript.new()
var _betting_payload_factory: BettingPayloadFactory = BettingPayloadFactoryScript.new()
var _scar_system: RunScarSystem = ScarSystemScript.new()
var _scar_catalog: ScarCatalog = ScarCatalog.new()
var _outcome_system: RunOutcomeSystem = OutcomeSystemScript.new()
var _runstate_kernel: RunStateKernel = RunStateKernel.new()
var _flow_executor: RunFlowExecutor = null
var _flow_event_router: RunFlowEventRouter = null
var _flow_mutation_registry: RunFlowMutationRegistry = null
var _request_router: RequestRouter = RequestRouterScript.new()
var _run_end_payload_builder: RunEndPayloadBuilder = RunEndPayloadBuilderScript.new()
var _scar_policy: ScarPolicy = ScarPolicyScript.new()
var _flow_logger: FlowLogger = FlowLogger.new()
var _phase_run_init_handler: PhaseRunInitHandler = PhaseRunInitHandler.new()
var _phase_bet_present_handler: PhaseBetPresentHandler = PhaseBetPresentHandler.new()
var _phase_intermediate_choice_handler: PhaseIntermediateChoiceHandler = PhaseIntermediateChoiceHandler.new()
var _phase_push_your_luck_handler: PhasePushYourLuckHandler = PhasePushYourLuckHandler.new()
var _phase_game_over_handler: PhaseGameOverHandler = PhaseGameOverHandler.new()
var _phase_main_menu_handler: PhaseMainMenuHandler = PhaseMainMenuHandler.new()
var _phase_handler_map: Dictionary = {}
var _session_id: String = ""
var _run_counter: int = 0
var _last_request: String = ""
var _events_wired: bool = false
var _last_phase_change_ms: int = 0
var _language_fallback_logged: bool = false
var _last_save_reject_reason: String = ""
var _last_ui_render_ms: int = 0
var _last_activity_ms: int = 0
var _watchdog_enabled: bool = true
var _registry_has_precedent: bool = false
var _registry_pressure: float = 0.0
var _registry_era: int = 0
var _registry_meta_committed_this_run: bool = false
var _closure_ending_id: StringName = &""
var _smoke: SmokeDriver = null
var _smoke_timeout_deadline_msec: int = -1
var _smoke_driver_active: bool = false
var _smoke_driver_next_tick_msec: int = -1
var _smoke_full_run_step: String = ""
var _smoke_full_run_place_bet_sent: bool = false
var _smoke_full_run_mid_choice_sent: bool = false
var _smoke_full_run_pyl_sent: bool = false
var _smoke_full_run_pact_advance_sent: bool = false
var _smoke_full_run_resolve_advance_sent: bool = false
var _smoke_core_completed_runs: int = 0
var _smoke_keyboard_last_input_msec: int = 0
var _flow_watchdog: FlowWatchdog = FlowWatchdogScript.new()
var _flow_diagnostics: FlowDiagnostics = FlowDiagnostics.new()
var _finale_builder: FinaleBuilder = FinaleBuilder.new()

const WATCHDOG_STALL_MS: int = 6000

func _smoke_init_if_needed() -> void:
	if _smoke != null:
		return
	_smoke = SmokeDriverScript.new()

func _is_smoke_mode() -> bool:
	_smoke_init_if_needed()
	return _smoke.is_smoke_mode()

func _phase_to_name(phase: RunPhase) -> String:
	return RunPhaseContract.get_phase_name(int(phase))


func _phase_list_to_names(phases: Array) -> Array[String]:
	var names: Array[String] = []
	for phase_value: Variant in phases:
		names.append(RunPhaseContract.get_phase_name(int(phase_value)))
	return names


func _phase_variant_to_name(value: Variant) -> String:
	if value is int:
		return RunPhaseContract.get_phase_name(int(value))
	return str(value)


func _start_smoke_timeout_timer() -> void:
	if not _is_smoke_mode():
		return
	_smoke_init_if_needed()
	var timeout_sec: float = _smoke.get_timeout_seconds()
	_smoke_timeout_deadline_msec = Time.get_ticks_msec() + int(timeout_sec * 1000.0)

func _smoke_start_scenario() -> void:
	_smoke_init_if_needed()
	if not _smoke.should_start_driver_scenario():
		return
	if _smoke_driver_active:
		return
	_smoke_full_run_step = ""
	_smoke_full_run_place_bet_sent = false
	_smoke_full_run_mid_choice_sent = false
	_smoke_full_run_pyl_sent = false
	_smoke_full_run_pact_advance_sent = false
	_smoke_full_run_resolve_advance_sent = false
	_smoke_core_completed_runs = 0
	_smoke_keyboard_last_input_msec = 0
	var start_logs: PackedStringArray = _smoke.begin_scenario()
	for line: String in start_logs:
		print(line)
	_smoke_driver_active = true
	_smoke_driver_next_tick_msec = Time.get_ticks_msec()

func _stop_smoke_driver() -> void:
	_smoke_driver_active = false
	_smoke_driver_next_tick_msec = -1

func _on_smoke_driver_tick() -> void:
	if OS.get_environment("GALLICUS_SMOKE_SCENARIO") == "KEYBOARD_FULL_RUN":
		_run_smoke_keyboard_full_run_driver()
		return
	if _is_smoke_full_run_like_scenario():
		_run_smoke_full_run_driver()
		return
	_smoke_init_if_needed()
	var smoke_step: Dictionary = _smoke.on_tick(
		_phase_to_name(_phase),
		_get_smoke_selected_bet_id(),
		_run_state.bets_history.size(),
		_is_register_final()
	)
	var smoke_logs: PackedStringArray = smoke_step.get("logs", PackedStringArray()) as PackedStringArray
	if bool(smoke_step.get("stop_driver", false)):
		_stop_smoke_driver()
	for line: String in smoke_logs:
		print(line)
	if bool(smoke_step.get("request_quit_gate", false)):
		_smoke_quit_gate()
	if bool(smoke_step.get("stop_driver", false)):
		return
	if bool(smoke_step.get("request_new_run", false)):
		_on_request_new_run()
	if bool(smoke_step.get("request_place_bet", false)):
		var bet_id: String = str(smoke_step.get("place_bet_id", ""))
		if bet_id != "":
			_on_request_place_bet(bet_id, 0)
	if bool(smoke_step.get("request_mid_choice_select", false)):
		var choice_index: int = int(smoke_step.get("mid_choice_index", 0))
		_on_request_mid_choice_select(choice_index)
	if bool(smoke_step.get("request_pyl_double", false)):
		_on_request_pyl_double()
	if bool(smoke_step.get("request_pyl_cashout", false)):
		_on_request_pyl_cashout()

func _run_smoke_full_run_driver() -> void:
	if _phase == RunPhase.MAIN_MENU and _smoke_full_run_step == "":
		_smoke_full_run_step = "NEW_RUN"
		print("SMOKE:STEP=REQUEST_NEW_RUN")
		print("SMOKE:NEW_RUN_REQUESTED")
		print("SMOKE:REQ=request_new_run")
		_on_request_new_run()
		return
	if _phase == RunPhase.RUN_INIT and _smoke_full_run_step == "NEW_RUN":
		print("SMOKE:STEP=RUN_INIT_SEEN")
		_smoke_full_run_step = "RUN_INIT"
		return
	if _phase == RunPhase.BET_PRESENT and _smoke_full_run_step != "BET_PRESENT":
		var bet_id: String = _get_smoke_selected_bet_id()
		_smoke_full_run_step = "BET_PRESENT"
		_smoke_full_run_place_bet_sent = false
		_smoke_full_run_pact_advance_sent = false
		_smoke_full_run_resolve_advance_sent = false
		if bet_id == "":
			return
		print("SMOKE:REQ=request_place_bet bet_id=%s" % bet_id)
		_smoke_full_run_place_bet_sent = true
		_on_request_place_bet(bet_id, 0)
		return
	if _phase == RunPhase.BET_PRESENT and _smoke_full_run_step == "BET_PRESENT":
		var retry_bet_id: String = _get_smoke_selected_bet_id()
		if retry_bet_id == "":
			return
		if not _smoke_full_run_place_bet_sent:
			print("SMOKE:REQ=request_place_bet bet_id=%s" % retry_bet_id)
			_smoke_full_run_place_bet_sent = true
		_on_request_place_bet(retry_bet_id, 0)
		return
	if _phase == RunPhase.BET_COMMITTED and _smoke_full_run_step != "BET_COMMITTED":
		_smoke_full_run_step = "BET_COMMITTED"
	if _phase == RunPhase.BET_COMMITTED and not _smoke_full_run_pact_advance_sent:
		_smoke_full_run_pact_advance_sent = true
		print("SMOKE:REQ=request_ritual_advance kind=pact")
		_on_request_ritual_advance("pact")
		return
	if _phase == RunPhase.INTERMEDIATE_CHOICE and _smoke_full_run_step != "INTERMEDIATE_CHOICE":
		_smoke_full_run_step = "INTERMEDIATE_CHOICE"
		_smoke_full_run_mid_choice_sent = false
		_smoke_full_run_resolve_advance_sent = false
		var choice_index: int = _get_smoke_mid_choice_index()
		print("SMOKE:REQ=request_mid_choice_select index=%d" % choice_index)
		_smoke_full_run_mid_choice_sent = true
		_on_request_mid_choice_select(choice_index)
		return
	if _phase == RunPhase.INTERMEDIATE_CHOICE and _resolving_ritual:
		if not _smoke_full_run_resolve_advance_sent:
			_smoke_full_run_resolve_advance_sent = true
			print("SMOKE:REQ=request_ritual_advance kind=resolve")
		_on_request_ritual_advance("resolve")
		return
	if _phase == RunPhase.INTERMEDIATE_CHOICE and not _resolving_ritual:
		var choice_index: int = _get_smoke_mid_choice_index()
		if not _smoke_full_run_mid_choice_sent:
			print("SMOKE:REQ=request_mid_choice_select index=%d" % choice_index)
			_smoke_full_run_mid_choice_sent = true
		_on_request_mid_choice_select(choice_index)
		return
	if _phase == RunPhase.PUSH_YOUR_LUCK and _smoke_full_run_step != "PUSH_YOUR_LUCK":
		_smoke_full_run_step = "PUSH_YOUR_LUCK"
		_smoke_full_run_pyl_sent = false
		_drive_smoke_full_run_pyl_request()
		return
	if _phase == RunPhase.PUSH_YOUR_LUCK and _smoke_full_run_step == "PUSH_YOUR_LUCK":
		_drive_smoke_full_run_pyl_request()
		return
	if _phase == RunPhase.GAME_OVER and _is_smoke_core_continuity_scenario():
		_drive_smoke_core_continuity_route()
		return
	if _phase == RunPhase.GAME_OVER and (_is_register_final() or not _smoke_requires_register_final()):
		print("SMOKE:QUIT_REQUESTED reason=smoke_gate_complete")
		_stop_smoke_driver()
		_smoke_quit_gate()

func _is_smoke_full_run_like_scenario() -> bool:
	var scenario: String = OS.get_environment("GALLICUS_SMOKE_SCENARIO")
	return scenario in [
		"FULL_RUN",
		"ROUTE_CASHOUT",
		"ROUTE_DOUBLE",
		"ROUTE_CONDANNA",
		"ROUTE_REGISTER_FINAL",
		"CORE_CONTINUITY",
	]

func _run_smoke_keyboard_full_run_driver() -> void:
	var now_msec: int = Time.get_ticks_msec()
	if now_msec - _smoke_keyboard_last_input_msec < 140:
		return
	var focus_owner: Control = get_viewport().gui_get_focus_owner()
	var focus_name: String = focus_owner.name if focus_owner != null else "NONE"
	if _phase == RunPhase.MAIN_MENU:
		if _smoke_full_run_step == "QUIT_REQUESTED":
			print("SMOKE:MILESTONE=KEYBOARD_RETURNED_TO_MENU")
			print("SMOKE:QUIT_REQUESTED reason=smoke_gate_complete")
			_stop_smoke_driver()
			_smoke_quit_gate()
			return
		_smoke_full_run_step = "NEW_RUN"
		_smoke_keyboard_input(KEY_ENTER, focus_name)
		return
	if _phase == RunPhase.RUN_INIT:
		_smoke_full_run_step = "RUN_INIT"
		return
	if _phase == RunPhase.BET_PRESENT:
		if focus_name == "NONE":
			_smoke_keyboard_input(KEY_TAB, focus_name)
			return
		if focus_name == "AdvanceDialogue" or focus_name == "Btn_Open_Book" or focus_name.begins_with("Btn_Select") or focus_name.begins_with("Btn_Sign"):
			_smoke_keyboard_input(KEY_ENTER, focus_name)
			return
		_smoke_keyboard_input(KEY_TAB, focus_name)
		return
	if _phase == RunPhase.BET_COMMITTED:
		_smoke_keyboard_accept_or_focus(focus_owner, focus_name)
		return
	if _phase == RunPhase.INTERMEDIATE_CHOICE:
		_smoke_keyboard_accept_or_focus(focus_owner, focus_name)
		return
	if _phase == RunPhase.PUSH_YOUR_LUCK:
		# The quietanza closes the percorso; the marchio is only offered when it is blocked.
		var closing_button: BaseButton = focus_owner as BaseButton
		if (focus_name == "Btn_PUSH_YOUR_LUCK_CASHOUT" or focus_name == "Btn_PUSH_YOUR_LUCK_CONDANNA") and closing_button != null and not closing_button.disabled:
			_smoke_keyboard_input(KEY_ENTER, focus_name)
			return
		_smoke_keyboard_input(KEY_TAB, focus_name)
		return
	if _phase == RunPhase.GAME_OVER:
		if focus_name == "Btn_END_RUN_QUIT":
			_smoke_full_run_step = "QUIT_REQUESTED"
			_smoke_keyboard_input(KEY_ENTER, focus_name)
			return
		_smoke_keyboard_input(KEY_TAB, focus_name)

func _smoke_keyboard_accept_or_focus(focus_owner: Control, focus_name: String) -> void:
	if focus_name == "NONE":
		_smoke_keyboard_input(KEY_TAB, focus_name)
		return
	var button: BaseButton = focus_owner as BaseButton
	if button != null and button.disabled:
		return
	_smoke_keyboard_input(KEY_ENTER, focus_name)

func _smoke_keyboard_input(keycode: Key, focus_name: String) -> void:
	_smoke_keyboard_last_input_msec = Time.get_ticks_msec()
	var pressed_event: InputEventKey = InputEventKey.new()
	pressed_event.keycode = keycode
	pressed_event.physical_keycode = keycode
	pressed_event.pressed = true
	pressed_event.echo = false
	print("SMOKE:KEYBOARD key=%s focus=%s" % [OS.get_keycode_string(keycode), focus_name])
	Input.parse_input_event(pressed_event)
	var released_event: InputEventKey = pressed_event.duplicate() as InputEventKey
	released_event.pressed = false
	Input.parse_input_event(released_event)

func _is_smoke_core_continuity_scenario() -> bool:
	return OS.get_environment("GALLICUS_SMOKE_SCENARIO") == "CORE_CONTINUITY"

func _is_keyboard_full_run_smoke() -> bool:
	return OS.get_environment("GALLICUS_SMOKE_SCENARIO") == "KEYBOARD_FULL_RUN"

func _reset_smoke_full_run_cycle() -> void:
	_smoke_full_run_step = ""
	_smoke_full_run_place_bet_sent = false
	_smoke_full_run_mid_choice_sent = false
	_smoke_full_run_pyl_sent = false
	_smoke_full_run_pact_advance_sent = false
	_smoke_full_run_resolve_advance_sent = false

func _drive_smoke_core_continuity_route() -> void:
	_smoke_core_completed_runs += 1
	print("SMOKE:MILESTONE=CORE_RUN_%d" % _smoke_core_completed_runs)
	if _smoke_core_completed_runs == 1:
		print("SMOKE:REQ=request_end_run_next_bet")
		_reset_smoke_full_run_cycle()
		_on_request_end_run_next_bet()
		return
	if _smoke_core_completed_runs == 2:
		print("SMOKE:REQ=request_end_run_restart")
		_reset_smoke_full_run_cycle()
		_on_request_end_run_restart()
		return
	print("SMOKE:REQ=request_end_run_quit")
	_on_request_end_run_quit()
	print("SMOKE:MILESTONE=CORE_RETURNED_TO_MENU")
	print("SMOKE:QUIT_REQUESTED reason=smoke_gate_complete")
	_stop_smoke_driver()
	_smoke_quit_gate()

func _smoke_requires_register_final() -> bool:
	var scenario: String = OS.get_environment("GALLICUS_SMOKE_SCENARIO")
	return scenario == "FULL_RUN" or scenario == "ROUTE_REGISTER_FINAL" or scenario == "ROUTE_CASHOUT"

func _drive_smoke_full_run_pyl_request() -> void:
	var scenario: String = OS.get_environment("GALLICUS_SMOKE_SCENARIO")
	if scenario == "ROUTE_CONDANNA" or scenario == "CORE_CONTINUITY":
		if not _smoke_full_run_pyl_sent:
			print("SMOKE:REQ=request_pyl_condanna")
			_smoke_full_run_pyl_sent = true
		_on_request_pyl_condanna()
		return
	if scenario == "ROUTE_DOUBLE":
		var route_double_lock_reason: String = _get_double_lock_reason()
		if route_double_lock_reason == "":
			if not _smoke_full_run_pyl_sent:
				print("SMOKE:REQ=request_pyl_double")
				_smoke_full_run_pyl_sent = true
			_on_request_pyl_double()
			return
	var audience_policy: Dictionary = _build_audience_reward_text()
	var can_end_with_register_final: bool = _is_register_final()
	var can_cashout: bool = can_end_with_register_final and bool(audience_policy.get("cashout_enabled", true)) and _get_cashout_lock_reason() == ""
	if can_cashout:
		if not _smoke_full_run_pyl_sent:
			print("SMOKE:REQ=request_pyl_cashout")
			_smoke_full_run_pyl_sent = true
		_on_request_pyl_cashout()
		return
	var can_double: bool = _get_double_lock_reason() == ""
	if can_double:
		if not _smoke_full_run_pyl_sent:
			print("SMOKE:REQ=request_pyl_double")
			_smoke_full_run_pyl_sent = true
		_on_request_pyl_double()
		return
	if not can_end_with_register_final and not _smoke_full_run_pyl_sent:
		print("SMOKE:REQ=request_pyl_double")
		_smoke_full_run_pyl_sent = true
		_on_request_pyl_double()
		return
	print("SMOKE:REQ=request_pyl_condanna")
	_on_request_pyl_condanna()

func _get_smoke_mid_choice_index() -> int:
	# The cashout witness must keep the crowd receptive instead of provoking a
	# riot by bowing to every intent. Use the same offered responses as the UI;
	# never inject favour, pressure or outcomes. Other smoke policies stay fixed.
	if OS.get_environment("GALLICUS_SMOKE_SCENARIO") == "ROUTE_CASHOUT":
		return 1 if _run_state.crowd_intent in ["blood", "bored"] else 0
	return 0

func _get_smoke_selected_bet_id() -> String:
	if _run_state.level3_current_offer.is_empty():
		return ""
	# Routes that must reach the Registry's final page choose an offered
	# non-terminal pact when possible: a broken Double or Die ends the witness
	# before it gets there. Outcomes and offers remain natural.
	if _smoke_requires_register_final():
		for offer: Dictionary in _run_state.level3_current_offer:
			var id: String = str(offer.get("id", ""))
			if id != "" and id != BET_DOUBLE_OR_DIE:
				return id
	var first_offer: Variant = _run_state.level3_current_offer[0]
	if first_offer is Dictionary:
		return str((first_offer as Dictionary).get("id", ""))
	return ""

func _smoke_quit_gate() -> void:
	SmokeDriverScript.shutdown(get_tree())

func _smoke_tick(now_msec: int) -> void:
	if _smoke_timeout_deadline_msec > 0 and now_msec >= _smoke_timeout_deadline_msec:
		if OS.get_environment("GALLICUS_SMOKE_SCENARIO") == "BET_PRESENT":
			print("SMOKE:QUIT_REQUESTED reason=smoke_gate_complete")
		_smoke_timeout_deadline_msec = -1
		get_tree().quit(0)
		return
	if not _smoke_driver_active:
		return
	if _smoke_driver_next_tick_msec > now_msec:
		return
	_smoke_driver_next_tick_msec = now_msec + 100
	_on_smoke_driver_tick()

func _ready() -> void:
	_arena_themes = ArenaThemes.new()
	_session_id = str(Time.get_unix_time_from_system())
	if _flow_logger != null:
		_flow_logger.set_session(_session_id)
	if _flow_diagnostics == null:
		_flow_diagnostics = FlowDiagnostics.new()
	if _flow_event_router == null or _flow_mutation_registry == null:
		var flow_catalog_bundle: RunFlowCatalog.Bundle = RunFlowCatalogScript.new().build_bundle(self)
		_flow_event_router = flow_catalog_bundle.event_router
		_flow_mutation_registry = flow_catalog_bundle.mutation_registry
	if _flow_executor == null:
		_flow_executor = RunFlowExecutorScript.new(_build_flow_executor_hooks(), _flow_event_router, _flow_mutation_registry)
	if _finale_builder == null:
		_finale_builder = FinaleBuilder.new()
	var now_ms: int = Time.get_ticks_msec()
	_last_phase_change_ms = now_ms
	_last_ui_render_ms = now_ms
	_last_activity_ms = now_ms
	add_to_group("run_manager")
	_apply_saved_language()
	if not _validate_game_events_signals():
		return
	_connect_gameevents()
	_phase_handler_map[RunPhase.MAIN_MENU] = _phase_main_menu_handler
	_phase_handler_map[RunPhase.RUN_INIT] = _phase_run_init_handler
	_phase_handler_map[RunPhase.BET_PRESENT] = _phase_bet_present_handler
	_phase_handler_map[RunPhase.INTERMEDIATE_CHOICE] = _phase_intermediate_choice_handler
	_phase_handler_map[RunPhase.PUSH_YOUR_LUCK] = _phase_push_your_luck_handler
	_phase_handler_map[RunPhase.GAME_OVER] = _phase_game_over_handler
	_registry_has_precedent = SaveManager.has_unlocked(UNLOCK_REGISTRY_PRECEDENT)
	_registry_pressure = SaveManager.get_registry_pressure()
	_registry_era = clampi(SaveManager.get_registry_era(), 0, 4)
	if _registry_era < 4:
		_register_state = RegisterState.new()
	_ensure_input_map()
	_start_smoke_timeout_timer()
	call_deferred("_boot")

func _process(delta: float) -> void:
	if _counts_active_time():
		_run_state.count_active_time(delta)
	_watchdog_tick()
	if _is_smoke_mode():
		_smoke_tick(Time.get_ticks_msec())

func _gameevents_bindings() -> Array[Array]:
	return [
		[&"bet_placed", &"_on_bet_placed", false],
		[&"request_place_bet", &"_on_request_place_bet", true],
		[&"betting_opened", &"_on_betting_opened", false],
		[&"request_new_run", &"_on_request_new_run", true],
		[&"request_ritual_advance", &"_on_request_ritual_advance", true],
		[&"request_dismiss_campaign_dialogue", &"_on_request_dismiss_campaign_dialogue", false],
		[&"request_seat_case_choice", &"_on_request_seat_case_choice", true],
		[&"request_seat_inquiry_action", &"_on_request_seat_inquiry_action", true],
		[&"request_seat_copy_choice", &"_on_request_seat_copy_choice", true],
		[&"request_final_ledger_choice", &"_on_request_final_ledger_choice", true],
		[&"request_final_copy_choice", &"_on_request_final_copy_choice", true],
		[&"request_intro_select_bet", &"_on_request_intro_select_bet", true],
		[&"request_intro_confirm", &"_on_request_intro_confirm", true],
		[&"request_mid_choice_select", &"_on_request_mid_choice_select", true],
		[&"request_banco_purchase", &"_on_request_banco_purchase", true],
		[&"request_pyl_cashout", &"_on_request_pyl_cashout", true],
		[&"request_pyl_condanna", &"_on_request_pyl_condanna", true],
		[&"request_pyl_double", &"_on_request_pyl_double", true],
		[&"request_end_run_restart", &"_on_request_end_run_restart", true],
		[&"request_end_run_next_bet", &"_on_request_end_run_next_bet", true],
		[&"request_end_run_quit", &"_on_request_end_run_quit", true],
		[&"request_reset_run", &"_on_request_reset_run", true],
		[&"request_retry_run", &"_on_request_retry_run", true],
		[&"request_continue_run", &"_on_request_continue_run", true],
		[&"request_reset_campaign", &"_on_request_reset_campaign", true],
		[&"request_show_main_menu", &"_on_request_show_main_menu", true],
		[&"request_fail_run", &"_on_request_fail_run", true],
		[&"modal_opened", &"_on_modal_opened", true],
		[&"modal_closed", &"_on_modal_closed", true],
		[&"settings_changed", &"_on_settings_changed", true],
	]

func _required_gameevents_signals() -> Array[StringName]:
	var required: Array[StringName] = [
		&"run_failed",
		&"run_started",
		&"resolve_ritual_opened",
		&"resolve_ritual_closed",
		&"push_luck_opened",
		&"push_luck_closed",
		&"run_finale_selected",
	]
	for binding: Array in _gameevents_bindings():
		var signal_name: StringName = binding[0]
		var optional_if_missing: bool = binding[2]
		if not optional_if_missing and not required.has(signal_name):
			required.append(signal_name)
	return required

func _connect_gameevents() -> void:
	if _events_wired:
		return
	_events_wired = true
	for binding: Array in _gameevents_bindings():
		var signal_name: StringName = binding[0]
		var handler_name: StringName = binding[1]
		var optional_if_missing: bool = binding[2]
		if not GameEvents.has_signal(signal_name):
			if optional_if_missing:
				continue
			push_error("SANITY FAIL: GameEvents missing required signal '%s' for handler '%s'" % [str(signal_name), str(handler_name)])
			continue
		var signal_ref_variant: Variant = GameEvents.get(signal_name)
		if not (signal_ref_variant is Signal):
			push_error("SANITY FAIL: GameEvents signal '%s' is not a Signal instance" % str(signal_name))
			continue
		var signal_ref: Signal = signal_ref_variant as Signal
		var handler: Callable = Callable(self, handler_name)
		if not signal_ref.is_connected(handler):
			signal_ref.connect(handler)
func _apply_saved_language() -> void:
	var saved_language: String = SaveManager.get_language()
	_apply_language(saved_language)

func _apply_language(locale: String) -> void:
	var target_locale: String = LanguagesScript.sanitize_locale(locale)
	TranslationServer.set_locale(_resolve_available_locale(target_locale))

func _compiled_translation_path(csv_path: String, locale: String) -> String:
	return "%s.%s.translation" % [csv_path.get_basename(), locale]

func _translation_resource_exists(csv_path: String, locale: String) -> bool:
	return FileAccess.file_exists(csv_path) or ResourceLoader.exists(
		_compiled_translation_path(csv_path, locale)
	)

func _resolve_available_locale(target_locale: String) -> String:
	var requested_path: String = LanguagesScript.path_for(target_locale)
	if _translation_resource_exists(requested_path, target_locale):
		return target_locale
	var fallback_locale: String = LanguagesScript.fallback_locale(target_locale)
	var fallback_path: String = LanguagesScript.path_for(fallback_locale)
	if _translation_resource_exists(fallback_path, fallback_locale):
		if not _language_fallback_logged:
			print("[I18N] Missing translation resource ", requested_path, ". Fallback locale: ", fallback_locale)
			_language_fallback_logged = true
		return fallback_locale
	if not _language_fallback_logged:
		print("[I18N] Missing translation resources for locales: ", target_locale, " and ", fallback_locale)
		_language_fallback_logged = true
	return target_locale

func _on_settings_changed(payload: Dictionary) -> void:
	if payload.has("language"):
		_apply_language(str(payload.get("language", SaveManager.get_language())))

func _boot() -> void:
	await get_tree().process_frame
	if not _boot_valid:
		return
	if not _validate_boot():
		return
	_arena = null
	print("Boot: arena=", _arena)
	_set_phase(RunPhase.MAIN_MENU, "boot")
	if _is_smoke_mode():
		print("SMOKE:BOOT_OK")
		print("SMOKE:PHASE=%s" % _phase_to_name(RunPhase.MAIN_MENU))
		if OS.has_environment("GALLICUS_SMOKE_SCENARIO"):
			_smoke_start_scenario()
		elif OS.get_environment("GALLICUS_SMOKE_TRIGGER_NEW_RUN") == "1":
			print("SMOKE:NEW_RUN_REQUESTED")
			print("SMOKE:REQ=request_new_run")
			_on_request_new_run()
func _validate_game_events_signals() -> bool:
	var errors: Array[String] = []
	var ge: Node = get_node_or_null("/root/GameEvents") as Node
	if ge == null:
		var autoload_exists: bool = ProjectSettings.has_setting("autoload/GameEvents")
		var root_children: Array[Node] = get_tree().root.get_children()
		var root_names: PackedStringArray = PackedStringArray()
		for child: Node in root_children:
			root_names.append(child.name)
		push_warning("SANITY DIAG: autoload/GameEvents setting=%s" % str(autoload_exists))
		push_warning("SANITY DIAG: /root children=%s" % ", ".join(root_names))
		errors.append("GameEvents node missing at /root/GameEvents")
	else:
		for signal_name: StringName in _required_gameevents_signals():
			if not ge.has_signal(signal_name):
				errors.append("GameEvents missing signal '%s'" % str(signal_name))
	if errors.size() > 0:
		_abort_sanity("SANITY FAIL: %s" % "; ".join(errors))
		return false
	return true
func _validate_boot() -> bool:
	var errors: Array[String] = []
	var ge: Node = get_node_or_null("/root/GameEvents") as Node
	if ge == null:
		errors.append("GameEvents node missing at /root/GameEvents")
	var run_managers: Array[Node] = get_tree().get_nodes_in_group("run_manager")
	if run_managers.size() != 1:
		errors.append("expected 1 run_manager, found %d" % run_managers.size())
	var current_scene: Node = get_tree().current_scene
	if current_scene == null:
		errors.append("current scene is missing")
	else:
		var scene_path: String = current_scene.scene_file_path
		if scene_path != "" and scene_path != "res://scenes/Main.tscn":
			push_warning("SANITY WARN: entry scene is %s (expected res://scenes/Main.tscn)" % scene_path)
		_sanity_ui_root = current_scene.get_node_or_null("UI")
		if _sanity_ui_root == null:
			errors.append("UI root missing at path 'UI'")
		else:
			var required_ui_paths: Array[String] = [
				"UI_RunRoot/Phase_INTRO",
				"UI_RunRoot/Phase_FIRST_REACTION",
				"UI_RunRoot/Phase_RESOLUTION",
				"UI_RunRoot/Phase_MID_CHOICE",
				"UI_RunRoot/Phase_PUSH_YOUR_LUCK",
				"UI_RunRoot/Phase_END_RUN",
			]
			for ui_path: String in required_ui_paths:
				if _sanity_ui_root.get_node_or_null(ui_path) == null:
					errors.append("UI node missing at path '%s'" % ui_path)
	if errors.size() > 0:
		_abort_sanity("SANITY FAIL: %s" % "; ".join(errors))
		return false
	return true

func _abort_sanity(message: String) -> void:
	push_error(message)
	_boot_valid = false
	get_tree().paused = true

func _refresh_sanity_ui_root() -> void:
	if _sanity_ui_root != null and is_instance_valid(_sanity_ui_root):
		return
	var current_scene: Node = get_tree().current_scene
	if current_scene == null:
		return
	var ui_root: Node = current_scene.get_node_or_null("UI")
	if ui_root == null:
		ui_root = get_node_or_null("/root/Main/UI")
	if ui_root != null:
		_sanity_ui_root = ui_root

func _ensure_flow_panel(path: String, context: String) -> bool:
	_refresh_sanity_ui_root()
	if _sanity_ui_root == null:
		_fail_flow("missing UI root during %s" % context)
		return false
	if _sanity_ui_root.get_node_or_null(path) == null:
		_fail_flow("missing UI panel at '%s' after %s" % [path, context])
		return false
	return true

func _fail_flow(message: String) -> void:
	push_error("SANITY FAIL FLOW: %s" % message)
	if _is_game_over:
		return
	_run_state.forced_ending_id = &"THE_FOOL"
	_enter_end_run("INFRA_FAILURE")

func request_new_game() -> void:
	if not can_start_run():
		GameEvents.run_ended.emit("REGISTRY_ABSENCE", {"classified_terminal": false, "terminal": true})
		return
	if _resolving_arena or _waiting_for_bet or _waiting_for_push_luck or _waiting_for_intermediate_choice:
		print("RunManager: forcing new run while flow is active.")
	_start_new_run()

func _guard_request_phase(request_name: String, allowed_phases: Array[RunPhase]) -> bool:
	_touch_request_activity(request_name)
	for allowed_phase: RunPhase in allowed_phases:
		if _phase == allowed_phase:
			return true
	push_error(_flow_diagnostics.format_wrong_phase_request_error(
		request_name,
		_phase_to_name(_phase),
		str(_phase_list_to_names(allowed_phases)),
		_flow_logger.dump_last(30),
		_flow_snapshot("wrong_phase")
	))
	return false

func _require_phase(expected_phase: RunPhase, context: String, gate_ok: bool = true) -> bool:
	if gate_ok and _phase == expected_phase:
		return true
	push_error("RunManager: %s in wrong phase %s\nSNAPSHOT:\n%s" % [context, _phase_to_name(_phase), _flow_snapshot(context)])
	return false

func _guard_phase(expected_phase: RunPhase, context: String) -> bool:
	_touch_request_activity(context)
	if _phase == expected_phase:
		return true
	push_error(
		_flow_diagnostics.format_wrong_phase_request_error(
			context,
			_phase_to_name(_phase),
			str(_phase_list_to_names([expected_phase])),
			_flow_logger.dump_last(30),
			_flow_snapshot(context)
		)
	)
	return false

func _flow_snapshot(note: String) -> String:
	return _flow_watchdog.build_snapshot(
		note,
		_phase_to_name(_phase),
		_last_request,
		_last_phase_change_ms,
		_last_ui_render_ms,
		_last_activity_ms,
		_flow_logger.dump_last(60)
	)

func request_confirm_pact() -> void:
	_touch_request_activity("request_confirm_pact()")
	if not _require_phase(RunPhase.BET_PRESENT, "request_confirm_pact", _waiting_for_bet):
		return
	var pending_bet_id: StringName = _run_state.last_selected_bet_id
	if pending_bet_id == &"":
		push_error("RunManager: request_confirm_pact has no selected pact to confirm\nSNAPSHOT:\n%s" % _flow_snapshot("request_confirm_pact_missing_bet"))
		return
	_confirm_pact_with_bet_id(pending_bet_id)

func request_choose_mid(index: int) -> void:
	_touch_request_activity("request_choose_mid(index=%d)" % index)
	if not _require_phase(RunPhase.INTERMEDIATE_CHOICE, "request_choose_mid", _waiting_for_intermediate_choice):
		return
	if index == 0:
		_apply_intermediate_choice("placa")
		return
	if index == 1:
		_apply_intermediate_choice("provoca")
		return
	push_error("RunManager: request_choose_mid invalid index %d\nSNAPSHOT:\n%s" % [index, _flow_snapshot("request_choose_mid_invalid")])

func request_push_your_luck() -> void:
	_touch_request_activity("request_push_your_luck()")
	if not _require_phase(RunPhase.PUSH_YOUR_LUCK, "request_push_your_luck", _waiting_for_push_luck):
		return
	_push_your_luck()

func request_take_payout() -> void:
	_touch_request_activity("request_take_payout()")
	if not _require_phase(RunPhase.PUSH_YOUR_LUCK, "request_take_payout", _waiting_for_push_luck):
		return
	_take_payout()

func request_quit_to_menu() -> void:
	_touch_request_activity("request_show_main_menu()")
	_set_runtime_gate_phase(RunPhase.MAIN_MENU)
	_set_phase(RunPhase.MAIN_MENU, "request_show_main_menu")

func request_load_continue() -> void:
	if not can_start_run():
		GameEvents.run_ended.emit("REGISTRY_ABSENCE", {"classified_terminal": false, "terminal": true})
		return
	_touch_request_activity("request_load_continue()")
	if _phase != RunPhase.MAIN_MENU and _phase != RunPhase.NONE:
		push_error("RunManager: request_load_continue in wrong phase %s\nSNAPSHOT:\n%s" % [_phase_to_name(_phase), _flow_snapshot("request_load_continue")])
		return
	var load_result: Dictionary = _save_system.load_run_payload_result(_save_continue_boundary.check_resume_candidate)
	if not bool(load_result.get("ok", false)):
		_reject_invalid_continue_payload(str(load_result.get("reason", "invalid_continue_payload")))
		return
	var payload: Dictionary = (load_result.get("payload", {}) as Dictionary).duplicate(true)
	if not _apply_run_save_payload(payload):
		_reject_invalid_continue_payload(_last_save_reject_reason)
		return
	_resume_run_from_save(_run_state.run_save_flow_step, _run_state.run_save_flow_bet_id)

func start_new_run() -> void:
	request_new_game()

func _start_new_run() -> void:
	if not can_start_run():
		return
	_watchdog_enabled = true
	_run_counter += 1
	_flow_logger.set_run_id(_run_counter)
	_run_state.run_start_time_msec = Time.get_ticks_msec()
	_set_phase(RunPhase.RUN_INIT, "start_new_run")
	_start_level3_run()
	return

func start_run() -> void:
	request_new_game()

func _start_level3_run() -> void:
	_run_state.run_start_time_msec = Time.get_ticks_msec()
	_set_phase(RunPhase.RUN_INIT, "start_level3_run")
	_run_state.seen_by_crowd_before_run = SaveManager.has_unlocked(CONDANNA_VISTO_DAL_PUBBLICO)
	if SaveManager.has_unlocked(CONDANNA_E_FINITA_COSI):
		_register_condanna(CONDANNA_NON_SARA_L_ULTIMA)
	get_tree().paused = false
	Engine.time_scale = 1.0
	_run_failed_emitted = false
	_run_ended_emitted = false
	_meta_unlock_emitted_this_run = false
	_end_run_meta_emitted = false
	_registry_meta_committed_this_run = false
	_closure_ending_id = &""
	_run_state.registry_silence_evaluated = false
	_run_state.registry_silence_active = false
	_is_game_over = false
	_waiting_for_bet = false
	_waiting_for_push_luck = false
	_run_state.run_end_reason = ""
	_run_state.run_end_public_reason = ""
	_run_state.run_finale_emitted = false
	_run_state.condanne_this_run = []
	_run_state.last_audience_context_line = ""
	_register_state = RegisterState.new()
	_resolving_arena = false
	_pact_sealed_sequence_id = 0
	_run_state.forced_ending_id = &""
	_run_state.forced_next_pact_archetype = &""
	_run_state.level3_reward_tier = 1
	_run_state.level3_next_loss_adverse_cost = 0
	_run_state.level3_target_arenas = 0
	_run_state.cashout_lock_remaining = 0
	_run_state.last_selected_bet_id = &""
	_run_state.last_bet_offers = []
	_run_state.last_risk_profile = &""
	_run_state.level3_current_offer = []
	_run_state.special_arena_index = 0
	_run_state.special_arena_id = &""
	_run_state.special_arena_active = false
	_run_state.special_arena_effect_applied = false
	_run_state.special_arena_cashout_lock_reason = ""
	_run_state.level3_cashouts = 0
	_run_state.level3_doubles = 0
	_run_state.level3_bets_used = []
	_run_state.level3_max_escalation = 0
	_run_state.level3_cashout_streak = 0
	_run_state.level3_cashout_streak_max = 0
	_run_state.level3_cashed_after_high_escalation = false
	_run_state.current_bet_id = ""
	_run_state.bet_chain_level = 1
	_has_started_run = true
	_run_state.provoke_armed = false

	_run_state = RunState.new()
	_run_state.reset()
	_run_state.run_seed = _get_run_seed_value()
	if _is_smoke_mode():
		print("SMOKE:RUN_SEED=%d" % _run_state.run_seed)
	_initialize_scar_rng_state()
	_run_state.scar_double_count = 0
	_run_state.scar_pact_count = 0
	_run_state.volatility = 0
	_run_state.arena_index = 0
	_flow_log("run_started", "arena=%d, bet_id=, save_present=%s" % [_run_state.arena_index, str(_save_system.has_run_save())])
	_run_state.escalation_level = 0
	_run_state.active_bet_id = &""
	_run_state.risk_profile = &""
	_run_state.risk_profiles = []
	_run_state.scars = []
	_run_state.scars_history = []
	_run_state.bets_history = []
	_run_state.pacts_log = []
	_run_state.cashouts = 0
	_run_state.doubles = 0
	_run_state.max_escalation = 0
	_run_state.arenas_cleared = 0
	_run_state.audience_score = 0
	_run_state.refuse_cashout_count_this_run = 0
	_run_state.last_action_was_rilancio = false
	_run_state.run_is_over = false
	_run_state.is_hunted_by_crowd = false
	_run_state.risky_choice_made_recently = false
	_run_state.irreversible_bet_scar_registered = false
	_run_state.refused_closure_scar_registered = false
	_run_state.risk_threshold_scar_registered = false
	_run_state.last_scar_arena_index = -1000
	_runstate_kernel.enforce_invariants(_run_state)
	_emit_escalation_changed()
	_level3_rng.seed = _run_state.run_seed
	_run_state.level3_target_arenas = PERCORSO_MAX_ARENAS
	_run_state.level3_min_cashout_arenas = 1
	_run_state.special_arena_index = _pick_special_arena_index(_run_state.level3_target_arenas)

	_reset_scars()
	run["arena_index"] = 0
	run["corruption"] = 0
	_run_state.corruption = 0
	_runstate_kernel.enforce_invariants(_run_state)
	_reset_upgrades()

	GameEvents.run_started.emit()
	_open_ledger_for_run()
	_open_bando_for_run()
	_prepare_seat_copy_echo()
	_set_runtime_gate_phase(RunPhase.PREP)
	_update_arena_visual_only()
	start_arena()
	if not _waiting_for_bet:
		_open_level3_bet_ui()
	_autosave_run_checkpoint(RunSaveFlowStepContractScript.BET_OFFER, &"")

func start_arena() -> void:
	if _run_state.run_is_over or _is_game_over:
		return
	_run_state.arena_index = maxi(_run_state.arena_index + 1, 1)
	run["arena_index"] = _run_state.arena_index
	_refresh_bando_deadline()
	_emit_arena_theme_changed()
	_maybe_activate_special_arena()
	_select_risk_profile()
	if _run_state.risk_profile != &"":
		_run_state.risk_profiles.append(_run_state.risk_profile)
	_open_level3_bet_ui()

func select_bet(bet_id: StringName) -> void:
	if not _guard_request_phase("select_bet", [RunPhase.BET_PRESENT]):
		return
	if not _waiting_for_bet or _run_state.run_is_over or _is_game_over:
		return
	var offered: bool = false
	for entry: Dictionary in _run_state.level3_current_offer:
		if StringName(str(entry.get("id", ""))) == bet_id and bet_id != &"":
			offered = true
			break
	if not offered:
		push_error("RunManager: select_bet invalid offer id '%s'" % String(bet_id))
		return
	_confirm_pact_with_bet_id(bet_id)

func _confirm_pact_with_bet_id(bet_id: StringName) -> void:
	if not _waiting_for_bet:
		return
	if _run_state.run_is_over or _is_game_over:
		return
	_set_phase(RunPhase.BET_COMMITTED, "select_bet")
	_waiting_for_bet = false
	_waiting_for_push_luck = false
	_update_arena_visual_only()
	_run_state.active_bet_id = bet_id
	if bet_id != &"":
		_runstate_kernel.append_bet_history(_run_state, {"bet_id": String(bet_id)})
		_append_pact_log_entry(bet_id, _get_level3_bet_name(bet_id))
		_run_state.last_signed_pact_id = bet_id
		_register_pact_corruption(bet_id)
		var bet_data: Dictionary = _get_bet_data(String(bet_id))
		var archetype: StringName = StringName(str(bet_data.get("archetype", "")))
		if archetype == ARCH_EGO or archetype == ARCH_TIME:
			_run_state.risky_choice_made_recently = true
		_register_condanna(CONDANNA_FIRMATO)
	_record_pact_decision(bet_id)
	_run_state.current_bet_id = String(bet_id)
	_run_state.last_selected_bet_id = bet_id
	_run_state.level3_bets_used.append(bet_id)
	_run_state.level3_current_offer = []
	if bet_id == BET_CASH_OUT:
		_run_state.level3_cashout_streak += 1
		_run_state.level3_cashout_streak_max = maxi(_run_state.level3_cashout_streak_max, _run_state.level3_cashout_streak)
	else:
		_run_state.level3_cashout_streak = 0
	GameEvents.bet_placed.emit(String(bet_id), 0, 1.0)
	GameEvents.bet_ui_closed.emit()
	GameEvents.bet_closed.emit()
	GameEvents.betting_closed.emit()
	_autosave_run_checkpoint(RunSaveFlowStepContractScript.BET_SIGNED, bet_id)
	_start_pact_sealed_ritual(bet_id)

func _start_pact_sealed_ritual(bet_id: StringName) -> void:
	if _run_state.run_is_over or _is_game_over:
		return
	_pact_sealed_sequence_id += 1
	var sequence_id: int = _pact_sealed_sequence_id
	_close_audience_context_line()
	_flow_log("pact_sealed_opened", "arena=%d, bet_id=%s" % [_run_state.arena_index, String(bet_id)])
	_smoke_mark("PACT_SEALED_OPENED")
	_ritual_advance_pact_requested = is_rite_learned() and not _is_keyboard_full_run_smoke()
	GameEvents.pact_sealed_opened.emit()
	if _is_smoke_mode() and not _is_keyboard_full_run_smoke():
		_ritual_advance_pact_requested = true
		GameEvents.pact_sealed_closed.emit()
		_smoke_mark("PACT_SEALED_CLOSED")
		if _run_state.run_is_over or _is_game_over:
			return
		_open_intermediate_choice(bet_id)
		return
	var elapsed_seconds: float = 0.0
	while elapsed_seconds < RITUAL_MAX_SECONDS:
		await get_tree().create_timer(RITUAL_STEP_SECONDS).timeout
		if sequence_id != _pact_sealed_sequence_id:
			return
		elapsed_seconds += RITUAL_STEP_SECONDS
		if elapsed_seconds >= PACT_SEALED_SECONDS and _ritual_advance_pact_requested:
			break
	if sequence_id != _pact_sealed_sequence_id:
		return
	GameEvents.pact_sealed_closed.emit()
	_smoke_mark("PACT_SEALED_CLOSED")
	if _run_state.run_is_over or _is_game_over:
		return
	_open_intermediate_choice(bet_id)

func _start_resolve_ritual(bet_id: StringName) -> void:
	if _run_state.run_is_over or _is_game_over:
		return
	if not _ensure_flow_panel("UI_RunRoot/Phase_RESOLUTION", "resolve ritual"):
		return
	_resolving_ritual = true
	_resolve_ritual_sequence_id += 1
	var sequence_id: int = _resolve_ritual_sequence_id
	var payload: Dictionary = _ui_payload_factory.build_resolve_ritual_payload(
		bet_id,
		_get_level3_bet_name(bet_id),
		_get_level3_doom_short(bet_id)
	)
	_flow_log("resolve_ritual_opened", "arena=%d, bet_id=%s" % [_run_state.arena_index, String(bet_id)])
	_smoke_mark("RESOLVE_OPENED")
	_ritual_advance_resolve_requested = false
	_reset_seal_strikes()
	_touch_request_activity("resolve_ritual_opened")
	GameEvents.resolve_ritual_opened.emit(payload)
	if _is_smoke_mode() and not _is_keyboard_full_run_smoke():
		_ritual_advance_resolve_requested = true
		GameEvents.resolve_ritual_closed.emit()
		_flow_log("resolve_ritual_closed", "arena=%d, bet_id=%s" % [_run_state.arena_index, String(bet_id)])
		_smoke_mark("RESOLVE_CLOSED")
		_resolving_ritual = false
		if _run_state.run_is_over or _is_game_over:
			return
		_resolve_ritual_outcome(bet_id)
		return
	var elapsed_seconds: float = 0.0
	while elapsed_seconds < RITUAL_MAX_SECONDS:
		await get_tree().create_timer(RITUAL_STEP_SECONDS).timeout
		if sequence_id != _resolve_ritual_sequence_id:
			return
		elapsed_seconds += RITUAL_STEP_SECONDS
		if elapsed_seconds >= maxf(RESOLVE_RITUAL_SECONDS, _seal_hold_until_seconds) and _ritual_advance_resolve_requested:
			break
		_resolve_ritual_elapsed_seconds = elapsed_seconds
	if sequence_id != _resolve_ritual_sequence_id:
		return
	GameEvents.resolve_ritual_closed.emit()
	_flow_log("resolve_ritual_closed", "arena=%d, bet_id=%s" % [_run_state.arena_index, String(bet_id)])
	_smoke_mark("RESOLVE_CLOSED")
	_resolving_ritual = false
	if _run_state.run_is_over or _is_game_over:
		return
	_resolve_ritual_outcome(bet_id)

func _resolve_ritual_outcome(bet_id: StringName) -> void:
	if _run_state.run_is_over or _is_game_over:
		return
	_resolving_arena = true
	_update_arena_visual_only()
	_set_runtime_gate_phase(RunPhase.LIVE)
	GameEvents.arena_started.emit(_run_state.arena_index)
	_play_arena_resolution_fx()
	_apply_special_arena_pre_resolution()
	# The seal strikes already rolled this arena; smoke and resumed rituals roll here.
	var result: ArenaResult = _seal_pending_result if _seal_pending_result != null else _resolve_level3_arena()
	_seal_pending_result = null
	_update_audience_after_arena(result)
	_run_state.arenas_cleared = maxi(_run_state.arenas_cleared + 1, 1)
	GameEvents.arena_completed.emit(_run_state.arena_index)
	var failed: bool = not result.won
	var scars_applied: Array[StringName] = []
	if failed:
		_apply_intermediate_loss_penalty_if_needed()
		scars_applied = _handle_level3_loss_ritual(bet_id, result)
		if not (_run_state.run_is_over or _is_game_over):
			_apply_broken_seal_to_stake(bet_id)
	else:
		_add_held_seal_to_stake(bet_id)
		_run_state.last_action_was_rilancio = false
		_run_state.risky_choice_made_recently = false
		_resolve_ritual_reward_applied = false
		var bet_data: Dictionary = _get_bet_data(String(bet_id))
		var archetype: StringName = StringName(str(bet_data.get("archetype", "")))
		# Non oggi: the seal that rarely holds (Hybris) held, the closure missed by a breath.
		if bet_id == BET_DOUBLE_OR_DIE_L3 or bet_id == BET_LAST_BREATH or archetype == ARCH_TIME:
			_register_condanna(CONDANNA_NON_OGGI)
	_update_last_pact_outcome(bet_id, not failed)
	_apply_special_arena_post_resolution(result, failed)
	_log_level3_arena_result(bet_id, result, scars_applied)
	_run_state.active_bet_id = &""
	_resolving_arena = false
	_update_arena_visual_only()
	await _maybe_play_micro_interpretive_quick_cut()
	if _run_state.run_is_over or _is_game_over:
		return
	_open_push_luck_choice(bet_id)
	_autosave_run_checkpoint(RunSaveFlowStepContractScript.INTERMEDIATE_CHOICE, bet_id)

func _compute_registry_era_for_quick_cut() -> int:
	return _registry_era

func _is_signature_fixed_for_quick_cut() -> bool:
	return bool(SaveManager.get_registry_evolution().get("fixed", false))

func _is_quick_cut_ramp_blocked(era: int) -> bool:
	if era < 2:
		return true
	return int(SaveManager.get_registry_evolution().get("ramp_runs", 0)) < 2

func _roll_quick_cut_probability(era: int, signature_fixed: bool) -> bool:
	var threshold: float = 0.0
	if era == 2:
		threshold = QUICK_CUT_CHANCE_ERA2
	elif era == 3 and signature_fixed:
		threshold = QUICK_CUT_CHANCE_ERA3_FIXED
	elif era == 3:
		threshold = QUICK_CUT_CHANCE_ERA3
	if threshold <= 0.0:
		return false
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	var seed_value: int = _run_state.run_seed
	seed_value += _run_counter * 173
	seed_value += _run_state.arena_index * 97
	seed_value += _run_state.arenas_cleared * 59
	seed_value += era * 11
	rng.seed = seed_value
	return rng.randf() < threshold

func _build_quick_cut_text(era: int, rng: RandomNumberGenerator) -> String:
	var era2_lines: Array[String] = [
		"Oscillazione registrata.",
		"Campionamento incompleto.",
		"Deviazione contenuta.",
	]
	var era3_lines: Array[String] = [
		"Configurazione stabile.",
		"Esito previsto.",
		"Deviazione improbabile.",
	]
	if era >= 3:
		return era3_lines[rng.randi_range(0, era3_lines.size() - 1)]
	return era2_lines[rng.randi_range(0, era2_lines.size() - 1)]

func _pick_quick_cut_glitch(rng: RandomNumberGenerator) -> StringName:
	if rng.randf() >= QUICK_CUT_GLITCH_CHANCE:
		return &""
	var glitches: Array[StringName] = [&"text_shift", &"char_offset", &"opacity_jitter", &"kerning_compress"]
	return glitches[rng.randi_range(0, glitches.size() - 1)]

func _maybe_play_micro_interpretive_quick_cut() -> void:
	if _run_state.run_is_over or _is_game_over:
		return
	if _run_state.registry_silence_active:
		return
	var era: int = _compute_registry_era_for_quick_cut()
	if era < 2 or era >= 4:
		return
	if _is_quick_cut_ramp_blocked(era):
		return
	var signature_fixed: bool = _is_signature_fixed_for_quick_cut()
	if not _roll_quick_cut_probability(era, signature_fixed):
		return
	await get_tree().create_timer(QUICK_CUT_RESOLVE_BUFFER_SECONDS).timeout
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	var seed_value: int = _run_state.run_seed
	seed_value += _run_counter * 313
	seed_value += _run_state.arenas_cleared * 41
	seed_value += era * 17
	rng.seed = seed_value
	var no_text_hold: bool = false
	if era == 3 and signature_fixed:
		no_text_hold = rng.randf() < QUICK_CUT_NO_TEXT_MAX_ERA3_FIXED
	var duration: float = QUICK_CUT_DURATION_HOLD_SECONDS if no_text_hold else rng.randf_range(QUICK_CUT_DURATION_MIN_SECONDS, QUICK_CUT_DURATION_MAX_SECONDS)
	if duration > 1.5:
		duration = 1.5
	var payload: Dictionary = {
		"duration": duration,
		"show_text": not no_text_hold,
		"text": "" if no_text_hold else _build_quick_cut_text(era, rng),
		"glitch": String(_pick_quick_cut_glitch(rng)) if not no_text_hold else "",
		"desaturation": rng.randf_range(0.70, 0.85),
		"luminance_dim": rng.randf_range(0.08, 0.15),
		"era": era,
	}
	if GameEvents.has_signal("micro_interpretive_quick_cut_requested"):
		GameEvents.micro_interpretive_quick_cut_requested.emit(payload)
	await get_tree().create_timer(duration).timeout

func apply_scar(scar_id: StringName) -> void:
	_apply_level3_scar(scar_id, "")

func _play_arena_resolution_fx() -> void:
	if _arena == null or not is_instance_valid(_arena):
		_arena = get_node_or_null(arena_path)
	if _arena == null or not (_arena is CanvasItem):
		return
	var canvas: CanvasItem = _arena as CanvasItem
	var base_color: Color = canvas.modulate
	var flash_color: Color = Color(
		minf(base_color.r + 0.2, 1.0),
		minf(base_color.g + 0.2, 1.0),
		minf(base_color.b + 0.2, 1.0),
		base_color.a
	)
	var tween: Tween = create_tween()
	tween.set_trans(Tween.TRANS_SINE)
	tween.set_ease(Tween.EASE_OUT)
	tween.tween_property(canvas, "modulate", flash_color, 0.12)
	tween.set_ease(Tween.EASE_IN)
	tween.tween_property(canvas, "modulate", base_color, 0.18)

func end_run(ending_id: StringName) -> void:
	if _run_state.run_is_over or _is_game_over:
		return
	_run_state.forced_ending_id = ending_id
	_run_state.run_is_over = true
	_update_arena_visual_only()
	_register_run_end(String(ending_id))
	_enter_end_run("")

func start_next_bet_round() -> void:
	start_arena()

func reset_run() -> void:
	get_tree().paused = false
	Engine.time_scale = 1.0
	start_new_run()

func _open_bet_ui(_from_victory: bool = false) -> void:
	_open_level3_bet_ui()

func _open_level3_bet_ui() -> void:
	if _run_state.run_is_over or _is_game_over:
		return
	_waiting_for_bet = true
	_waiting_for_push_luck = false
	_resolve_ritual_reward_applied = false
	_set_runtime_gate_phase(RunPhase.PREP)
	_update_arena_visual_only()
	var offer: Array[Dictionary] = _build_level3_bet_offer()
	for offer_entry: Dictionary in offer:
		# The Registry page prints what a held seal would add in this arena.
		offer_entry["stake_gain"] = _stake_gain_for(StringName(str(offer_entry.get("id", ""))))
		# The family's odds are a profile; this says what today's conditions add.
		offer_entry["seal_conditions"] = _seal_conditions()
	_run_state.level3_current_offer = offer.duplicate(true)
	# Phase entry is metadata-only. All consumers see the complete offer and gates.
	_set_phase(RunPhase.BET_PRESENT, "open_level3_bet_ui")
	GameEvents.betting_opened.emit()
	var offer_payload: Dictionary = _betting_payload_factory.build_bet_offer_payload({"offer": offer})
	var emitted_offer: Array[Dictionary] = offer_payload.get("offer", []) as Array[Dictionary]
	_emit_crowd_favor("", "")
	_emit_ledger("", 0)
	_emit_bando("")
	_flow_log("bet_ui_opened", "arena=%d, bet_id=" % _run_state.arena_index)
	GameEvents.bet_ui_opened.emit(emitted_offer)
	GameEvents.bet_opened.emit()

func _build_level3_bet_offer() -> Array[Dictionary]:
	# Only the pages the player has opened (sealed pages, scar requirements) reach the offer.
	var available: Array[Dictionary] = []
	for bet: Dictionary in BetCatalogScript.level3_active_bets():
		if _is_level3_bet_offerable(bet):
			available.append(bet)
	var desired_count: int = available.size()
	var offer_seed: int = _compute_level3_offer_seed()
	var result: Dictionary = _betting_policy.build_bet_offer(
		offer_seed,
		_run_state.arena_index,
		_run_state.corruption,
		_run_state.glory,
		_run_state.doubles,
		_run_state.bets_history,
		{
			"available_bets": available,
			"desired_count": desired_count,
			"last_bet_offers": _run_state.last_bet_offers,
			"last_selected_bet_id": _run_state.last_selected_bet_id,
			"forced_archetype": _run_state.forced_next_pact_archetype,
			"registry_has_precedent": _registry_has_precedent,
			"registry_era": _registry_era,
			"signature_risk_bias": float(SaveManager.get_registry_evolution().get("signature", {}).get("risk_bias", 0.0)),
			"signature_fixed": bool(SaveManager.get_registry_evolution().get("fixed", false)),
			"era_progress": _registry_effect_progress() / 3.0,
			"level3_bet_behavior": LEVEL3_BET_BEHAVIOR,
			"high_risk_behaviors": [BET_DOUBLE_OR_DIE_L3, BET_DEBT_CHAIN, BET_BLOOD_TAX, BET_LAST_BREATH],
			"cash_out_behavior": BET_CASH_OUT,
		}
	)
	var picks: Array[Dictionary] = result.get("offer", []) as Array[Dictionary]
	_run_state.last_bet_offers = result.get("last_bet_offers", []) as Array[StringName]
	if bool(result.get("clear_forced_archetype", false)):
		_run_state.forced_next_pact_archetype = &""
	return picks

func _get_available_level3_bets() -> Array[Dictionary]:
	var available: Array[Dictionary] = []
	for bet_value: Dictionary in LEVEL3_BETS:
		var bet: Dictionary = bet_value as Dictionary
		if _is_level3_bet_allowed(bet):
			if _run_state.forced_next_pact_archetype != &"":
				var archetype: StringName = StringName(str(bet.get("archetype", "")))
				if archetype != _run_state.forced_next_pact_archetype:
					continue
			available.append(bet)
	if available.is_empty():
		if _run_state.forced_next_pact_archetype != &"":
			_run_state.forced_next_pact_archetype = &""
			for bet_value: Dictionary in LEVEL3_BETS:
				var bet: Dictionary = bet_value as Dictionary
				if _is_level3_bet_allowed(bet):
					available.append(bet)
			if available.is_empty():
				return LEVEL3_BETS.duplicate()
			return available
		return LEVEL3_BETS.duplicate()
	return available

func _is_level3_bet_unlocked(bet_id: StringName) -> bool:
	var unlock_id: StringName = BetCatalogScript.get_level3_pact_unlock(bet_id)
	if unlock_id == &"" or BASE_PACT_UNLOCKS.has(unlock_id):
		return true
	if BANDO_PACT_STEPS.has(unlock_id):
		# Only Orvo's ladder opens these sealed pages, every third step.
		return _bando_step() >= int(BANDO_PACT_STEPS[unlock_id])
	return _is_unlocked(unlock_id)

func _is_level3_bet_allowed(bet: Dictionary) -> bool:
	var bet_id: StringName = StringName(str(bet.get("id", "")))
	if bet_id == BET_DOUBLE_OR_DIE_L3 and _run_state.last_selected_bet_id == BET_DOUBLE_OR_DIE_L3:
		return false
	return _is_level3_bet_offerable(bet)

func _is_level3_bet_offerable(bet: Dictionary) -> bool:
	var bet_id: StringName = StringName(str(bet.get("id", "")))
	if bet_id == &"":
		return false
	if not _is_level3_bet_unlocked(bet_id):
		return false
	var blocked_scars: Array = bet.get("blocked_scars", []) as Array
	for scar_value in blocked_scars:
		if _has_scar(StringName(scar_value)):
			return false
	var required_scars: Array = bet.get("requires_scars", []) as Array
	for scar_value in required_scars:
		if not _has_scar(StringName(scar_value)):
			return false
	return true

func _get_run_seed_value() -> int:
	if _is_smoke_mode():
		var smoke_seed_text: String = OS.get_environment("GALLICUS_SMOKE_SEED").strip_edges()
		if smoke_seed_text.is_valid_int():
			return smoke_seed_text.to_int()
	return int(Time.get_unix_time_from_system())

func _compute_level3_seed(bet_id: StringName) -> int:
	var seed_value: int = _run_state.run_seed
	seed_value += _run_state.arena_index * 31
	seed_value += _run_state.escalation_level * 13
	seed_value += String(bet_id).hash() * 7
	var scars_hash: int = 0
	for scar_name: StringName in _run_state.scars_history:
		scars_hash += String(scar_name).hash() * 3
	seed_value += scars_hash
	seed_value += _risk_profile_seed_hash(_run_state.risk_profile) * 5
	return seed_value

func _compute_level3_offer_seed() -> int:
	var seed_value: int = _run_state.run_seed
	seed_value += _run_state.arena_index * 43
	seed_value += _run_state.escalation_level * 17
	seed_value += _run_state.scars_history.size() * 11
	seed_value += String(_run_state.last_selected_bet_id).hash() * 5
	return seed_value

func _initialize_scar_rng_state() -> void:
	if _run_state.scar_rng_state != 0:
		return
	var derived_seed: int = (_run_state.run_seed * 1103515245 + _run_counter * 12345) & 0x7fffffff
	if derived_seed <= 0:
		derived_seed = 1
	_run_state.scar_rng_state = derived_seed
	_run_state.scar_roll_index = 0

func _scar_roll(chance: float) -> bool:
	_initialize_scar_rng_state()
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.state = _run_state.scar_rng_state
	var safe_chance: float = clampf(chance, 0.0, 1.0)
	var success: bool = rng.randf() <= safe_chance
	_run_state.scar_rng_state = int(rng.state)
	_run_state.scar_roll_index += 1
	return success

func _sync_corruption_from_segni() -> void:
	# The Registry's deviation is the Segni the player sees, nothing hidden beside them.
	_run_state.corruption = clampi(_run_state.scars_payload.size() * CORRUPTION_PER_SEGNO, 0, CORRUPTION_MAX)
	run["corruption"] = _run_state.corruption

func _total_passive_scar_count() -> int:
	return _run_state.scar_double_count + _run_state.scar_pact_count

func _double_scar_base_chance(doubles_count: int) -> float:
	var idx: int = clampi(doubles_count - 1, 0, SCAR_DOUBLE_BASE_CHANCES.size() - 1)
	return SCAR_DOUBLE_BASE_CHANCES[idx]

func _try_apply_double_scar_pool(next_doubles_count: int) -> void:
	var base_chance: float = _double_scar_base_chance(next_doubles_count)
	var chance: float = base_chance * (1.0 / float(1 + _run_state.scar_double_count))
	if _scar_roll(chance):
		_run_state.scar_double_count += 1
		_run_state.volatility += 1
	if _total_passive_scar_count() > 0:
		_run_state.volatility += 1

func _try_apply_pact_scar_pool() -> void:
	var run_progress: int = mini(_run_state.arena_index, 5)
	var base_chance: float = clampf(SCAR_PACT_BASE_MIN + SCAR_PACT_STEP * float(run_progress), SCAR_PACT_BASE_MIN, SCAR_PACT_BASE_MAX)
	var chance: float = base_chance * (1.0 / float(1 + _run_state.scar_pact_count))
	if not _scar_roll(chance):
		return
	_run_state.scar_pact_count += 1
	_run_state.volatility += 1

func _compute_volatility_shift() -> int:
	if _run_state.volatility <= 0:
		return 0
	var trigger_chance: float = clampf(0.12 * float(_run_state.volatility), 0.0, 0.66)
	if not _scar_roll(trigger_chance):
		return 0
	var direction: int = 1 if _scar_roll(0.5) else -1
	var amplitude: int = mini(_run_state.volatility, SCAR_VOLATILITY_SHIFT_CAP)
	return direction * amplitude

func _autosave_run_checkpoint(flow_step: StringName, bet_id: StringName) -> void:
	if _run_state.run_is_over or _is_game_over:
		return
	if not RunSaveFlowStepContractScript.is_canonical_live_value(flow_step):
		push_error("RunManager: autosave requested with invalid run_save_flow_step=%s" % String(flow_step))
		return
	if RunSaveFlowStepContractScript.requires_bet_id(flow_step) and bet_id == &"":
		push_error("RunManager: autosave requested without bet_id for run_save_flow_step=%s" % String(flow_step))
		return
	_run_state.run_save_flow_step = flow_step
	_run_state.run_save_flow_bet_id = bet_id
	var runtime_fields: Dictionary = _save_boundary.build_run_payload(_run_state, run)
	var pacts_log: Array[Dictionary] = []
	for entry: PactLogEntry in _run_state.pacts_log:
		pacts_log.append(entry.to_dict())
	runtime_fields["scars"] = _serialize_run_scars(_run_state.scars)
	runtime_fields["pacts_log"] = pacts_log
	runtime_fields["scars_detail"] = _serialize_scars_detail()
	var saved := _save_system.save_run_payload(_save_continue_boundary.build_save_payload(_run_state, runtime_fields))
	if not saved:
		push_warning("RUN_WRITE_FAILED: checkpoint not updated")
	GameEvents.run_checkpoint_save_status_changed.emit(not saved)

func _apply_run_save_payload(payload: Dictionary) -> bool:
	_closure_ending_id = &""
	_registry_meta_committed_this_run = false
	_last_save_reject_reason = ""
	var result: Dictionary = _save_continue_boundary.apply_payload_to_state(_run_state, payload)
	if not bool(result.get("ok", false)):
		_last_save_reject_reason = str(result.get("reason", "invalid_continue_payload"))
		return false

	var run_state_data: Dictionary = result.get("run_state", {}) as Dictionary
	var applied_runtime: Dictionary = result.get("applied_runtime", {}) as Dictionary
	var parsed_scars: Array[Scar] = _parse_run_scars(run_state_data.get("scars", []) as Array)
	var parsed_pacts: Array[PactLogEntry] = _parse_pacts_log(run_state_data.get("pacts_log", []))
	var next_payload: Dictionary = {
		"arena_index": int(applied_runtime.get("arena_index", _run_state.arena_index)),

		"corruption": clampi(int(applied_runtime.get("corruption", 0)), 0, CORRUPTION_MAX),
		"glory": int(run_state_data.get("glory", _run_state.glory)),
	}

	_pact_sealed_sequence_id += 1
	_resolve_ritual_sequence_id += 1
	_resolving_ritual = false
	_resolving_arena = false
	_run_failed_emitted = false
	_run_ended_emitted = false
	_meta_unlock_emitted_this_run = false
	_run_state.run_finale_emitted = false
	_run_state.run_end_reason = ""
	_run_state.run_end_public_reason = ""
	_is_game_over = false
	_has_started_run = true
	_waiting_for_bet = false
	_waiting_for_push_luck = false
	_waiting_for_intermediate_choice = false

	_run_state.scars = parsed_scars
	_run_state.pacts_log = parsed_pacts
	_run_state.intermediate_pending_bet_id = &""
	_run_state.post_bet_pending_bet_id = &""
	_save_boundary.apply_run_payload(_run_state, run, next_payload)
	if not RunSaveFlowStepContractScript.is_canonical_live_value(_run_state.run_save_flow_step):
		_last_save_reject_reason = "invalid_run_save_flow_step:%s" % String(_run_state.run_save_flow_step)
		return false
	if RunSaveFlowStepContractScript.requires_bet_id(_run_state.run_save_flow_step):
		if _run_state.run_save_flow_bet_id == &"" and _run_state.current_bet_id != "":
			_run_state.run_save_flow_bet_id = StringName(_run_state.current_bet_id)
		if _run_state.run_save_flow_bet_id == &"":
			_last_save_reject_reason = "invalid_run_save_flow_step_missing_bet_id:%s" % String(_run_state.run_save_flow_step)
			return false
	_runstate_kernel.enforce_invariants(_run_state)
	_initialize_scar_rng_state()

	run["upgrades"] = {}

	if _run_state.level3_target_arenas <= 0:
		_run_state.level3_target_arenas = PERCORSO_MAX_ARENAS
	if _run_state.special_arena_index <= 0 and _run_state.level3_target_arenas > 0:
		_run_state.special_arena_index = _pick_special_arena_index(_run_state.level3_target_arenas)

	if result.has("scars_detail") and result["scars_detail"] is Array:
		_apply_scars_detail(result["scars_detail"] as Array)
	else:
		_emit_scars_updated()

	_level3_rng.seed = _run_state.run_seed
	GameEvents.set_gameplay_enabled(true)
	
	_emit_escalation_changed()
	_update_arena_visual_only()
	return true

func _reject_invalid_continue_payload(reason: String) -> void:
	var final_reason: String = reason
	if final_reason == "":
		final_reason = "invalid_continue_payload"
	_flow_log("continue_rejected", final_reason)
	push_warning("RUN_SAVE_REJECTED: %s" % final_reason)
	if final_reason != "backup_recovery_write_failed":
		_save_system.quarantine_run_set(final_reason)
	_set_phase(RunPhase.MAIN_MENU, "continue_rejected_invalid_save")
	if GameEvents != null and GameEvents.has_signal("continue_rejected"):
		GameEvents.continue_rejected.emit(final_reason)

func _resume_run_from_save(flow_step: StringName, bet_id: StringName) -> void:
	GameEvents.run_checkpoint_save_status_changed.emit(false)
	_emit_crowd_favor("", "")
	_emit_ledger("", 0)
	_emit_bando("")
	_waiting_for_bet = false
	_waiting_for_push_luck = false
	_waiting_for_intermediate_choice = false
	_run_state.intermediate_pending_bet_id = &""
	_run_state.post_bet_pending_bet_id = &""
	_set_runtime_gate_phase(RunPhase.PREP)
	_update_arena_visual_only()
	var resolved_bet: StringName = bet_id
	if resolved_bet == &"" and _run_state.current_bet_id != "":
		resolved_bet = StringName(_run_state.current_bet_id)
	match flow_step:
		RunSaveFlowStepContractScript.BET_SIGNED:
			if resolved_bet == &"":
				_reject_invalid_continue_payload("invalid_run_save_flow_step_missing_bet_id:%s" % String(flow_step))
				return
			_set_phase(RunPhase.BET_COMMITTED, "resume_signed_pact")
			_start_pact_sealed_ritual(resolved_bet)
		RunSaveFlowStepContractScript.INTERMEDIATE_CHOICE:
			if resolved_bet == &"":
				_reject_invalid_continue_payload("invalid_run_save_flow_step_missing_bet_id:%s" % String(flow_step))
				return
			_open_intermediate_choice(resolved_bet)
		RunSaveFlowStepContractScript.PUSH_LUCK:
			if resolved_bet == &"":
				_reject_invalid_continue_payload("invalid_run_save_flow_step_missing_bet_id:%s" % String(flow_step))
				return
			_open_push_luck_choice(resolved_bet)
		RunSaveFlowStepContractScript.BET_OFFER:
			_open_level3_bet_ui()
		_:
			_reject_invalid_continue_payload("invalid_run_save_flow_step_dispatch:%s" % String(flow_step))

func _serialize_stringname_array(items: Array) -> Array[String]:
	var values: Array[String] = []
	for item in items:
		var text: String = str(item)
		if text == "":
			continue
		values.append(text)
	return values

func _serialize_run_scars(items: Array) -> Array[Dictionary]:
	var values: Array[Dictionary] = []
	for item: Scar in items:
		values.append(item.to_dict())
	return values

func _parse_run_scars(items: Array) -> Array[Scar]:
	var values: Array[Scar] = []
	for item in items:
		var scar_data: Dictionary = item as Dictionary
		values.append(Scar.from_dict(scar_data))
	return values

func _serialize_scars_detail() -> Array[Dictionary]:
	var details: Array[Dictionary] = []
	for scar_value: Dictionary in _run_state.scars_payload:
		var detail: Dictionary = scar_value.duplicate(true)
		if detail.has("id"):
			detail["id"] = String(detail.get("id", ""))
		details.append(detail)
	return details

func _apply_scars_detail(details: Array) -> void:
	_run_state.scars_payload = []
	for value in details:
		if not (value is Dictionary):
			continue
		var detail: Dictionary = value as Dictionary
		if detail.has("id"):
			detail["id"] = StringName(str(detail.get("id", "")))
		_run_state.scars_payload.append(detail)
	_emit_scars_updated()

func _parse_pacts_log(values: Variant) -> Array[PactLogEntry]:
	var entries: Array[PactLogEntry] = []
	if not (values is Array):
		return entries
	var items: Array = values as Array
	for value in items:
		if not (value is Dictionary):
			continue
		var entry_data: Dictionary = value as Dictionary
		var entry: PactLogEntry = PactLogEntry.new()
		entry.bet_id = StringName(str(entry_data.get("bet_id", "")))
		entry.bet_name = str(entry_data.get("bet_name", ""))
		entry.arena_index = int(entry_data.get("arena_index", 0))
		entry.outcome = int(entry_data.get("outcome", PACT_OUTCOME_UNKNOWN))
		entries.append(entry)
	return entries

func _pick_crowd_intent() -> void:
	# Seeded by run, arena and exchange, so a resumed exchange shows the same
	# intent; the crowd never repeats itself twice in a row.
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = _run_state.run_seed + _run_state.arena_index * 97 + _run_state.crowd_exchange_index * 13 + 101
	var candidates: Array[String] = []
	for intent_id: String in CROWD_INTENT_ORDER:
		if intent_id != _run_state.crowd_intent:
			candidates.append(intent_id)
	_run_state.crowd_intent = candidates[rng.randi_range(0, candidates.size() - 1)]

func _crowd_answer(intent_id: String, choice_id: String) -> Dictionary:
	var intent: Dictionary = CROWD_INTENTS.get(intent_id, {}) as Dictionary
	var answer: Dictionary = (intent.get(choice_id, {}) as Dictionary).duplicate()
	if answer.is_empty():
		return {}
	var scar_id: StringName = StringName(str(answer.get("scar", "")))
	if scar_id != &"" and _has_run_scar(scar_id):
		answer["scar"] = ""
		answer["pressure"] = int(answer.get("pressure", 0)) + 1
		answer["text"] = CROWD_SAND_REPEAT_TEXT
	return answer

func _has_run_scar(scar_id: StringName) -> bool:
	# A Segno is written once per percorso (see upsert_run_scar).
	for existing_scar: StringName in _run_state.scars_history:
		if existing_scar == scar_id:
			return true
	return false

func get_crowd_exchange_view() -> Dictionary:
	if _run_state.crowd_intent == "":
		return {}
	var intent: Dictionary = CROWD_INTENTS.get(_run_state.crowd_intent, {}) as Dictionary
	return {
		"intent": _run_state.crowd_intent,
		"line": str(intent.get("line", "")),
		"exchange": _run_state.crowd_exchange_index + 1,
		"total": _crowd_exchanges_this_arena(),
		"placa_text": str(_crowd_answer(_run_state.crowd_intent, "placa").get("text", "")),
		"provoca_text": str(_crowd_answer(_run_state.crowd_intent, "provoca").get("text", "")),
	}

func _shift_escalation(delta: int) -> void:
	if delta == 0:
		return
	var previous_level: int = _run_state.escalation_level
	var next_level: int = clampi(previous_level + delta, 0, ESCALATION_MAX)
	_run_state.escalation_level = next_level
	_run_state.level3_max_escalation = maxi(_run_state.level3_max_escalation, next_level)
	_run_state.max_escalation = maxi(_run_state.max_escalation, next_level)
	if next_level != previous_level:
		_apply_escalation_threshold_events(previous_level, next_level)
		_emit_escalation_changed()

# Applies one answer to the crowd: favour, pressure, posta if the pact holds and
# the Segno it may cost. Favour at the top carries the subject (posta now);
# favour at the bottom turns the stands (a Segno and pressure).
func _resolve_crowd_exchange(choice_id: String) -> void:
	var answer: Dictionary = _crowd_answer(_run_state.crowd_intent, choice_id)
	var favor_delta: int = int(answer.get("favor", 0))
	_shift_escalation(int(answer.get("pressure", 0)))
	_run_state.intermediate_bonus_tier += int(answer.get("stake", 0))
	var scar_id: StringName = StringName(str(answer.get("scar", "")))
	if scar_id != &"":
		_apply_level3_scar(scar_id, CROWD_SAND_ORIGIN)
	var favor_before: int = _run_state.audience_score
	_run_state.audience_score = clampi(_run_state.audience_score + favor_delta, AUDIENCE_SCORE_MIN, AUDIENCE_SCORE_MAX)
	var event: String = ""
	# October 2026 rebalance (D): a triumph pays in Denari, not posta. The crowd
	# settles one step below its peak, so the next triumph takes another good answer.
	if _run_state.audience_score >= AUDIENCE_SCORE_MAX and favor_before < AUDIENCE_SCORE_MAX:
		event = "triumph"
		_run_state.crowd_triumphs += 1
		_run_state.audience_score = CROWD_TRIUMPH_SETTLE
		_ledger_change(LEDGER_TRIUMPH_DENARI, "La gradinata lancia monete: Denari +%d.")
	elif _run_state.audience_score <= AUDIENCE_SCORE_MIN:
		event = "riot"
		_run_state.crowd_riots += 1
		_ledger_change(LEDGER_RIOT_DENARI, "La rivolta costa: Denari -%d.")
		if _has_run_scar(SCAR_SHAME_MARK):
			_shift_escalation(2)
		else:
			_apply_level3_scar(SCAR_SHAME_MARK, CROWD_RIOT_ORIGIN)
			_shift_escalation(1)
		_run_state.audience_score = CROWD_RIOT_RESET
	_check_audience_condanne()
	_emit_crowd_favor(str(answer.get("text", "")), event)

func _emit_crowd_favor(note: String, event: String) -> void:
	GameEvents.crowd_favor_changed.emit({
		"favor": _run_state.audience_score,
		"min": AUDIENCE_SCORE_MIN,
		"max": AUDIENCE_SCORE_MAX,
		"note": note,
		"event": event,
		"cashout_blocked": _run_state.audience_score <= AUDIENCE_CASHOUT_DISABLE_THRESHOLD,
		"cashout_reduced": _run_state.audience_score <= AUDIENCE_CASHOUT_PENALTY_THRESHOLD,
	})

func _ledger_balance() -> int:
	return SaveManager.get_ledger_denari()

func _ledger_change(delta: int, note: String) -> void:
	# Once Vessa closes the book the last figure no longer moves.
	if delta == 0 or _final_ledger_closed():
		return
	var before: int = _ledger_balance()
	SaveManager.set_ledger_denari(maxi(before + delta, LEDGER_DEBT_FLOOR))
	delta = _ledger_balance() - before
	if delta == 0:
		return
	if delta > 0:
		_run_state.ledger_earned += delta
	else:
		_run_state.ledger_lost -= delta
	_emit_ledger(note, delta)

func _open_ledger_for_run() -> void:
	_run_state.banco_insured = false
	_run_state.ledger_earned = 0
	_run_state.ledger_lost = 0
	if not LEDGER_PERSISTS:
		SaveManager.set_ledger_denari(0)
	var seat_case: Dictionary = SaveManager.get_seat_case()
	if str(seat_case.choice) == "witness" and int(seat_case.era) == _registry_era:
		_shift_escalation(1)
	if str(SaveManager.get_final_era().ledger) == "crowd":
		_run_state.audience_score = clampi(_run_state.audience_score + FINAL_CROWD_FAVOR, AUDIENCE_SCORE_MIN, AUDIENCE_SCORE_MAX - 1)
		_check_audience_condanne()
		_emit_crowd_favor("La gradinata ricorda l'ultima cifra: Favore +2.", "")
	if SaveManager.consume_final_voice():
		_shift_escalation(FINAL_VOICE_PRESSURE)
		_emit_ledger("Vessa ricorda la voce: Pressione +2.", 0)
		return
	var balance: int = _ledger_balance()
	if balance < 0:
		# The debt follows the subject into the sand.
		_shift_escalation(LEDGER_DEBT_PRESSURE)
		if balance <= LEDGER_DEBT_BRAND_THRESHOLD and not _has_run_scar(SCAR_DEBT_BRAND):
			_apply_level3_scar(SCAR_DEBT_BRAND, LEDGER_DEBT_BRAND_ORIGIN)
		_emit_ledger("Vessa ricorda il debito: Pressione +1.", 0)
		return
	_emit_ledger("", 0)

func _receipt_deposit(glory: int, in_debt: bool) -> int:
	var base := floori(float(maxi(glory, 0)) / float(LEDGER_CASHOUT_GLORY_PER_DENARO))
	return base * LEDGER_DEBT_DEPOSIT_MULTIPLIER if in_debt else base

# Use the same net amount and deadline as settlement. -1 means no live bando.
func _receipt_preview(net_glory: int) -> Dictionary:
	var total := maxi(_run_state.glory + net_glory, 0)
	var closed := _final_ledger_closed()
	var gap := _bando_gap(total)
	var income := _receipt_deposit(total, _ledger_balance() < 0)
	return {
		"denari": 0 if closed else income + (BANDO_DENARI if gap == 0 else 0),
		"ledger_closed": closed,
		"bando_gap": gap,
		"total": total,
		"bonus": int(_compute_cashout_reward_bonus().glory_bonus),
		"deadline": _run_state.bando_deadline,
		"quota": _run_state.bando_quota,
		"short_path": _run_state.arenas_cleared < REGISTRY_EVIDENCE_MIN_ARENAS,
	}

func _settle_ledger_at_run_end(reason: String) -> void:
	# Determine debt relief before the bando reward can cross the zero boundary.
	var debt_at_settlement: bool = _ledger_balance() < 0
	_settle_bando_at_run_end(reason)
	if reason == "CASH_OUT":
		var deposit := _receipt_deposit(_run_state.glory, debt_at_settlement)
		if deposit > 0 and debt_at_settlement:
			_ledger_change(deposit, "Quietanza versata contro il debito: Denari +%d, il doppio.")
		elif deposit > 0:
			_ledger_change(deposit, "Quietanza versata: Denari +%d.")
		return
	if LEDGER_RUN_END_DENARI.has(reason):
		_ledger_change(int(LEDGER_RUN_END_DENARI[reason]), "Vessa iscrive il debito: Denari -%d.")

func _banco_price(item_id: String) -> int:
	var item: Dictionary = BANCO_ITEMS.get(item_id, {}) as Dictionary
	var price: int = int(item.get("price", 0)) + SaveManager.get_registry_era() * BANCO_ERA_SURCHARGE
	if item_id == "insure" and _seat_copy_insurance_discount():
		price -= 1
	return maxi(price, 1)

func _seat_copy_insurance_discount() -> bool:
	return SaveManager.get_seat_copy() == "copy" and SaveManager.get_seat_copy_era() == SaveManager.get_registry_era() and can_start_run()

func _banco_item_available(item_id: String) -> bool:
	match item_id:
		"favor":
			return _run_state.audience_score < AUDIENCE_SCORE_MAX - 1
		"pressure":
			return _run_state.escalation_level > 0
		"insure":
			return not _run_state.banco_insured
	return false

func get_banco_view() -> Dictionary:
	var balance: int = _ledger_balance()
	var closed: bool = _final_ledger_closed()
	var open_now: bool = _phase == RunPhase.BET_PRESENT and _waiting_for_bet and balance >= 0 and not closed
	var items: Array[Dictionary] = []
	var item_ids: Array[String] = BANCO_ITEM_ORDER.duplicate()
	if closed:
		item_ids.clear()
	for item_id: String in item_ids:
		var item: Dictionary = BANCO_ITEMS.get(item_id, {}) as Dictionary
		var price: int = _banco_price(item_id)
		items.append({
			"id": item_id,
			"title": "ASSICURA LA POSTA · SCONTO" if item_id == "insure" and _seat_copy_insurance_discount() else str(item.get("title", "")),
			"text": str(item.get("text", "")),
			"price": price,
			"available": open_now and price <= balance and _banco_item_available(item_id),
		})
	return {
		"denari": balance,
		"in_debt": balance < 0,
		"open": open_now,
		"closed": closed,
		"insured": _run_state.banco_insured,
		"items": items,
	}

func _emit_ledger(note: String, delta: int) -> void:
	GameEvents.ledger_changed.emit({
		"denari": _ledger_balance(),
		"delta": delta,
		"note": note,
		"banco": get_banco_view(),
	})

func _bando_step() -> int:
	return SaveManager.get_bando_step()

func _bando_quota_for(step: int) -> int:
	return BANDO_LADDER[clampi(step, 0, BANDO_LADDER.size() - 1)]

func _bando_deadline_for(step: int) -> int:
	return mini(BANDO_FIRST_DEADLINE + clampi(step, 0, BANDO_LADDER.size() - 1) / BANDO_STEPS_PER_EXTRA_ARENA, PERCORSO_MAX_ARENAS)

func _open_bando_for_run() -> void:
	if str(SaveManager.get_final_era().bando) != "":
		# Orvo announced his last bando: no further percorso opens one.
		_run_state.bando_status = ""
		_emit_bando("")
		return
	var step: int = _bando_step()
	_run_state.bando_quota = _bando_quota_for(step)
	_run_state.bando_deadline = _bando_deadline_for(step)
	_run_state.bando_status = "open"
	_run_state.seal_chain = 0
	if SaveManager.get_bando_acclaim():
		# The stands remember the last closed bando and cheer the entrance.
		SaveManager.set_bando_acclaim(false)
		_run_state.audience_score = clampi(_run_state.audience_score + BANDO_ACCLAIM_FAVOR, AUDIENCE_SCORE_MIN, AUDIENCE_SCORE_MAX - 1)
		_check_audience_condanne()
		_emit_crowd_favor("La gradinata ricorda il bando: Favore +2.", "")
	_emit_bando("")

func _ease_last_bando() -> void:
	# Orvo's low voice: the last bando asks the rung below and the whole percorso.
	if _run_state.bando_status != "open":
		return
	_run_state.bando_quota = BANDO_LADDER[maxi(clampi(_bando_step(), 0, BANDO_LADDER.size() - 1) - 1, 0)]
	_run_state.bando_deadline = PERCORSO_MAX_ARENAS
	_emit_bando("Ultimo bando: un gradino in meno, tutte le arene.")

func _refresh_bando_deadline() -> void:
	if _run_state.bando_status == "open" and _run_state.arena_index > _run_state.bando_deadline:
		_run_state.bando_status = "lapsed"
		_emit_bando("Il bando è scaduto.")
		return
	_emit_bando("")

func _bando_gap(total: int) -> int:
	if _run_state.bando_status != "open" or _run_state.arena_index > _run_state.bando_deadline:
		return -1
	return maxi(_run_state.bando_quota - total, 0)

func _settle_bando_at_run_end(reason: String) -> bool:
	if _run_state.bando_status != "open":
		return false
	var met: bool = reason == "CASH_OUT" and _bando_gap(_run_state.glory) == 0
	if not met:
		# Non abbastanza: the percorso closed while the bando was still in reach.
		_run_state.bando_reachable_at_close = reason != "CASH_OUT"
		_run_state.bando_status = "missed"
		_emit_bando("")
		return false
	_run_state.bando_status = "closed"
	var step: int = _bando_step()
	if step < BANDO_LADDER.size():
		SaveManager.set_bando_step(step + 1)
	SaveManager.set_bando_acclaim(true)
	_ledger_change(BANDO_DENARI, "Bando chiuso: Denari +%d.")
	_emit_bando("BANDO CHIUSO")
	return true

func _bando_prize_tale(step: int) -> String:
	# The racconto the next closed bando pays out, by title. After the farewell
	# no racconto is told (get_campaign_dialogue), so none is announced.
	if _registry_era >= 3:
		return ""
	var catalog = preload("res://scripts/content/campaign_dialogues.gd")
	for tale: Dictionary in catalog.TALES:
		# A racconto already told (its Era brought it) is no longer a prize.
		if int(tale.step) == step + 1 and not SaveManager.has_seen_campaign_dialogue(str(tale.id)):
			return str(catalog.SEQUENCES[str(tale.id)].title)
	return ""

func get_bando_view() -> Dictionary:
	var step: int = _bando_step()
	return {
		"step": step,
		"steps": BANDO_LADDER.size(),
		"quota": _run_state.bando_quota,
		"deadline": _run_state.bando_deadline,
		"status": _run_state.bando_status,
		"posta": maxi(_run_state.stake_glory, 0),
		"arena": _run_state.arena_index,
		"next_quota": _bando_quota_for(step),
		"next_deadline": _bando_deadline_for(step),
		"prize_tale": _bando_prize_tale(step),
		"prize_pacts": BANDO_PACT_STEPS.values().has(step + 1),
		"ladder_complete": step >= BANDO_LADDER.size(),
		"denari": 0 if _final_ledger_closed() else BANDO_DENARI,
		"last": str(SaveManager.get_final_era().bando) == "open",
	}

func _emit_bando(note: String) -> void:
	var payload: Dictionary = get_bando_view()
	payload["note"] = note
	GameEvents.bando_changed.emit(payload)

func get_seal_chain_multiplier() -> float:
	# What the next held seal is worth: its place in the chain.
	return SEAL_CHAIN_MULTIPLIERS[clampi(_run_state.seal_chain + 1, 0, SEAL_CHAIN_MULTIPLIERS.size() - 1)]

func _on_request_banco_purchase(item_id: String) -> void:
	_touch_request_activity("request_banco_purchase(%s)" % item_id)
	var view: Dictionary = get_banco_view()
	var chosen: Dictionary = {}
	for item_value: Dictionary in view.get("items", []) as Array:
		if str(item_value.get("id", "")) == item_id:
			chosen = item_value
	if chosen.is_empty() or not bool(chosen.get("available", false)):
		_emit_ledger("", 0)
		return
	var price: int = int(chosen.get("price", 0))
	match item_id:
		"favor":
			_run_state.audience_score = clampi(_run_state.audience_score + 2, AUDIENCE_SCORE_MIN, AUDIENCE_SCORE_MAX - 1)
			_check_audience_condanne()
			_emit_crowd_favor("Comprato al banco: Favore +2.", "")
		"pressure":
			_shift_escalation(-2)
		"insure":
			_run_state.banco_insured = true
	_ledger_change(-price, "Banco di Vessa: Denari -%d.")
	_autosave_run_checkpoint(RunSaveFlowStepContractScript.BET_OFFER, &"")

func _emit_escalation_changed() -> void:
	if not GameEvents.has_signal("escalation_changed"):
		return
	GameEvents.escalation_changed.emit(_run_state.escalation_level, ESCALATION_MAX)

func _get_current_arena_index() -> int:
	var arena_index: int = _run_state.arena_index
	if arena_index <= 0:
		arena_index = int(run.get("arena_index", 0))
	return arena_index

func _get_available_arena_theme_ids() -> Array[StringName]:
	var is_finita_unlocked: bool = _is_unlocked(CONDANNA_E_FINITA_COSI)
	var is_so_come_finisce_unlocked: bool = _is_unlocked(CONDANNA_SO_COME_FINISCE)
	return _arena_theme_policy.get_available_arena_theme_ids(is_finita_unlocked, is_so_come_finisce_unlocked)

func _pick_next_arena_theme() -> StringName:
	var arena_index: int = _get_current_arena_index()
	var themes: Array[StringName] = _get_available_arena_theme_ids()
	return _arena_theme_policy.pick_next_arena_theme(arena_index, themes)

func _emit_arena_theme_changed() -> void:
	if not GameEvents.has_signal("arena_theme_changed"):
		return
	_run_state.arena_theme_id = _pick_next_arena_theme()
	var theme_data: Dictionary = _arena_themes.get_theme(_run_state.arena_theme_id)
	var payload: Dictionary = _ui_payload_factory.build_arena_theme_payload(
		_run_state.arena_theme_id,
		str(theme_data.get("title", "")),
		str(theme_data.get("subtitle", "")),
		str(theme_data.get("bg_texture_path", "")),
		str(theme_data.get("overlay_texture_path", ""))
	)
	GameEvents.arena_theme_changed.emit(payload)

func _append_pact_log_entry(bet_id: StringName, bet_name: String) -> void:
	if bet_id == &"":
		return
	var entry: PactLogEntry = PactLogEntry.new()
	entry.bet_id = bet_id
	entry.bet_name = bet_name
	entry.arena_index = _get_current_arena_index()
	entry.outcome = PACT_OUTCOME_UNKNOWN
	_run_state.pacts_log.append(entry)

func _update_last_pact_outcome(bet_id: StringName, won: bool) -> void:
	if bet_id == &"":
		return
	if _run_state.pacts_log.is_empty():
		return
	var entry: PactLogEntry = _run_state.pacts_log[_run_state.pacts_log.size() - 1]
	if entry.bet_id != bet_id:
		return
	entry.outcome = PACT_OUTCOME_WIN if won else PACT_OUTCOME_LOSS

func _pick_special_arena_index(target_arenas: int) -> int:
	return _arena_theme_policy.pick_special_arena_index(target_arenas, _run_state.run_seed, _level3_rng)

func _maybe_activate_special_arena() -> void:
	_run_state.special_arena_active = false
	_run_state.special_arena_effect_applied = false
	var should_activate: bool = _arena_theme_policy.should_activate_special_arena(_run_state.arena_index, _run_state.special_arena_index, _run_state.special_arena_id)
	if not should_activate:
		return
	_run_state.special_arena_id = _arena_theme_policy.pick_special_arena_id(_run_state.run_seed, _run_state.arena_index, _level3_rng)
	_run_state.special_arena_active = true
	_emit_special_arena_started()

func _emit_special_arena_started() -> void:
	if not GameEvents.has_signal("special_arena_started"):
		return
	if _run_state.special_arena_id == &"":
		return
	var payload: Dictionary = _ui_payload_factory.build_special_arena_payload(
		_run_state.special_arena_id,
		_get_special_arena_title(_run_state.special_arena_id),
		_get_special_arena_description(_run_state.special_arena_id),
		_run_state.arena_index
	)
	GameEvents.special_arena_started.emit(payload)

func _get_special_arena_title(arena_id: StringName) -> String:
	return _arena_theme_policy.get_special_arena_title(arena_id)

func _get_special_arena_description(arena_id: StringName) -> String:
	return _arena_theme_policy.get_special_arena_description(arena_id)

func _apply_special_arena_pre_resolution() -> void:
	if not _run_state.special_arena_active:
		return
	if _run_state.special_arena_effect_applied:
		return
	if _run_state.special_arena_id == SPECIAL_ARENA_SILENCE:
		_run_state.escalation_level = maxi(_run_state.escalation_level + 1, 1)
		_try_register_risk_threshold_scar()
		_run_state.level3_max_escalation = maxi(_run_state.level3_max_escalation, _run_state.escalation_level)
		_run_state.max_escalation = maxi(_run_state.max_escalation, _run_state.escalation_level)
		_run_state.special_arena_effect_applied = true
		_emit_escalation_changed()

func _apply_special_arena_post_resolution(result: ArenaResult, failed: bool) -> void:
	if not _run_state.special_arena_active:
		return
	if _run_state.special_arena_id == SPECIAL_ARENA_ASH and not _run_state.run_is_over and not _is_game_over:
		_apply_special_arena_ash_reward(result, failed)
	if _run_state.special_arena_id == SPECIAL_ARENA_DISPREZZO:
		_run_state.special_arena_cashout_lock_reason = "Arena del Disprezzo: quietanza vietata."
	if _run_state.special_arena_id == SPECIAL_ARENA_VERGOGNA:
		_run_state.audience_score = clampi(_run_state.audience_score - 1, AUDIENCE_SCORE_MIN, AUDIENCE_SCORE_MAX)
	_run_state.special_arena_active = false
	_run_state.special_arena_effect_applied = false

func _apply_special_arena_ash_reward(result: ArenaResult, failed: bool) -> void:
	if _run_state.special_arena_effect_applied:
		return

	if not failed and result.won:
		_run_state.glory = maxi(_run_state.glory + 1, 0)
	var scar_id: StringName = _pick_special_arena_scar()
	if scar_id != &"":
		_apply_level3_scar(scar_id, "Arena di Cenere")
	_run_state.special_arena_effect_applied = true

func _pick_special_arena_scar() -> StringName:
	var options: Array[StringName] = [SCAR_SHAME_MARK, SCAR_CRACKED_BONES, SCAR_RUSTED_ARMOR]
	for scar_id: StringName in options:
		if not _has_scar(scar_id):
			return scar_id
	return &""

func _select_risk_profile() -> void:
	if LEVEL3_RISK_PROFILES.is_empty():
		_run_state.risk_profile = &""
		return
	var pool: Array[Dictionary] = LEVEL3_RISK_PROFILES.duplicate()
	if _run_state.last_risk_profile != &"" and pool.size() > 1:
		var filtered: Array[Dictionary] = []
		for profile_value: Dictionary in pool:
			var profile_id: StringName = StringName(str(profile_value.get("id", "")))
			if profile_id != _run_state.last_risk_profile:
				filtered.append(profile_value)
		if filtered.size() > 0:
			pool = filtered
	_level3_rng.seed = _compute_level3_risk_seed()
	var idx: int = _weighted_pick_risk_index(pool)
	var chosen: Dictionary = pool[idx] as Dictionary
	var chosen_id: StringName = StringName(str(chosen.get("id", "")))
	_run_state.risk_profile = chosen_id
	_run_state.last_risk_profile = chosen_id

func _weighted_pick_risk_index(pool: Array[Dictionary]) -> int:
	var total_weight: int = 0
	for profile_value: Dictionary in pool:
		var weight: int = int(profile_value.get("weight", 1))
		weight = maxi(weight, 0)
		total_weight += weight
	if total_weight <= 0:
		return 0
	var roll: int = _level3_rng.randi_range(1, total_weight)
	var running: int = 0
	for idx in range(pool.size()):
		var weight: int = int(pool[idx].get("weight", 1))
		weight = maxi(weight, 0)
		running += weight
		if roll <= running:
			return idx
	return maxi(pool.size() - 1, 0)

func _compute_level3_risk_seed() -> int:
	var seed_value: int = _run_state.run_seed
	seed_value += _run_state.arena_index * 19
	seed_value += _run_state.escalation_level * 7
	seed_value += _risk_profile_seed_hash(_run_state.last_risk_profile) * 3
	return seed_value

func _risk_profile_seed_hash(profile_id: StringName) -> int:
	# Preserve pre-cleanup deterministic seeds while keeping live profile ids ritual-named.
	match profile_id:
		RISK_HEAVY_PRESSURE:
			return "BRUISER".hash()
		RISK_EDGE_BALANCE:
			return "DUELIST".hash()
		RISK_CROWD_PRESSURE:
			return "SWARM".hash()
		RISK_SEVERE_JUDGMENT:
			return "EXECUTIONER".hash()
		RISK_VOLATILE_RECORD:
			return "TRICKSTER".hash()
		_:
			return String(profile_id).hash()

func _log_level3_arena_result(bet_id: StringName, result: ArenaResult, scars_applied: Array[StringName]) -> void:
	var scar_names: Array[String] = []
	var bet_token: String = BetCatalogScript.get_bet_identity_token(bet_id)
	for scar_name: StringName in scars_applied:
		scar_names.append(String(scar_name))
	print(
		"Level3 Arena Result | seed=",
		_run_state.run_seed,
		" arena=",
		_run_state.arena_index,
		" bet=",
		bet_token,
		" risk=",
		String(_run_state.risk_profile),
		" won=",
		result.won,
		" condemnation_flag=",
		result.condemnation_flag,
		" scars_applied=",
		scar_names
	)

func _get_active_scar_ids() -> Array[StringName]:
	var scar_ids: Array[StringName] = []
	for scar: Dictionary in _run_state.scars_payload:
		var scar_id: StringName = StringName(str(scar.get("id", "")))
		if scar_id != &"":
			scar_ids.append(scar_id)
	return scar_ids

func _resolve_level3_arena() -> ArenaResult:
	var result: ArenaResult = ArenaResult.new()
	var effective_escalation: int = _run_state.escalation_level
	if _registry_has_precedent:
		effective_escalation += 1
	var volatility_shift: int = _compute_volatility_shift()
	var outcome_seed: int = _compute_level3_seed(_run_state.active_bet_id) + volatility_shift * 97
	var adjusted_escalation: int = maxi(effective_escalation + volatility_shift, 0)
	var payload: Dictionary = _outcome_system.resolve_level3_arena(
		_level3_rng,
		outcome_seed,
		adjusted_escalation,
		_get_active_scar_ids(),
		_run_state.risk_profile,
		LEVEL3_RISK_PROFILES,
		float(BetCatalogScript.get_pact_family_profile(_run_state.active_bet_id).get("win_mod", 0.0)) + float(_run_state.audience_score) * CROWD_FAVOR_SEAL_STEP
	)
	result.won = bool(payload.get("won", false))
	result.condemnation_flag = bool(payload.get("condemnation_flag", false))
	var notes_payload: Array = payload.get("notes", []) as Array
	result.notes.clear()
	for note_value: Variant in notes_payload:
		result.notes.append(StringName(str(note_value)))
	return result

func _seal_conditions() -> Dictionary:
	# What moves the first strike besides the pact family, as _resolve_level3_arena reads it.
	var pressure: int = _run_state.escalation_level + (1 if _registry_has_precedent else 0)
	var weighing_scars: int = 0
	for scar_id: StringName in [SCAR_CRACKED_BONES, SCAR_OPEN_WOUND, SCAR_SHAME_MARK, SCAR_ONE_EYE, SCAR_DEBT_BRAND]:
		if _get_active_scar_ids().has(scar_id):
			weighing_scars += 1
	return {"favor": _run_state.audience_score, "pressure": pressure, "scars": weighing_scars}

func _get_level3_bet_behavior(bet_id: StringName) -> StringName:
	var mapped: StringName = BetCatalogScript.map_level3_behavior(bet_id)
	return StringName(str(mapped))

func _handle_level3_loss_ritual(bet_id: StringName, _result: ArenaResult) -> Array[StringName]:
	_waiting_for_push_luck = false
	_waiting_for_bet = false
	_set_runtime_gate_phase(RunPhase.PREP)
	var scars_applied: Array[StringName] = []
	var behavior_id: StringName = _get_level3_bet_behavior(bet_id)
	var consequence: Dictionary = _outcome_system.build_level3_loss_consequence(
		bet_id,
		behavior_id,
		_run_state.risk_profile,
		_run_state.provoke_armed,
		_run_state.level3_next_loss_adverse_cost,
		SCAR_OPEN_WOUND_ADVERSE_COST
	)
	var end_reason: String = str(consequence.get("end_reason", ""))
	if end_reason == "PROVOCA_FAIL":
		_run_state.provoke_armed = false
		_register_run_end("PROVOCA_FAIL")
		_enter_end_run("")
		return scars_applied
	if end_reason == "THE_FOOL":
		_register_run_end("DOUBLE_OR_DIE")
		end_run(&"THE_FOOL")
		return scars_applied
	var cashout_lock_min: int = int(consequence.get("cashout_lock_min", -1))
	if cashout_lock_min >= 0:
		_run_state.cashout_lock_remaining = maxi(_run_state.cashout_lock_remaining, cashout_lock_min)
	var scar_id: StringName = StringName(str(consequence.get("scar_id", "")))
	if scar_id != &"":
		var scar_origin: String = str(consequence.get("scar_origin", ""))
		_apply_level3_scar(scar_id, scar_origin)
		scars_applied.append(scar_id)
	if bool(consequence.get("clear_next_loss_adverse_cost", false)):
		_run_state.level3_next_loss_adverse_cost = 0
	if bool(consequence.get("reset_reward_tier", false)):
		_run_state.level3_reward_tier = 1
	if bool(consequence.get("reset_escalation", false)):
		_run_state.escalation_level = 0
	_emit_escalation_changed()
	_resolve_ritual_reward_applied = true
	return scars_applied

func _apply_level3_scar(scar_id: StringName, origin: String) -> void:
	var scar_def: Dictionary = _get_scar_def(scar_id)
	if scar_def.is_empty():
		return
	var narrative_text: String = str(scar_def.get("narrative_text", scar_def.get("story", "")))
	var effect_text: String = str(scar_def.get("effect_text", scar_def.get("effect", "")))
	var scar: Dictionary = {
		"id": scar_id,
		"name": str(scar_def.get("name", "")),
		"origin": origin,
		"effect": str(scar_def.get("effect", "")),
		"effect_text": effect_text,
		"story": str(scar_def.get("story", "")),
		"narrative_text": narrative_text,
		"short_desc": str(scar_def.get("short_desc", "")),
		"visual_tag": str(scar_def.get("visual_tag", "")),
		"tags": scar_def.get("tags", []) as Array,
	}
	_add_scar(scar)

func _get_scar_def(scar_id: StringName) -> Dictionary:
	return _scar_catalog.get_scar(scar_id)

func _ensure_arena_context() -> void:
	return

func _ensure_input_map() -> void:
	var actions: Dictionary = {
		# Sistema
		"pause": [KEY_ESCAPE],
	}

	for action_name: String in actions.keys():
		if not InputMap.has_action(action_name):
			InputMap.add_action(action_name)

		var existing: Dictionary = {}
		for ev: InputEvent in InputMap.action_get_events(action_name):
			if ev is InputEventKey:
				existing[ev.keycode] = true

		var keycodes: Array = actions[action_name] as Array
		for keycode: int in keycodes:
			if not existing.has(keycode):
				var iev: InputEventKey = InputEventKey.new()
				iev.keycode = keycode
				InputMap.action_add_event(action_name, iev)

	print("InputMap ensured: system bindings ready")

func _apply_phase_result(res: PhaseResult) -> void:
	if res == null or not res.handled:
		return
	for event_name: String in res.emit_events:
		_flow_event_router.emit_by_name(event_name, res.ui_payload)
	if res.next_phase >= 0:
		_set_phase(res.next_phase, "apply_phase_result")

func _mut_pyl_cashout(_step: Dictionary) -> void:
	request_take_payout()

func _mut_pyl_double(_step: Dictionary) -> void:
	request_push_your_luck()

func _mut_pyl_condanna(_step: Dictionary) -> void:
	_handle_push_luck_condanna()

func _mut_intro_confirm(_step: Dictionary) -> void:
	request_confirm_pact()

func _mut_intm_select(step: Dictionary) -> void:
	if not step.has("index"):
		_report_mutation_executor_error("INTM_SELECT missing index")
		return
	request_choose_mid(int(step.get("index", -1)))

func _mut_gameover_show_menu(_step: Dictionary) -> void:
	request_quit_to_menu()

func _mut_gameover_next_bet(_step: Dictionary) -> void:
	_start_level3_run()

func _mut_gameover_restart(_step: Dictionary) -> void:
	request_new_game()

func _mut_mainmenu_new_run(_step: Dictionary) -> void:
	_clear_run_from_executor()
	request_new_game()

func _mut_mainmenu_continue_run(_step: Dictionary) -> void:
	request_load_continue()

func _mut_mainmenu_show_menu(_step: Dictionary) -> void:
	request_quit_to_menu()

func _apply_state_mutation(mutation_name: String) -> void:
	_apply_state_mutation_step({"name": mutation_name})

func _build_flow_executor_hooks() -> RunFlowExecutorHooks:
	return RunFlowExecutorHooksScript.new(
		Callable(self, "_flow_log"),
		Callable(self, "_autosave_run_checkpoint_from_executor"),
		Callable(self, "_set_phase"),
		Callable(self, "_end_run_from_pyl"),
		Callable(self, "_report_mutation_executor_error")
	)

func _apply_state_mutation_step(step: Dictionary) -> void:
	_flow_mutation_registry.apply(step)

func _autosave_run_checkpoint_from_executor(checkpoint: StringName) -> void:
	_autosave_run_checkpoint(checkpoint, &"")

func _clear_run_from_executor() -> void:
	_save_system.clear_run()

func _report_mutation_executor_error(message: String) -> void:
	push_error(message)

func _end_run_from_pyl(reason: String) -> void:
	if reason != "":
		_register_run_end(reason)
	end_run(&"")

func _apply_mutation_plan(res: PhaseResult) -> void:
	_flow_executor.apply_mutation_plan(res)

func _route_guarded_phase_request(
	request_name: String,
	allowed_phases: Array[RunPhase],
	handler: Variant,
	payload: Dictionary,
	legacy_callback: Callable = Callable()
) -> bool:
	if not _guard_request_phase(request_name, allowed_phases):
		return false
	if handler == null:
		if legacy_callback.is_valid():
			legacy_callback.call()
		return true
	var typed_handler: RunPhaseHandlerBase = handler as RunPhaseHandlerBase
	if typed_handler == null:
		return false
	return _request_router.route_guarded_phase_request(
		request_name,
		allowed_phases,
		payload,
		_run_state,
		Callable(self, "_guard_request_phase"),
		Callable(typed_handler, "handle_request"),
		Callable(self, "_apply_mutation_plan")
	)

func _dispatch_phase_request(request_name: String, payload: Dictionary) -> PhaseResult:
	var handler: RunPhaseHandlerBase = _phase_handler_map.get(_phase, null)
	if handler != null and handler.can_accept_request(request_name):
		var result: PhaseResult = handler.handle_request(request_name, _run_state, payload)
		if result.handled:
			return result
	if request_name == "request_new_run" or request_name == "request_continue_run" or request_name == "request_show_main_menu":
		if not _phase_main_menu_handler.can_accept_request(request_name):
			return PhaseResult.new()
		return _phase_main_menu_handler.handle_request(request_name, _run_state, payload)
	return PhaseResult.new()

# FLOW: MainMenu -> GameEvents.request_new_run -> RunManager.start_new_run -> UI updates
# Preconditions: RunManager exists (group "run_manager") and listens to GameEvents.request_new_run.
# Postconditions: Active run state is reset and GameEvents.run_started is emitted.
func _on_request_new_run() -> void:
	if not can_start_run():
		request_new_game()
		return
	var allowed_phases: Array[RunPhase] = [RunPhase.NONE, RunPhase.PREP, RunPhase.LIVE, RunPhase.GAME_OVER, RunPhase.MAIN_MENU, RunPhase.RUN_INIT, RunPhase.BET_PRESENT, RunPhase.BET_COMMITTED, RunPhase.INTERMEDIATE_CHOICE, RunPhase.PUSH_YOUR_LUCK, RunPhase.NEXT_BET]
	_route_guarded_phase_request("request_new_run", allowed_phases, _phase_main_menu_handler, {})
	return

func _on_request_reset_run() -> void:
	_touch_request_activity("request_reset_run()")
	_route_guarded_phase_request("request_reset_run", [RunPhase.MAIN_MENU, RunPhase.NONE, RunPhase.GAME_OVER], _phase_main_menu_handler, {})
	return

func _on_request_retry_run() -> void:
	_touch_request_activity("request_retry_run()")
	_route_guarded_phase_request("request_retry_run", [RunPhase.GAME_OVER], _phase_game_over_handler, {})
	return

func _on_request_continue_run() -> void:
	var allowed_phases: Array[RunPhase] = [RunPhase.NONE, RunPhase.PREP, RunPhase.LIVE, RunPhase.GAME_OVER, RunPhase.MAIN_MENU, RunPhase.RUN_INIT, RunPhase.BET_PRESENT, RunPhase.BET_COMMITTED, RunPhase.INTERMEDIATE_CHOICE, RunPhase.PUSH_YOUR_LUCK, RunPhase.NEXT_BET]
	_route_guarded_phase_request("request_continue_run", allowed_phases, _phase_main_menu_handler, {})
	return

func _on_request_reset_campaign() -> void:
	_touch_request_activity("request_reset_campaign()")
	if not _guard_request_phase("request_reset_campaign", [RunPhase.MAIN_MENU, RunPhase.NONE, RunPhase.GAME_OVER]):
		return
	# A new campaign: the profile forgets everything but the settings, Archive included.
	# Cached campaign state reloads from the profile.
	SaveManager.reset_campaign()
	_registry_has_precedent = false
	_registry_pressure = SaveManager.get_registry_pressure()
	_registry_era = clampi(SaveManager.get_registry_era(), 0, 4)
	_register_state = RegisterState.new()
	if GameEvents.has_signal("campaign_reset"):
		GameEvents.campaign_reset.emit()

func _on_request_show_main_menu() -> void:
	var allowed_phases: Array[RunPhase] = [RunPhase.MAIN_MENU, RunPhase.NONE, RunPhase.GAME_OVER, RunPhase.RUN_INIT, RunPhase.BET_PRESENT, RunPhase.BET_COMMITTED, RunPhase.INTERMEDIATE_CHOICE, RunPhase.PUSH_YOUR_LUCK, RunPhase.NEXT_BET]
	_route_guarded_phase_request("request_show_main_menu", allowed_phases, _phase_main_menu_handler, {})
	return

func _on_request_intro_select_bet(bet_id: String) -> void:
	_touch_request_activity("request_intro_select_bet(bet_id=%s)" % bet_id)
	select_bet(StringName(bet_id))
	return

func _on_request_intro_confirm() -> void:
	_touch_request_activity("request_intro_confirm()")
	_route_guarded_phase_request("request_intro_confirm", [RunPhase.BET_PRESENT], _phase_bet_present_handler, {})
	return

func _on_request_mid_choice_select(index: int) -> void:
	_touch_request_activity("request_mid_choice_select(index=%d)" % index)
	_flow_logger.log_request("request_mid_choice_select", "index=%d" % index)
	_route_guarded_phase_request("request_mid_choice_select", [RunPhase.INTERMEDIATE_CHOICE], _phase_intermediate_choice_handler, {"index": index})
	return

func _on_request_pyl_cashout() -> void:
	_touch_request_activity("request_pyl_cashout()")
	_flow_logger.log_request("request_pyl_cashout")
	_route_guarded_phase_request("request_pyl_cashout", [RunPhase.PUSH_YOUR_LUCK], _phase_push_your_luck_handler, {})
	return

func _on_request_pyl_condanna() -> void:
	_touch_request_activity("request_pyl_condanna()")
	_flow_logger.log_request("request_pyl_condanna")
	_route_guarded_phase_request("request_pyl_condanna", [RunPhase.PUSH_YOUR_LUCK], _phase_push_your_luck_handler, {})
	return

func _on_request_pyl_double() -> void:
	_touch_request_activity("request_pyl_double()")
	_flow_logger.log_request("request_pyl_double")
	_route_guarded_phase_request("request_pyl_double", [RunPhase.PUSH_YOUR_LUCK], _phase_push_your_luck_handler, {})
	return

func _on_request_end_run_restart() -> void:
	_touch_request_activity("request_end_run_restart()")
	_route_guarded_phase_request("request_end_run_restart", [RunPhase.GAME_OVER], _phase_game_over_handler, {})
	return

func _on_request_end_run_next_bet() -> void:
	_touch_request_activity("request_end_run_next_bet()")
	_route_guarded_phase_request("request_end_run_next_bet", [RunPhase.GAME_OVER], _phase_game_over_handler, {})
	return

func _on_request_end_run_quit() -> void:
	_touch_request_activity("request_end_run_quit()")
	_route_guarded_phase_request("request_end_run_quit", [RunPhase.GAME_OVER], _phase_game_over_handler, {})
	return

func _on_request_place_bet(bet_id: String, _stake: int) -> void:
	select_bet(StringName(bet_id))
	return

func _on_request_ritual_advance(kind: String) -> void:
	_touch_request_activity("request_ritual_advance(kind=%s)" % kind)
	var normalized: String = kind.strip_edges().to_lower()
	if normalized == "pact" and _phase == RunPhase.BET_COMMITTED:
		_ritual_advance_pact_requested = true
		return
	# Canonical resolve flow is ritual-driven and does not enter RunPhase.RESOLUTION.
	if normalized == "strike" and _resolving_ritual:
		_strike_seal()
		return
	if normalized == "show_scar" and _resolving_ritual:
		_show_scar_to_save_seal()
		return
	if normalized == "resolve" and _resolving_ritual:
		# Raising the hand keeps what the seal has held so far; while a cracked
		# seal waits on a shown Segno, the same intent lets it give way.
		if _seal_strike_count <= 0 or _ritual_advance_resolve_requested:
			return
		if _seal_awaiting_scar_choice:
			_seal_awaiting_scar_choice = false
		elif _seal_strike_count < SEAL_MAX_STRIKES:
			_run_state.safe_decisions += 1
		_ritual_advance_resolve_requested = true
		return

func _reset_seal_strikes() -> void:
	_seal_strike_count = 0
	_seal_extra_strikes_held = 0
	_seal_pending_result = null
	_seal_awaiting_scar_choice = false
	_seal_hold_until_seconds = 0.0
	_resolve_ritual_elapsed_seconds = 0.0

func _strike_seal() -> void:
	# Each strike is a visible test: the first one is the arena roll, every
	# further strike risks the held seal for more posta.
	if _ritual_advance_resolve_requested or _seal_awaiting_scar_choice or _seal_strike_count >= SEAL_MAX_STRIKES:
		return
	var bet_id: StringName = _run_state.active_bet_id
	var held: bool = true
	if _seal_strike_count == 0:
		# Special arenas weigh on the roll exactly as they did before the strikes.
		_apply_special_arena_pre_resolution()
		_seal_pending_result = _resolve_level3_arena()
		held = _seal_pending_result.won
	else:
		_run_state.risky_decisions += 1
		_level3_rng.seed = _compute_level3_seed(bet_id) + _seal_strike_count * 7919
		held = _level3_rng.randf() <= _seal_extra_strike_hold(_seal_strike_count)
		if OS.get_environment("GALLICUS_SMOKE") == "1" and OS.get_environment("GALLICUS_SMOKE_SCENARIO") == "FULL_RUN":
			held = true
		if held:
			_seal_extra_strikes_held += 1
		else:
			_seal_pending_result.won = false
	# A broken strike breaks the chain; a held seal joins it when the arena banks it.
	if not held:
		_run_state.seal_chain = 0
	_seal_strike_count += 1
	var can_strike_again: bool = held and _seal_strike_count < SEAL_MAX_STRIKES and not (_run_state.run_is_over or _is_game_over)
	_seal_awaiting_scar_choice = not held and _can_show_scar()
	if not can_strike_again and not _seal_awaiting_scar_choice:
		_seal_hold_until_seconds = _resolve_ritual_elapsed_seconds + SEAL_VERDICT_HOLD_SECONDS
		_ritual_advance_resolve_requested = true
	_flow_log("seal_strike", "arena=%d, strike=%d, held=%s" % [_run_state.arena_index, _seal_strike_count, str(held)])
	GameEvents.seal_strike_resolved.emit(_build_seal_strike_payload(bet_id, held, can_strike_again))

func _can_show_scar() -> bool:
	# Showing a Segno needs one already on the body, once per percorso.
	return not _run_state.scar_shown_this_run and not _run_state.scars_history.is_empty()

func _show_scar_to_save_seal() -> void:
	if not _seal_awaiting_scar_choice or _seal_pending_result == null or _ritual_advance_resolve_requested:
		return
	_seal_awaiting_scar_choice = false
	_run_state.scar_shown_this_run = true
	_run_state.risky_decisions += 1
	# The seal holds, but the body pays: the shown Segno deepens into a new one.
	# Bones already cracked cannot crack again: the stands take Pressione instead.
	_seal_pending_result.won = true
	if _has_run_scar(SCAR_CRACKED_BONES):
		_shift_escalation(1)
	else:
		_apply_level3_scar(SCAR_CRACKED_BONES, SCAR_SHOWN_ORIGIN)
	# The body saved the seal, not the hand: the chain starts again from it.
	_run_state.seal_chain = 0
	_seal_hold_until_seconds = _resolve_ritual_elapsed_seconds + SEAL_VERDICT_HOLD_SECONDS
	_ritual_advance_resolve_requested = true
	var payload: Dictionary = _build_seal_strike_payload(_run_state.active_bet_id, true, false)
	payload["scar_shown"] = true
	_flow_log("seal_scar_shown", "arena=%d, strike=%d" % [_run_state.arena_index, _seal_strike_count])
	GameEvents.seal_strike_resolved.emit(payload)

func _seal_extra_strike_hold(strike_index: int) -> float:
	return SEAL_EXTRA_STRIKE_HOLD[clampi(strike_index - 1, 0, SEAL_EXTRA_STRIKE_HOLD.size() - 1)]

func _build_seal_strike_payload(bet_id: StringName, held: bool, can_strike_again: bool) -> Dictionary:
	# Same arithmetic as _add_held_seal_to_stake, so the announced gain is the paid one.
	var multiplier: float = get_seal_chain_multiplier()
	var held_total: int = _held_seal_gain(bet_id, _seal_extra_strikes_held)
	var next_gain: int = _held_seal_gain(bet_id, _seal_extra_strikes_held + 1) - held_total
	return {
		"strike": _seal_strike_count,
		"max_strikes": SEAL_MAX_STRIKES,
		"held": held,
		"can_strike_again": can_strike_again,
		"held_gain": held_total if held else 0,
		"next_gain": next_gain if can_strike_again else 0,
		"chain": _run_state.seal_chain + 1 if held else 0,
		"chain_multiplier": multiplier if held else 1.0,
		"can_show_scar": _seal_awaiting_scar_choice,
		"bando_strike": can_strike_again and _bando_open_now(),
		"next_odds": SEAL_EXTRA_STRIKE_ODDS[clampi(_seal_strike_count - 1, 0, SEAL_EXTRA_STRIKE_ODDS.size() - 1)] if can_strike_again else "",
	}

func _apply_intermediate_choice(choice_id: String) -> void:
	var normalized_choice: String = choice_id.strip_edges().to_lower()
	if normalized_choice != "placa" and normalized_choice != "provoca":
		return
	if _run_state.arena_index == 1 and _run_state.campaign_gesture_echo_slot >= 0:
		SaveManager.mark_campaign_gesture_echo_answered(_run_state.campaign_gesture_echo_slot)
	_waiting_for_intermediate_choice = false
	if _run_state.crowd_intent == "":
		_start_crowd_exchanges()
	match normalized_choice:
		"placa":
			_run_state.safe_decisions += 1
			_run_state.crowd_exchange_bows += 1
		"provoca":
			_run_state.risky_decisions += 1
			_run_state.crowd_exchange_challenges += 1
			_run_state.crowd_arena_challenges += 1
	_resolve_crowd_exchange(normalized_choice)
	var bet_id: StringName = _run_state.intermediate_pending_bet_id
	if bet_id == &"":
		bet_id = _run_state.last_selected_bet_id
	_run_state.crowd_exchange_index += 1
	if _run_state.crowd_exchange_index < _crowd_exchanges_this_arena():
		# The next exchange: a new intent, same phase, same gesture surface.
		_pick_crowd_intent()
		_waiting_for_intermediate_choice = true
		_emit_ui(_build_intermediate_choice_ui_payload())
		_autosave_run_checkpoint(RunSaveFlowStepContractScript.INTERMEDIATE_CHOICE, bet_id)
		return
	_finish_crowd_exchanges(bet_id)

func _crowd_exchanges_this_arena() -> int:
	# Read only from facts that hold still during the exchanges, so a resumed
	# arena counts the same.
	if _bando_open_now() and _run_state.arena_index == _run_state.bando_deadline:
		return CROWD_EXCHANGES_PER_ARENA
	if _run_state.special_arena_index > 0 and _run_state.arena_index == _run_state.special_arena_index:
		return CROWD_EXCHANGES_PER_ARENA
	return CROWD_EXCHANGES_ORDINARY

func _start_crowd_exchanges() -> void:
	_run_state.intermediate_double_disabled_once = false
	_run_state.intermediate_bonus_tier = 0
	_run_state.intermediate_choice_note = ""
	_run_state.intermediate_loss_penalty_pending = false
	_run_state.signature_echo_bonus_pending = 0
	_run_state.signature_echo_note = ""
	_run_state.provoke_armed = false
	_run_state.crowd_exchange_index = 0
	_run_state.crowd_intent = ""
	_run_state.crowd_arena_challenges = 0
	_pick_crowd_intent()

# The arena's gesture is the majority of its exchanges: it feeds the signature
# echo and the audience line exactly as the single gesture did.
func _finish_crowd_exchanges(bet_id: StringName) -> void:
	var dominant: String = "provoca" if _run_state.crowd_arena_challenges * 2 > _crowd_exchanges_this_arena() else "placa"
	_run_state.intermediate_choice_note = "Gesto: Provoca." if dominant == "provoca" else "Gesto: Umiliati."
	_update_signature_echo_from_choice(dominant, bet_id)
	_emit_audience_context_line(AUDIENCE_CONTEXT_GESTURE_CHOSEN)
	_run_state.crowd_intent = ""
	_run_state.crowd_exchange_index = 0
	_run_state.intermediate_pending_bet_id = &""
	_start_resolve_ritual(bet_id)
	_autosave_run_checkpoint(RunSaveFlowStepContractScript.PUSH_LUCK, bet_id)

func _take_payout() -> void:
	var audience_policy: Dictionary = _build_audience_reward_text()
	if not bool(audience_policy.get("cashout_enabled", true)):
		_refresh_push_luck_choice(StringName(_run_state.current_bet_id))
		return
	var lock_reason: String = _get_cashout_lock_reason()
	if lock_reason != "":
		_refresh_push_luck_choice(StringName(_run_state.current_bet_id))
		return
	var cashout_glory: int = _compute_cashout_glory()
	_consume_intermediate_choice_bonus()
	_consume_signature_echo_bonus()
	_apply_audience_pressure_delta(-2)
	_waiting_for_push_luck = false
	_run_state.last_action_was_rilancio = false
	_run_state.risky_choice_made_recently = false
	_update_arena_visual_only()
	GameEvents.push_luck_closed.emit()
	_emit_audience_context_line(AUDIENCE_CONTEXT_CASH_OUT)
	# The quietanza banks the posta; the crowd's mood and the pressure endured
	# shape the receipt (see _compute_cashout_glory).
	_run_state.glory = maxi(_run_state.glory + cashout_glory, 0)
	_run_state.stake_glory = 0
	_resolve_ritual_reward_applied = false
	_run_state.level3_cashouts += 1
	_run_state.cashouts += 1
	_register_run_end("CASH_OUT")
	if _run_state.refuse_cashout_count_this_run >= 1:
		_register_condanna(CONDANNA_HO_VISTO_ABBASTANZA)
	if _run_state.escalation_level >= 4:
		_register_condanna(CONDANNA_HO_VISTO_ABBASTANZA)
	if _run_state.escalation_level >= 7:
		_register_condanna(CONDANNA_MI_SONO_FERMATO)
	if _run_state.escalation_level >= 2:
		_run_state.level3_cashed_after_high_escalation = true
		_run_state.level3_reward_tier = 1
		_run_state.level3_next_loss_adverse_cost = 0
		_run_state.escalation_level = 0
		_emit_escalation_changed()
		_run_state.current_bet_id = ""
	end_run(&"")

func _handle_push_luck_condanna() -> void:
	if not _waiting_for_push_luck:
		return
	_consume_intermediate_choice_bonus()
	_consume_signature_echo_bonus()
	_apply_audience_pressure_delta(-1)
	# The marchio closes the percorso and the posta is lost with it.
	_run_state.stake_glory = 0
	_waiting_for_push_luck = false
	_run_state.last_action_was_rilancio = false
	_update_arena_visual_only()
	GameEvents.push_luck_closed.emit()
	_resolve_ritual_reward_applied = false
	_register_run_end("CONDANNA")
	if _run_state.escalation_level >= 2:
		_run_state.level3_cashed_after_high_escalation = true
		_run_state.level3_reward_tier = 1
		_run_state.level3_next_loss_adverse_cost = 0
		_run_state.escalation_level = 0
		_emit_escalation_changed()
		_run_state.current_bet_id = ""
	end_run(&"")

func _push_your_luck() -> void:
	var lock_reason: String = _get_double_lock_reason()
	if lock_reason != "":
		_refresh_push_luck_choice(StringName(_run_state.current_bet_id))
		return
	_run_state.refuse_cashout_count_this_run += 1
	_try_register_refused_closure_scar()
	if _run_state.escalation_level >= ESCALATION_HIGH_THRESHOLD or _run_state.refuse_cashout_count_this_run >= 3:
		_run_state.risky_choice_made_recently = true
	var critical_scars: bool = _run_state.scars_history.size() >= 3
	if critical_scars:
		_register_condanna(CONDANNA_SO_COME_FINISCE)
	if _run_state.refuse_cashout_count_this_run == 1:
		_register_condanna(CONDANNA_NON_MI_FERMERO)
	elif _run_state.refuse_cashout_count_this_run == 2:
		_register_condanna(CONDANNA_ANCORA)
	if _run_state.escalation_level >= ESCALATION_HIGH_THRESHOLD:
		_register_condanna(CONDANNA_FINCHE_REGGE)
	_run_state.last_action_was_rilancio = true
	var echo_bonus: int = _consume_signature_echo_bonus()
	_waiting_for_push_luck = false
	_reset_intermediate_choice_modifiers()
	_run_state.special_arena_cashout_lock_reason = ""
	_update_arena_visual_only()
	GameEvents.push_luck_closed.emit()
	_emit_audience_context_line(AUDIENCE_CONTEXT_CONTINUE)
	_resolve_ritual_reward_applied = false
	var previous_level: int = _run_state.escalation_level
	_run_state.escalation_level = maxi(_run_state.escalation_level + 1 + echo_bonus, 1)
	_apply_audience_pressure_delta(1 + echo_bonus)
	_apply_escalation_threshold_events(previous_level, _run_state.escalation_level)
	_try_register_risk_threshold_scar()
	_run_state.level3_reward_tier = maxi(_run_state.level3_reward_tier + 1, 1)
	var next_doubles_count: int = _run_state.level3_doubles + 1
	_try_apply_double_scar_pool(next_doubles_count)
	_run_state.level3_doubles = next_doubles_count
	_run_state.doubles += 1
	_run_state.level3_max_escalation = maxi(_run_state.level3_max_escalation, _run_state.escalation_level)
	_run_state.max_escalation = maxi(_run_state.max_escalation, _run_state.escalation_level)
	_emit_escalation_changed()
	if _run_state.cashout_lock_remaining > 0:
		_run_state.cashout_lock_remaining = maxi(_run_state.cashout_lock_remaining - 1, 0)
	_run_state.level3_next_loss_adverse_cost = 30
	start_arena()
	_autosave_run_checkpoint(RunSaveFlowStepContractScript.BET_OFFER, &"")

func _on_modal_opened(_kind: String) -> void:
	_modal_lock_count += 1
	_apply_modal_lock()

func _on_modal_closed(_kind: String) -> void:
	_modal_lock_count = maxi(_modal_lock_count - 1, 0)
	_apply_modal_lock()

func _apply_modal_lock() -> void:
	_set_arena_suspended(_modal_lock_count > 0)

func _set_arena_suspended(suspended: bool) -> void:
	if _arena == null or not is_instance_valid(_arena):
		_arena = get_node_or_null(arena_path)
	if _arena == null:
		return
	if suspended == _arena_suspended:
		return
	_arena_suspended = suspended
	if _arena.has_method("set_visual_only"):
		_arena.call("set_visual_only", suspended)
	_arena.process_mode = Node.PROCESS_MODE_INHERIT

func _on_bet_placed(_bet_id: String, _stake: int, _odds: float) -> void:
	return

func _on_betting_opened() -> void:
	pass

func _on_request_fail_run(reason: String = "") -> void:
	_touch_request_activity("request_fail_run(reason=%s)" % reason)
	if not _guard_request_phase("request_fail_run", [RunPhase.RUN_INIT, RunPhase.BET_PRESENT, RunPhase.BET_COMMITTED, RunPhase.INTERMEDIATE_CHOICE, RunPhase.PUSH_YOUR_LUCK, RunPhase.NEXT_BET]):
		return
	if _is_game_over or _run_failed_emitted:
		return
	GameEvents.set_gameplay_enabled(false)
	var resolved_reason: String = reason.strip_edges()
	if resolved_reason == "":
		resolved_reason = "RUN_FAILED"
	_enter_end_run(resolved_reason)

func _get_bet_chain_reward_scale(chain_level: int) -> int:
	return _bet_system.get_reward_scale(chain_level)

func _reset_bet_chain() -> void:
	_run_state.bet_chain_level = 1
	_run_state.current_bet_id = ""
	_waiting_for_push_luck = false
	_reset_intermediate_choice_modifiers()
	_update_arena_visual_only()

func _reset_intermediate_choice_modifiers() -> void:
	_run_state.intermediate_double_disabled_once = false
	_run_state.intermediate_bonus_tier = 0
	_run_state.intermediate_choice_note = ""
	_run_state.signature_echo_bonus_pending = 0
	_run_state.signature_echo_note = ""

func _consume_intermediate_choice_bonus() -> int:
	var bonus: int = _run_state.intermediate_bonus_tier
	_reset_intermediate_choice_modifiers()
	return bonus

func _update_signature_echo_from_choice(choice_id: String, bet_id: StringName) -> void:
	_run_state.signature_echo_bonus_pending = 0
	_run_state.signature_echo_note = ""
	if choice_id != "provoca":
		return
	if bet_id == &"":
		return
	var behavior_id: StringName = _get_level3_bet_behavior(bet_id)
	if not _is_high_risk_behavior(behavior_id):
		return
	_run_state.signature_echo_bonus_pending = 1
	_run_state.signature_echo_note = "Eco firma: la folla pretende rilancio pieno."

func _consume_signature_echo_bonus() -> int:
	var bonus: int = maxi(_run_state.signature_echo_bonus_pending, 0)
	_run_state.signature_echo_bonus_pending = 0
	_run_state.signature_echo_note = ""
	return bonus

func _apply_audience_pressure_delta(delta: int) -> void:
	if delta == 0:
		return
	var next_pressure: int = clampi(_run_state.audience_pressure + delta, 0, AUDIENCE_PRESSURE_MAX)
	if next_pressure == _run_state.audience_pressure:
		return
	_run_state.audience_pressure = next_pressure
	if next_pressure > _run_state.audience_pressure_peak:
		_run_state.audience_pressure_peak = next_pressure

func _apply_escalation_threshold_events(previous_level: int, next_level: int) -> void:
	if next_level <= previous_level:
		return
	if next_level >= 3 and not _run_state.escalation_threshold_3_fired:
		_run_state.escalation_threshold_3_fired = true
	if next_level >= 5 and not _run_state.escalation_threshold_5_fired:
		_run_state.escalation_threshold_5_fired = true
	if next_level >= 7 and not _run_state.escalation_threshold_7_fired:
		_run_state.escalation_threshold_7_fired = true

func _apply_intermediate_loss_penalty_if_needed() -> void:
	if not _run_state.intermediate_loss_penalty_pending:
		return
	# The failed provocation is paid in Segni and Pressione where it happens;
	# no hidden Corruzione is added on top (October 2026 rebalance, A).
	_run_state.intermediate_loss_penalty_pending = false

# FLOW ANCHOR hookup: see POST-BET SEQUENCE section.
func _open_intermediate_choice(bet_id: StringName) -> void:
	if _run_state.campaign_gesture_echo_slot < 0 and _can_present_campaign_gesture_echo() and not _campaign_gesture_echo().is_empty():
		_run_state.campaign_gesture_echo_slot = _campaign_gesture_echo_slot()
	_run_state.intermediate_pending_bet_id = bet_id
	if _run_state.crowd_intent == "":
		_start_crowd_exchanges()
	_waiting_for_intermediate_choice = true
	_smoke_mark("INTERMEDIATE_CHOICE")
	_set_phase(RunPhase.INTERMEDIATE_CHOICE, "open_intermediate_choice")
	_autosave_run_checkpoint(RunSaveFlowStepContractScript.INTERMEDIATE_CHOICE, bet_id)

func _enter_mid_choice() -> void:
	_emit_ui(_build_intermediate_choice_ui_payload())

# FLOW ANCHOR hookup: see POST-BET SEQUENCE section.
func _open_push_luck_choice(_bet_id: StringName) -> void:
	_waiting_for_push_luck = true
	_smoke_mark("PUSH_YOUR_LUCK")
	_set_phase(RunPhase.PUSH_YOUR_LUCK, "open_push_luck_choice")

func _enter_push_your_luck() -> void:
	_close_audience_context_line()
	_emit_ui(_build_push_luck_ui_payload(StringName(_run_state.current_bet_id), {}))

func _refresh_push_luck_choice(bet_id: StringName) -> void:
	_emit_ui(_build_push_luck_ui_payload(bet_id, {}))

func _build_intermediate_choice_ui_payload() -> RunUiPayload:
	var payload: RunUiPayload = RunUiPayloadScript.new()
	payload.phase = int(RunPhase.INTERMEDIATE_CHOICE)
	var view: Dictionary = _phase_intermediate_choice_handler.build_view(_run_state)
	var title: String = str(view.get("title", ""))
	var pending_bet_id: StringName = _run_state.intermediate_pending_bet_id
	var behavior_id: StringName = _get_level3_bet_behavior(pending_bet_id)
	var risk_level: String = "mid"
	if _is_high_risk_behavior(behavior_id):
		risk_level = "high"
	elif behavior_id == BET_CROW_PLEASER or behavior_id == BET_CASH_OUT:
		risk_level = "safe"
	var audience_message: String = _pick_audience_message_for_risk(risk_level)
	if audience_message == "":
		audience_message = "La folla osserva la tua scelta."
	payload.title = "%s\n%s" % [audience_message, title]
	payload.meta = {
		"audience_message": audience_message,
		"exchange": get_crowd_exchange_view(),
	}
	var choices: Array = view.get("choices", []) as Array
	payload.choices = []
	for choice_value: Variant in choices:
		payload.choices.append(str(choice_value))
	payload.show_mid_choice = bool(view.get("show_mid_choice", false))
	return payload

func _build_push_luck_ui_payload(bet_id: StringName, view: Dictionary = {}) -> RunUiPayload:
	var payload: RunUiPayload = RunUiPayloadScript.new()
	payload.phase = int(RunPhase.PUSH_YOUR_LUCK)
	payload.meta = _build_push_luck_payload(bet_id)
	var local_view: Dictionary = view
	if local_view.is_empty():
		local_view = _phase_push_your_luck_handler.build_view(_run_state, {
			"bet_name": str(payload.meta.get("bet_name", "")),
		})
	payload.title = str(local_view.get("title", ""))
	payload.body = str(local_view.get("body", ""))
	var choices: Array = local_view.get("choices", []) as Array
	payload.choices = []
	for choice_value: Variant in choices:
		payload.choices.append(str(choice_value))
	payload.show_push_your_luck = bool(local_view.get("show_push_your_luck", false))
	return payload

func _emit_ui(payload: RunUiPayload) -> void:
	if payload == null:
		return
	var now_ms: int = Time.get_ticks_msec()
	_last_ui_render_ms = now_ms
	_last_activity_ms = now_ms
	_flow_logger.log_ui("emit_payload", "phase=%s" % RunPhaseContract.get_phase_name(int(payload.phase)))
	_refresh_sanity_ui_root()
	if _sanity_ui_root == null:
		return
	if _sanity_ui_root.has_method("apply_run_ui_payload"):
		_sanity_ui_root.call("apply_run_ui_payload", payload)

func _build_phase_ui_payload(target_phase: RunPhase, title: String = "", body: String = "") -> RunUiPayload:
	var payload: RunUiPayload = RunUiPayloadScript.new()
	payload.phase = int(target_phase)
	payload.title = title
	payload.body = body
	return payload

func _build_push_luck_payload(bet_id: StringName) -> Dictionary:
	var bet_data: Dictionary = _get_bet_data(String(bet_id))
	var pending_echo_bonus: int = maxi(_run_state.signature_echo_bonus_pending, 0)
	var next_level: int = clampi(_run_state.escalation_level + 1 + pending_echo_bonus, 1, ESCALATION_MAX)
	var next_reward_tier: int = maxi(_run_state.level3_reward_tier + 1, 1)
	var cashout_lock_reason: String = _get_cashout_lock_reason()
	var double_lock_reason: String = _get_double_lock_reason()
	var reward_text: Dictionary = _build_audience_reward_text()
	var cashout_modifier: float = float(reward_text.get("cashout_modifier", 1.0))
	var current_corruption: int = clampi(int(run.get("corruption", _run_state.corruption)), 0, CORRUPTION_MAX)
	var cashout_bonus: Dictionary = _compute_cashout_reward_bonus()
	var cashout_corruption_delta: int = int(cashout_bonus.get("corruption_relief", 0))
	var stake_glory: int = maxi(_run_state.stake_glory, 0)
	var double_next_stake_glory: int = stake_glory
	var double_pressure_delta: int = 1 + pending_echo_bonus
	var net_glory := _compute_cashout_glory()
	var preview := _receipt_preview(net_glory)
	preview["withheld"] = maxi(stake_glory + int(preview.bonus) - net_glory, 0)
	return _betting_payload_factory.build_pyl_offer_payload({
		"bet_id": String(bet_id),
		"bet_data": bet_data,
		"level3_enabled": true,
		"bet_chain_level": _run_state.bet_chain_level,
		"escalation_level": _run_state.escalation_level,
		"next_pact": _build_bet_pact_text(String(bet_id), next_reward_tier),
		"next_doom": _build_bet_doom_text(String(bet_id), next_level),
		"cashout_enabled": bool(reward_text.get("cashout_enabled", true)),
		"cashout_lock_reason": cashout_lock_reason,
		"audience_cashout_lock_reason": str(reward_text.get("cashout_lock_reason", "")),
		"double_lock_reason": double_lock_reason,
		"choice_note": _build_push_luck_choice_note(),
		"arena_index": _run_state.arena_index,
		"arena_target": _run_state.level3_target_arenas,
		"audience_label": str(reward_text.get("audience_label", "")),
		"audience_reason": str(reward_text.get("audience_reason", "")),
		"cashout_modifier": cashout_modifier,
		"cashout_modifier_text": _build_cashout_reward_text(str(reward_text.get("cashout_modifier_text", ""))),
		"state_line": _build_push_luck_state_line(),
		"current_glory": _run_state.glory,
		"current_corruption": current_corruption,
		"stake_glory": stake_glory,
		"cashout_glory_delta": net_glory,
		"receipt_preview": preview,
		"cashout_corruption_delta": cashout_corruption_delta,
		"double_next_stake_glory": double_next_stake_glory,
		"double_pressure_delta": double_pressure_delta,
	})

func _compute_cashout_glory() -> int:
	var modifier: float = float(_build_audience_reward_text().get("cashout_modifier", 1.0))
	var banked: int = maxi(_run_state.stake_glory, 0)
	if modifier < 1.0:
		banked = int(floor(float(banked) * modifier))
	var bonus: Dictionary = _compute_cashout_reward_bonus()
	return maxi(banked + int(bonus.get("glory_bonus", 0)), 0)

func _stake_gain_for(bet_id: StringName) -> int:
	# Deeper arenas are worth more: +1 Gloria for every arena already crossed.
	var profile: Dictionary = BetCatalogScript.get_pact_family_profile(bet_id)
	return int(profile.get("stake_gain", 1)) + maxi(_run_state.arena_index - 1, 0) * STAKE_DEPTH_BONUS

func _add_held_seal_to_stake(bet_id: StringName) -> void:
	var profile: Dictionary = BetCatalogScript.get_pact_family_profile(bet_id)
	# Vessa's insurance covers one arena: a held seal spends it unused.
	_run_state.banco_insured = false
	var gain: int = _held_seal_gain(bet_id, _seal_extra_strikes_held)
	_seal_extra_strikes_held = 0
	_run_state.seal_chain += 1
	_run_state.seal_chain_peak = maxi(_run_state.seal_chain_peak, _run_state.seal_chain)
	_run_state.stake_glory = maxi(_run_state.stake_glory + gain, 0)
	var relief: int = int(profile.get("pressure_relief", 0))
	if relief > 0 and _run_state.escalation_level > 0:
		_run_state.escalation_level = maxi(_run_state.escalation_level - relief, 0)
	# The rail reads the posta when the pressure state is refreshed.
	_emit_escalation_changed()
	_emit_bando("")

func _held_seal_gain(bet_id: StringName, extra_strikes: int) -> int:
	# What a held seal puts in posta; the strike preview prints the same number.
	var arena_gain: int = maxi(_stake_gain_for(bet_id) + _run_state.intermediate_bonus_tier, 1)
	var multiplier: float = get_seal_chain_multiplier()
	var first_strike: int = ceili(float(arena_gain) * multiplier)
	# Every further strike the seal held is worth another arena's gain, in the same
	# link; two while the bando is still open.
	var strike_gain: int = _stake_gain_for(bet_id) * (SEAL_BANDO_STRIKE_GAINS if _bando_open_now() else 1)
	var extra: int = ceili(float(arena_gain + extra_strikes * strike_gain) * multiplier) - first_strike
	if bet_id == BET_DOUBLE_OR_DIE_L3:
		# Raddoppia o muori: a held seal doubles what is already in posta;
		# the further strikes add on top of the doubling.
		first_strike = maxi(first_strike, _run_state.stake_glory)
	return first_strike + extra

func _bando_open_now() -> bool:
	return _run_state.bando_status == "open" and _run_state.arena_index <= _run_state.bando_deadline

func _apply_broken_seal_to_stake(bet_id: StringName) -> void:
	var profile: Dictionary = BetCatalogScript.get_pact_family_profile(bet_id)
	if _run_state.banco_insured:
		# Vessa's insurance pays once: the posta survives this broken seal.
		_run_state.banco_insured = false
		_emit_ledger("La polizza di Vessa salva la posta.", 0)
		_emit_escalation_changed()
		return
	if StringName(str(profile.get("stake_loss", ""))) == BetCatalogScript.STAKE_LOSS_ALL:
		_run_state.stake_glory = 0
	else:
		_run_state.stake_glory = floori(float(maxi(_run_state.stake_glory, 0)) / 2.0)
	_emit_escalation_changed()
	_emit_bando("")

func _record_pact_decision(bet_id: StringName) -> void:
	# The signature reads exposure against the page the player left unsigned.
	var chosen_rank: int = int(BetCatalogScript.get_pact_family_profile(bet_id).get("rank", 0))
	for offer_value: Dictionary in _run_state.level3_current_offer.slice(0, 2):
		var other_id: StringName = StringName(str(offer_value.get("id", "")))
		if other_id == &"" or other_id == bet_id:
			continue
		var other_rank: int = int(BetCatalogScript.get_pact_family_profile(other_id).get("rank", 0))
		if chosen_rank > other_rank:
			_run_state.risky_decisions += 1
		elif chosen_rank < other_rank:
			_run_state.safe_decisions += 1
		return

func _compute_cashout_reward_bonus() -> Dictionary:
	var glory_bonus: int = 0
	if _run_state.escalation_level >= 3:
		glory_bonus = 1
	if _run_state.escalation_level >= 6:
		glory_bonus = 2
	if _run_state.refuse_cashout_count_this_run >= 2:
		glory_bonus += 1
	glory_bonus = mini(glory_bonus, 3)
	# Segni do not heal at the quietanza, so there is no Corruzione relief any more.
	return {
		"corruption_relief": 0,
		"glory_bonus": glory_bonus,
	}

func _build_cashout_reward_text(base_text: String) -> String:
	var bonus: Dictionary = _compute_cashout_reward_bonus()
	var glory_bonus: int = int(bonus.get("glory_bonus", 0))
	# Corruption relief stays off screen; only the Gloria bonus is the player's business.
	if glory_bonus <= 0:
		return base_text
	var line: String = tr("Esito incasso: +%d Gloria") % glory_bonus
	if base_text.strip_edges() == "":
		return line
	return "%s\n%s" % [base_text, line]

func _build_push_luck_choice_note() -> String:
	var notes: Array[String] = []
	if _run_state.intermediate_choice_note != "":
		notes.append(_run_state.intermediate_choice_note)
	if _run_state.signature_echo_note != "":
		notes.append(_run_state.signature_echo_note)
	if notes.is_empty():
		return ""
	return " | ".join(notes)

func _build_push_luck_state_line() -> String:
	var pressure: int = clampi(_run_state.audience_pressure, 0, AUDIENCE_PRESSURE_MAX)
	var crowd_state: String = tr("La folla osserva.")
	if pressure >= AUDIENCE_PRESSURE_PENALTY_THRESHOLD:
		crowd_state = tr("La folla pretende un altro rilancio.")
	elif pressure > 0:
		crowd_state = tr("La folla resta in ascolto.")
	# Gloria sits in the posta until the quietanza: the receipt already shows it.
	return crowd_state

func _emit_sentence_banner_for_bet(bet_id: StringName) -> void:
	if not GameEvents.has_signal("sentence_banner_requested"):
		return
	var payload: Dictionary = _build_sentence_payload(bet_id)
	if payload.is_empty():
		return
	GameEvents.sentence_banner_requested.emit(payload)

func _build_sentence_payload(bet_id: StringName) -> Dictionary:
	var rule: String = _get_sentence_rule(bet_id)
	var doom: String = _get_sentence_doom(bet_id)
	if doom == "":
		doom = "SE FALLISCI: LA CICATRICE TI RESTA."
	elif not doom.begins_with("SE FALLISCI:"):
		doom = "SE FALLISCI: %s" % doom
	if _run_state.escalation_level >= 7 and doom.findn("PRESSIONE") < 0:
		doom = "%s\nPRESSIONE: NON HAI PIÙ MARGINE." % doom
	return _ui_payload_factory.build_sentence_payload("SENTENZA", rule, doom, bet_id)

func _get_sentence_rule(bet_id: StringName) -> String:
	var bet_data: Dictionary = _get_bet_data(String(bet_id))
	var condition: String = ""
	if not bet_data.is_empty():
		condition = str(bet_data.get("condition", ""))
	var condition_lower: String = condition.to_lower()
	if condition_lower.findn("senza subire condanne") >= 0:
		return "NESSUNA CONDANNA"
	return "VINCI"

func _get_sentence_doom(bet_id: StringName) -> String:
	var doom: String = ""
	if bet_id != &"":
		doom = _get_level3_doom_short(bet_id)
		if doom == "":
			var bet_data: Dictionary = _get_bet_data(String(bet_id))
			if not bet_data.is_empty():
				doom = str(bet_data.get("doom", ""))
				if doom != "":
					var lines: PackedStringArray = doom.split("\n")
					if not lines.is_empty():
						doom = lines[0].strip_edges()
	if doom == "":
		doom = "LA CICATRICE TI RESTA."
	return doom

func _get_cashout_lock_reason() -> String:
	if _run_state.arena_index >= _run_state.level3_target_arenas and _run_state.level3_target_arenas > 0:
		return ""
	if _run_state.special_arena_cashout_lock_reason != "":
		return tr(_run_state.special_arena_cashout_lock_reason)
	if _run_state.cashout_lock_remaining > 0:
		return tr("Decima di Sangue: quietanza bloccata ancora per %d arena.") % _run_state.cashout_lock_remaining
	return ""

func _get_double_lock_reason() -> String:
	if _run_state.intermediate_double_disabled_once:
		return tr("Hai placato la folla: rilancio bloccato.")
	if _run_state.arena_index >= _run_state.level3_target_arenas and _run_state.level3_target_arenas > 0:
		return tr("Ultima arena: prendi la quietanza.")
	return ""

func _update_audience_after_arena(result: ArenaResult) -> void:
	var delta: int = 0
	if result.won:
		if result.condemnation_flag:
			delta = 1
		else:
			delta = 2
	else:
		delta = -2
	if delta == 0:
		return
	if result.won:
		_apply_audience_pressure_delta(-1)
	else:
		_apply_audience_pressure_delta(1)
	# The seal moves the favour but never to the edges: the crowd carries you or
	# turns on you only through the exchanges.
	_run_state.audience_score = clampi(_run_state.audience_score + delta, AUDIENCE_SCORE_MIN + 1, AUDIENCE_SCORE_MAX - 1)
	_check_audience_condanne()
	if _run_state.audience_score <= AUDIENCE_CASHOUT_DISABLE_THRESHOLD:
		_run_state.forced_next_pact_archetype = ARCH_EGO
	_emit_crowd_favor("Il sigillo ha retto: la gradinata approva." if result.won else "Il sigillo ha ceduto: la gradinata si raffredda.", "")

func _check_audience_condanne() -> void:
	if _run_state.is_hunted_by_crowd or _run_state.audience_score >= AUDIENCE_ATTENTION_THRESHOLD:
		_register_condanna(CONDANNA_VISTO_DAL_PUBBLICO)
		if _run_state.seen_by_crowd_before_run:
			_register_condanna(CONDANNA_IL_TUO_NOME)

func _get_audience_context_mood(score: int) -> StringName:
	if score <= -1:
		return AUDIENCE_MOOD_FURY
	if score <= 2:
		return AUDIENCE_MOOD_COLD
	return AUDIENCE_MOOD_DELIRIUM

func _pick_audience_context_line(context: StringName) -> String:
	var context_bucket: Dictionary = AUDIENCE_CONTEXT_PHRASES.get(context, {}) as Dictionary
	if context_bucket.is_empty():
		return ""
	var mood: StringName = _get_audience_context_mood(_run_state.audience_score)
	var mood_bucket: Array = context_bucket.get(mood, []) as Array
	var combined_bucket: Array = mood_bucket
	if _is_unlocked(CONDANNA_NON_DOVEVO_PROVARCI):
		var harsh_bucket: Dictionary = AUDIENCE_CONTEXT_PHRASES_HARSH.get(context, {}) as Dictionary
		var harsh_lines: Array = harsh_bucket.get(mood, []) as Array
		if not harsh_lines.is_empty():
			combined_bucket = mood_bucket.duplicate()
			combined_bucket.append_array(harsh_lines)
	if combined_bucket.is_empty():
		return ""
	var context_seed: int = int(String(context).hash())
	_level3_rng.seed = _run_state.run_seed + _run_state.arena_index * 41 + _run_state.audience_score * 19 + context_seed
	var pick_idx: int = _level3_rng.randi_range(0, combined_bucket.size() - 1)
	return str(combined_bucket[pick_idx])

func _emit_audience_context_line(context: StringName) -> void:
	if not GameEvents.has_signal("audience_context_line_emitted"):
		return
	var line: String = _pick_audience_context_line(context)
	if line == "":
		return
	_run_state.last_audience_context_line = line
	GameEvents.audience_context_line_emitted.emit(line)

func _close_audience_context_line() -> void:
	if not GameEvents.has_signal("audience_context_line_emitted"):
		return
	GameEvents.audience_context_line_emitted.emit("")

func _get_audience_cashout_modifier() -> float:
	var reward_text: Dictionary = _build_audience_reward_text()
	return float(reward_text.get("cashout_modifier", 1.0))

func _build_audience_reward_text() -> Dictionary:
	var reward_text: Dictionary = _betting_policy.build_reward_text({
		"audience_score": _run_state.audience_score,
		"run_seed": _run_state.run_seed,
		"arena_index": _run_state.arena_index,
		"audience_phrases": AUDIENCE_PHRASES,
		"cashout_disable_threshold": AUDIENCE_CASHOUT_DISABLE_THRESHOLD,
		"cashout_penalty_threshold": AUDIENCE_CASHOUT_PENALTY_THRESHOLD,
		"cashout_penalty_multiplier": AUDIENCE_CASHOUT_PENALTY_MULTIPLIER,
		"registry_has_precedent": _registry_has_precedent,
		"registry_era": _registry_era,
	})
	var fragments: Dictionary = _betting_payload_factory.build_audience_payload_fragments(reward_text)
	var pressure: int = clampi(_run_state.audience_pressure, 0, AUDIENCE_PRESSURE_MAX)
	if pressure >= AUDIENCE_PRESSURE_PENALTY_THRESHOLD and bool(fragments.get("cashout_enabled", true)):
		var base_modifier: float = float(fragments.get("cashout_modifier", 1.0))
		var pressure_penalty: float = clampf(1.0 - float(pressure - AUDIENCE_PRESSURE_PENALTY_THRESHOLD + 1) * AUDIENCE_PRESSURE_PENALTY_STEP, 0.7, 1.0)
		var pressure_modifier: float = base_modifier * pressure_penalty
		fragments["cashout_modifier"] = pressure_modifier
		fragments["cashout_modifier_text"] = tr("Incasso sotto richiesta della folla: x%.2f") % pressure_modifier
	var pressure_line: String = tr("La folla osserva.")
	if pressure >= AUDIENCE_PRESSURE_PENALTY_THRESHOLD:
		pressure_line = tr("La folla pretende un altro rilancio.")
	elif pressure > 0:
		pressure_line = tr("La folla resta in ascolto.")
	var reason_text: String = str(fragments.get("audience_reason", ""))
	if reason_text == "":
		reason_text = pressure_line
	else:
		reason_text = "%s\n%s" % [reason_text, pressure_line]
	fragments["audience_reason"] = reason_text
	return fragments

func _apply_bet_reward_scaled(bet_id: String, chain_level: int) -> void:
	var reward_scale: int = _bet_system.get_reward_scale(chain_level)
	match bet_id:
		BET_COWARD:
			if bet_coward_glory_reward > 0:
				_run_state.glory = maxi(_run_state.glory + bet_coward_glory_reward * reward_scale, 0)
		BET_PURE_BLOOD:
			_apply_pure_bet_reward_scaled(reward_scale)
		BET_DOUBLE_OR_DIE:
			_apply_double_or_die_reward_scaled(reward_scale)
		_:
			pass

func _apply_pure_bet_reward_scaled(_scale: int) -> void:
	return

func _build_bet_pact_text(bet_id: String, chain_level: int) -> String:
	var tier: int = _bet_system.get_reward_scale(chain_level)
	var bet_data: Dictionary = _get_bet_data(bet_id)
	if not bet_data.is_empty():
		var pact_base: String = str(bet_data.get("pact", ""))
		if pact_base != "":
			return "%s x%d" % [pact_base, tier]
	return bet_id

func _build_bet_doom_text(bet_id: String, chain_level: int) -> String:
	return _bet_system.build_doom_text(
		true,
		bet_id,
		chain_level,
		_get_bet_data(bet_id),
		BET_COWARD,
		BET_PURE_BLOOD,
		BET_DOUBLE_OR_DIE
	)

func _get_bet_data(bet_id: String) -> Dictionary:
	for bet_value: Dictionary in LEVEL3_BETS:
		var bet: Dictionary = bet_value as Dictionary
		if str(bet.get("id", "")) == bet_id:
			return bet
	return {}

func _get_level3_bet_name(bet_id: StringName) -> String:
	for bet_value: Dictionary in LEVEL3_BETS:
		var bet: Dictionary = bet_value as Dictionary
		if StringName(str(bet.get("id", ""))) == bet_id:
			return str(bet.get("name", String(bet_id)))
	return String(bet_id)

func _get_level3_doom_short(bet_id: StringName) -> String:
	var bet_data: Dictionary = _get_bet_data(String(bet_id))
	if bet_data.is_empty():
		return ""
	var doom_text: String = str(bet_data.get("doom", ""))
	if doom_text == "":
		return ""
	var lines: PackedStringArray = doom_text.split("\n")
	for line: String in lines:
		var trimmed: String = line.strip_edges()
		if trimmed.begins_with("Effetto:"):
			return trimmed.replace("Effetto:", "").strip_edges()
	if not lines.is_empty():
		return lines[0].strip_edges()
	return doom_text

func _apply_double_or_die_reward_scaled(_scale: int) -> void:
	return

func retry_current_bet() -> void:
	if _is_game_over:
		return
	_waiting_for_bet = false
	_waiting_for_push_luck = false
	_reset_bet_chain()
	_set_runtime_gate_phase(RunPhase.PREP)
	GameEvents.set_gameplay_enabled(false)
	run["arena_index"] = maxi(int(run.get("arena_index", 0)) - 1, 0)
	if _arena and _arena.has_method("soft_reset"):
		_arena.call("soft_reset")
	_open_bet_ui(false)

func _enter_end_run(reason: String) -> void:
	if _is_game_over:
		return
	var trimmed_reason: String = reason.strip_edges()
	if trimmed_reason != "":
		_run_state.run_end_public_reason = trimmed_reason
	if trimmed_reason == "death":
		_register_run_end("RUN_TERMINATED")
	elif trimmed_reason != "":
		_register_run_end(trimmed_reason)
	_enter_game_over()

func _enter_game_over() -> void:
	if _is_game_over:
		return
	_refresh_sanity_ui_root()
	if _sanity_ui_root == null or _sanity_ui_root.get_node_or_null("UI_RunRoot/Phase_END_RUN") == null:
		push_error("SANITY FAIL FLOW: ending panel missing")
		get_tree().paused = true
		return
	_set_phase(RunPhase.GAME_OVER, "enter_game_over")
	var reason_label: String = "other"
	if _run_state.run_end_reason == "CASH_OUT":
		reason_label = "cashout"
	elif _run_state.run_end_reason != "":
		reason_label = "failed"
	_save_system.clear_run()
	_is_game_over = true
	_run_state.run_is_over = true
	_update_hidden_run_metrics()
	# Classify completed evidence once, before closure acknowledgments add
	# archival entries. Campaign convergence and the dossier use this identity.
	_closure_ending_id = _select_ending_identity()
	_update_registry_meta_from_run()
	if not _should_emit_registry_silence():
		var is_loss: bool = _run_state.run_end_reason != "CASH_OUT"
		_register_condanna(CONDANNA_RICORDATO)
		# Each loss condanna answers one way of closing, as its Archive line says.
		if is_loss:
			# The first fall, whenever it comes: it also opens the Blood arena and
			# "Non sarà l'ultima" on the next entrance.
			_register_condanna(CONDANNA_E_FINITA_COSI)
			if _run_state.run_end_reason == "CONDANNA":
				_register_condanna(CONDANNA_L_HO_ACCETTATO)
				if _run_state.cashout_lock_remaining > 0:
					_register_condanna(CONDANNA_ERA_IL_PREZZO)
				if _run_state.refuse_cashout_count_this_run == 0:
					_register_condanna(CONDANNA_NON_E_COLPA_LORO)
			elif _run_state.run_end_reason == "DOUBLE_OR_DIE" or _run_state.run_end_reason == "PROVOCA_FAIL":
				_register_condanna(CONDANNA_SAPEVO_COSA_STAVO_FACENDO)
			if _run_state.risky_choice_made_recently:
				_register_condanna(CONDANNA_TROPPO_TARDI)
			if _run_state.bando_status == "missed" and _run_state.bando_reachable_at_close:
				_register_condanna(CONDANNA_NON_ABBASTANZA)
		if _run_state.run_end_reason != "CASH_OUT" and _run_state.last_action_was_rilancio:
			_register_condanna(CONDANNA_NON_DOVEVO_PROVARCI)
	_waiting_for_bet = false
	_set_runtime_gate_phase(RunPhase.GAME_OVER)
	_update_arena_visual_only()
	_emit_run_finale()
	_emit_run_ended()
	_run_state.provoke_armed = false
	if _run_state.run_end_reason != "INFRA_FAILURE" and not _run_state.registry_silence_active:
		_emit_run_failed()

func _emit_run_failed() -> void:
	if _run_failed_emitted:
		return
	_run_failed_emitted = true
	_emit_audience_context_line(AUDIENCE_CONTEXT_RUN_LOSS)
	GameEvents.run_failed.emit()
	GameEvents.set_gameplay_enabled(false)

func _emit_run_ended() -> void:
	if _run_ended_emitted:
		return
	_run_ended_emitted = true
	if not GameEvents.has_signal("run_ended"):
		return
	var emit_reason: String = _run_state.run_end_public_reason
	if emit_reason == "":
		emit_reason = _run_state.run_end_reason
	if emit_reason == "":
		emit_reason = "unknown"
	if _should_emit_registry_silence():
		var terminal: bool = _registry_era >= 4
		GameEvents.run_ended.emit("REGISTRY_ABSENCE" if terminal else "REGISTRY_SILENCE", {"classified_terminal": false, "terminal": terminal, "registry_status": "" if terminal else _registry_silence_status_line()})
		GameEvents.set_gameplay_enabled(false)
		return
	var finale: Dictionary = _select_run_finale()
	var summary: Dictionary = _build_run_summary(finale)
	GameEvents.run_ended.emit(emit_reason, summary)
	_emit_register_annotation_from_run_end(emit_reason)

func _registry_silence_status_line() -> String:
	# The first imperfection cites the precedent (LORE_UNIFIED, Felix Gallicus);
	# later Silences compress. A status line, never a verdict or an Era name.
	match _registry_era:
		1:
			return "CASO ANALOGO RILEVATO.\nPRECEDENTE: FELIX GALLICUS."
		2:
			return "PRECEDENTE: FELIX GALLICUS.\nFASCICOLO ANCORA APERTO."
		_:
			return "NESSUNA ULTERIORE DECISIONE RILEVANTE."

func _register_run_end(reason: String) -> void:
	if reason == "":
		return
	if _run_state.run_end_reason == "":
		_run_state.run_end_reason = reason
		_settle_ledger_at_run_end(reason)

func _emit_run_finale() -> void:
	if _run_state.run_finale_emitted:
		return
	_run_state.run_finale_emitted = true
	_update_registry_meta_from_run()
	# The evolution may already have advanced the Era: a Silence closes the Era just played.
	_append_session_log(_registry_era - (1 if _should_emit_registry_silence() else 0))
	if _should_emit_registry_silence():
		return
	var finale: Dictionary = _select_run_finale()
	_smoke_mark("END_RUN")
	var finale_meta: Dictionary = finale.get("meta", {}) as Dictionary
	var register_final: bool = bool(finale_meta.get("register_final", false))
	var register_ending_key: String = str(finale_meta.get("register_ending_key", ""))
	if register_final and register_ending_key != "":
		_smoke_mark_kv("END_RUN_FINAL", "ending_key", register_ending_key)
	if register_final and register_ending_key != "" and not _end_run_meta_emitted:
		_end_run_meta_emitted = true
		if not _meta_unlock_emitted_this_run and GameEvents.has_signal("meta_progress_unlocked"):
			_meta_unlock_emitted_this_run = true
			GameEvents.meta_progress_unlocked.emit(register_ending_key)
		var achievement_condanna_id: StringName = ENDING_TO_ACHIEVEMENT_CONDANNA.get(register_ending_key, &"") as StringName
		if achievement_condanna_id != &"":
			_register_condanna(achievement_condanna_id)
		if GameEvents.has_signal("archive_entry_unlocked"):
			var archive_entry_id: String = str(ENDING_TO_ARCHIVE_ENTRY.get(register_ending_key, ""))
			if archive_entry_id != "":
				GameEvents.archive_entry_unlocked.emit(archive_entry_id)
	if bool(finale.get("classified_terminal", false)) and not _registry_has_precedent:
		SaveManager.set_unlocked(UNLOCK_REGISTRY_PRECEDENT)
		_registry_has_precedent = true
	if finale.has("ending_id"):
		print("Run ending chosen:", str(finale.get("ending_id", "")), " seed=", _run_state.run_seed)
	finale["gesta"] = _sing_gesta(register_final)
	GameEvents.run_finale_selected.emit(finale)
	_export_run_summary(finale)

func _sing_gesta(register_final: bool) -> Dictionary:
	# Lauro's strophe over the closed percorso, and his highest gesta so far.
	# Presentation built from facts already settled; nothing here changes the run.
	var end: String = "cede"
	if register_final:
		end = "fascicolo"
	elif _run_state.run_end_reason == "CASH_OUT":
		end = "quietanza"
	elif _run_state.run_end_reason == "CONDANNA":
		end = "marchio"
	var arenas: int = clampi(_run_state.arena_index, 1, PERCORSO_MAX_ARENAS)
	var glory: int = maxi(_run_state.glory, 0)
	var lines: Array[Dictionary] = CantastorieScript.compose({
		"seed": _run_state.run_seed,
		"arenas": arenas,
		"glory": glory,
		"bando_closed": _run_state.bando_status == "closed",
		"chain_peak": _run_state.seal_chain_peak,
		"triumphs": _run_state.crowd_triumphs,
		"riots": _run_state.crowd_riots,
		"scar_shown": _run_state.scar_shown_this_run,
		"end": end,
	})
	var best: Dictionary = SaveManager.get_gesta_best()
	var new_best: bool = glory > int(best.get("glory", 0)) and _run_state.run_end_reason != "INFRA_FAILURE"
	if new_best:
		SaveManager.set_gesta_best(glory, arenas)
		best = SaveManager.get_gesta_best()
	# The percorso of Orvo's last bando gives Lauro his last strophe, closed or not.
	var last: bool = str(SaveManager.get_final_era().bando) == "open"
	if last:
		SaveManager.set_final_bando("closed" if _run_state.bando_status == "closed" else "missed", lines)
	return {
		"singer": CantastorieScript.SINGER,
		"last": last,
		"lines": lines,
		"new_best": new_best,
		"best_glory": int(best.get("glory", 0)),
		"best_arenas": int(best.get("arenas", 0)),
	}

func _update_registry_meta_from_run() -> void:
	if _registry_meta_committed_this_run:
		return
	_registry_meta_committed_this_run = true
	if _run_state.run_end_reason == "INFRA_FAILURE" or not can_start_run():
		return
	if _run_state.arenas_cleared >= 1:
		SaveManager.mark_rite_learned()
	var pressure_delta: float = float(_run_state.glory) * REGISTRY_PRESSURE_GLORY_WEIGHT
	pressure_delta += float(_run_state.corruption) * REGISTRY_PRESSURE_CORRUPTION_WEIGHT
	_registry_pressure = maxf(_registry_pressure + pressure_delta, 0.0)
	var trace: Dictionary = _finale_builder.build_path_trace_from_bet_history(_run_state.bets_history)
	var choices: int = _run_state.bets_history.size()
	var paths: Array[String] = []
	for path: String in ["prudence", "hubris", "violence", "penitence"]:
		var count: int = int(trace.get("path_%s_count" % path, 0))
		if count > 0:
			paths.append(path)
	# The signature reads the decisions that were really open: which page was
	# signed against the other one and which gesture was made. A percorso closed
	# before two responses is not evidence, so quitting at once cannot advance
	# the campaign.
	var risky: int = _run_state.risky_decisions
	var safe: int = _run_state.safe_decisions
	var decisions: int = risky + safe
	var dominant: int = maxi(risky, safe)
	var risk: float = float(risky - safe) / float(maxi(decisions, 1))
	if _run_state.arenas_cleared < REGISTRY_EVIDENCE_MIN_ARENAS or decisions <= 0:
		choices = 0
	var sample: Dictionary = {
		"choices": choices, "paths": paths,
		"signature": {"risk_bias": risk, "repetition_bias": float(dominant) / float(maxi(decisions, 1)), "scar_tolerance": clampf(float(_run_state.scars_history.size()) / float(maxi(_run_state.arena_index, 1)), 0.0, 1.0), "volatility": 1.0 - float(dominant) / float(maxi(decisions, 1))},
		"observation": "%d:%d:%d:%d:%d:%d:%d" % [trace.path_prudence_count, trace.path_hubris_count, trace.path_violence_count, trace.path_penitence_count, _run_state.glory, _run_state.corruption, _run_state.push_luck_doubles],
		"classification": String(_select_ending_identity()),
	}
	var evolution: Dictionary = RegistryEvolutionScript.advance(SaveManager.get_registry_evolution(), _registry_era, sample)
	_registry_era = int(evolution.era)
	_run_state.registry_silence_evaluated = true
	_run_state.registry_silence_active = bool(evolution.silence)
	SaveManager.commit_registry_evolution(_registry_pressure, _registry_era, evolution.state)

func _should_emit_registry_silence() -> bool:
	return _run_state.registry_silence_evaluated and _run_state.registry_silence_active

func can_start_run() -> bool:
	return SaveManager.get_registry_era() < 4

func get_registry_presentation() -> Dictionary:
	var evolution: Dictionary = SaveManager.get_registry_evolution()
	return {"terminal": not can_start_run(), "material_fade": _registry_effect_progress() * 0.07, "definitive": bool(evolution.get("fixed", false))}

func get_character_dialogue(context: String) -> Array[String]:
	# Pure presentation query. Reopening the same checkpoint preserves the exchange.
	var catalog = preload("res://scripts/content/arena_characters.gd")
	var variants: int = catalog.variant_count(context)
	if variants == 0:
		return []
	var silent: bool = not can_start_run() or _run_state.registry_silence_active
	var copy_choice: String = SaveManager.get_seat_copy()
	if not silent and context == "gesture" and _run_state.arena_index == 1 and _run_state.seat_copy_echo and not SaveManager.has_seen_campaign_dialogue("departure") and catalog.SEAT_COPY_EXCHANGES.has(copy_choice):
		var remembered: Array[String] = []
		for line: String in catalog.SEAT_COPY_EXCHANGES[copy_choice]:
			remembered.append(line)
		return remembered
	if context == "gesture" and _can_present_campaign_gesture_echo():
		var echo := _campaign_gesture_echo()
		if not echo.is_empty():
			return echo
	return catalog.lines(context, posmod(_run_state.run_seed, variants) + _run_state.arena_index, _registry_effect_progress() >= 2.0, silent)

func _can_present_campaign_gesture_echo() -> bool:
	return can_start_run() and not _run_state.registry_silence_active and _run_state.arena_index == 1 \
		and _registry_era < 3 and SaveManager.get_seat_copy() == ""

func _campaign_gesture_echo_slot() -> int:
	var evidence := int(SaveManager.get_registry_evolution().era_runs)
	return _registry_era * 2 + (1 if evidence == 8 else 0) if evidence in [4, 8] else -1

# Remember the answered milestone in the profile; the active checkpoint
# carries its own slot so reopening that percorso still presents the same text.
func _campaign_gesture_echo() -> Array[String]:
	const Characters = preload("res://scripts/content/arena_characters.gd")
	var result: Array[String] = []
	var slot := _campaign_gesture_echo_slot()
	if slot < 0 or SaveManager.has_seen_campaign_dialogue("departure"):
		return result
	if _run_state.campaign_gesture_echo_slot != slot and SaveManager.has_answered_campaign_gesture_echo(slot):
		return result
	var evidence := 8 if slot % 2 == 1 else 4
	var choice := str(SaveManager.get_seat_case().choice)
	var source := Characters.EARLY_ECHOES
	var prerequisite := "first_strophe"
	if _registry_era == 0:
		choice = "strophe"
	elif _registry_era == 1:
		prerequisite = "seat_reserved_followup" if choice == "reserve" else "seat_witness_followup"
	else:
		source = Characters.INQUIRY_ECHOES
		prerequisite = "seat_receipt_after_inquiry" if choice == "reserve" else "seat_voice_after_inquiry"
	if source.has(choice) and SaveManager.has_seen_campaign_dialogue(prerequisite):
		result.assign(source[choice][evidence])
	return result

const SESSION_LOG_PATH: String = "user://session_log.jsonl"

func _counts_active_time() -> bool:
	# Time spent playing a percorso: not the menu, not the dossier, not an unfocused window.
	if _run_state == null or _run_state.run_finale_emitted or _phase in [RunPhase.NONE, RunPhase.MAIN_MENU, RunPhase.GAME_OVER]:
		return false
	return DisplayServer.get_name() == "headless" or DisplayServer.window_is_focused()

func _append_session_log(era: int) -> void:
	# Local playtest measure, one line per closed percorso; it never leaves the machine.
	var line: Dictionary = {
		"ended_unix": int(Time.get_unix_time_from_system()),
		"era": era,
		"silence": _run_state.registry_silence_active,
		"active_seconds": int(_run_state.active_msec / 1000),
		"active_msec": _run_state.active_msec,
		"cleared": _run_state.arenas_cleared,
		"bando_quota": _run_state.bando_quota,
		"glory": _run_state.glory,
		"ledger_closed": _final_ledger_closed(),
		"reason": _run_state.run_end_reason,
		"arenas": _run_state.arena_index,
		"scenes": _run_state.campaign_scenes_heard.duplicate(),
		"bando": _run_state.bando_status,
		"denari": _ledger_balance(),
		"earned": _run_state.ledger_earned,
		"lost": _run_state.ledger_lost,
	}
	var file: FileAccess = FileAccess.open(SESSION_LOG_PATH, FileAccess.READ_WRITE if FileAccess.file_exists(SESSION_LOG_PATH) else FileAccess.WRITE)
	if file == null:
		return
	file.seek_end()
	file.store_line(JSON.stringify(line))
	file.close()

func _prepare_seat_copy_echo() -> void:
	# The stands recall the annotation's destination once, in the first percorso
	# after the choice; the run checkpoint keeps it for a resume.
	_run_state.seat_copy_echo = SaveManager.get_seat_copy() != "" and not SaveManager.get_seat_copy_echoed() and not SaveManager.has_seen_campaign_dialogue("departure")
	if _run_state.seat_copy_echo:
		SaveManager.mark_seat_copy_echoed()

func get_campaign_dialogue() -> Dictionary:
	# Presentation at a persisted entry checkpoint; no new gameplay phase.
	if not can_start_run() or _run_state.registry_silence_active or _phase != RunPhase.BET_PRESENT or _run_state.arena_index != 1:
		return {}
	var catalog = preload("res://scripts/content/campaign_dialogues.gd")
	var seat_choice: String = str(SaveManager.get_seat_case().choice)
	var seat_followup: String = "seat_reserved_followup" if seat_choice == "reserve" else "seat_witness_followup" if seat_choice == "witness" else ""
	if seat_followup != "" and not SaveManager.has_seen_campaign_dialogue(seat_followup):
		var followup: Dictionary = catalog.SEQUENCES[seat_followup].duplicate(true)
		followup["id"] = seat_followup
		return followup
	var inquiry_followup: String = "seat_receipt_after_inquiry" if seat_choice == "reserve" else "seat_voice_after_inquiry" if seat_choice == "witness" else ""
	if bool(SaveManager.get_seat_inquiry().complete) and inquiry_followup != "" and not SaveManager.has_seen_campaign_dialogue(inquiry_followup):
		var response: Dictionary = catalog.SEQUENCES[inquiry_followup].duplicate(true)
		response["id"] = inquiry_followup
		return response
	var copy_choice: String = SaveManager.get_seat_copy()
	var copy_response: String = "seat_copy_for_nerio" if copy_choice == "copy" else "seat_copy_for_dima" if copy_choice == "keep" else ""
	if copy_response != "" and not SaveManager.has_seen_campaign_dialogue(copy_response):
		var copy_scene: Dictionary = catalog.SEQUENCES[copy_response].duplicate(true)
		copy_scene["id"] = copy_response
		return copy_scene
	var samples: int = int(SaveManager.get_registry_evolution().get("samples", 0))
	var bando_step: int = _bando_step()
	var id: String = ""
	if _registry_era >= FINAL_ERA:
		id = _final_scene_due()
	elif _registry_era >= 2:
		id = "middle"
	elif _registry_era == 0 and samples == 0:
		id = "entry"
	if id != "" and SaveManager.has_seen_campaign_dialogue(id):
		id = ""
	# Racconti are the prize of Orvo's ladder: one per percorso, never after the farewell.
	# Due empty-seat racconti and already-earned prizes both precede the farewell.
	var farewell_heard: bool = SaveManager.has_seen_campaign_dialogue("departure")
	if (id == "" and _registry_era < 3) or (id == "departure" and not farewell_heard):
		for tale: Dictionary in catalog.TALES:
			if SaveManager.has_seen_campaign_dialogue(str(tale.id)):
				continue
			var era_due: bool = tale.has("era") and _registry_era >= int(tale.era)
			if era_due or bando_step >= int(tale.step):
				id = str(tale.id)
				break
	if id == "":
		id = _seat_recall_due()
	if id == "":
		return {}
	var payload: Dictionary = catalog.SEQUENCES[id].duplicate(true)
	payload["id"] = id
	return payload

func _final_scene_due() -> String:
	# One piece of the apparatus per percorso, as the first scene of its entry.
	if not _run_state.campaign_scenes_heard.is_empty():
		return ""
	var era_runs: int = int(SaveManager.get_registry_evolution().get("era_runs", 0))
	for scene: Array in FINAL_ERA_SCENES:
		if SaveManager.has_seen_campaign_dialogue(str(scene[0])):
			continue
		return str(scene[0]) if era_runs >= int(scene[1]) else ""
	return ""

func _final_entry_open() -> bool:
	return can_start_run() and _registry_era >= FINAL_ERA and _phase == RunPhase.BET_PRESENT and _waiting_for_bet and _run_state.arena_index == 1

func _final_ledger_closed() -> bool:
	return str(SaveManager.get_final_era().ledger) != ""

func get_final_era_record() -> Dictionary:
	var record: Dictionary = SaveManager.get_final_era()
	record["gesta_best"] = SaveManager.get_gesta_best()
	return record

func get_final_ledger() -> Dictionary:
	if not _final_entry_open() or not SaveManager.has_seen_campaign_dialogue("final_ledger") or _final_ledger_closed():
		return {}
	var balance: int = _ledger_balance()
	return {"denari": balance, "in_debt": balance < 0}

func _on_request_final_ledger_choice(choice: String) -> void:
	var view := get_final_ledger()
	if view.is_empty() or not SaveManager.resolve_final_ledger(choice):
		return
	if choice in ["lauro", "crowd"]:
		_run_state.ledger_lost += int(view.denari)
	_emit_ledger("", _ledger_balance() - int(view.denari))
	_autosave_run_checkpoint(RunSaveFlowStepContractScript.BET_OFFER, &"")
	GameEvents.final_ledger_resolved.emit({"choice": choice, "amount": int(view.denari)})

func _final_copy_options() -> Array[String]:
	var options: Array[String] = []
	if str(SaveManager.get_seat_case().choice) != "":
		options.append("seat")
	options.append("gesta")
	# The body keeps no Segno between percorsi; the Registry's reading does.
	var signature: Dictionary = SaveManager.get_registry_evolution().get("signature", {}) as Dictionary
	if float(signature.get("scar_tolerance", 0.0)) > 0.0:
		options.append("scars")
	return options

func get_final_copy() -> Dictionary:
	if not _final_entry_open() or not SaveManager.has_seen_campaign_dialogue("final_copy") or str(SaveManager.get_final_era().copy) != "":
		return {}
	return {
		"options": _final_copy_options(),
		"best": SaveManager.get_gesta_best(),
		"seat_choice": str(SaveManager.get_seat_case().choice),
		"seat_copy": SaveManager.get_seat_copy(),
	}

func _on_request_final_copy_choice(choice: String) -> void:
	var view := get_final_copy()
	if view.is_empty() or choice not in (view.options as Array) or not SaveManager.resolve_final_copy(choice):
		return
	_autosave_run_checkpoint(RunSaveFlowStepContractScript.BET_OFFER, &"")
	GameEvents.final_copy_resolved.emit({"choice": choice})

func _seat_step_pending() -> String:
	var choice: String = str(SaveManager.get_seat_case().choice)
	if choice == "":
		return "case" if SaveManager.has_seen_campaign_dialogue("seat_kept") else ""
	if not bool(SaveManager.get_seat_inquiry().complete):
		return "inquiry" if SaveManager.has_seen_campaign_dialogue("seat_reserved_followup" if choice == "reserve" else "seat_witness_followup") else ""
	if SaveManager.get_seat_copy() == "":
		return "copy" if SaveManager.has_seen_campaign_dialogue("seat_receipt_after_inquiry" if choice == "reserve" else "seat_voice_after_inquiry") else ""
	return ""

func _seat_recall_due() -> String:
	# The recall is the first scene of its entry, never stacked after another one.
	var step: String = _seat_step_pending()
	if step == "" or _registry_era < int(SEAT_STEP_ERAS[step]) or not _run_state.campaign_scenes_heard.is_empty():
		return ""
	var recall: String = "seat_%s_recall" % step
	return "" if SaveManager.has_seen_campaign_dialogue(recall) else recall

func _seat_step_open(step: String) -> bool:
	if _registry_era < int(SEAT_STEP_ERAS[step]):
		return false
	# The case may follow its own racconto in the same entry instead of a recall.
	return SaveManager.has_seen_campaign_dialogue("seat_%s_recall" % step) or (step == "case" and _run_state.campaign_scenes_heard.has("seat_kept"))

func get_seat_case() -> Dictionary:
	if not can_start_run() or _phase != RunPhase.BET_PRESENT or not _waiting_for_bet or _run_state.arena_index != 1:
		return {}
	if _run_state.seat_case_deferred or not SaveManager.has_seen_campaign_dialogue("seat_kept") or str(SaveManager.get_seat_case().choice) != "" or not _seat_step_open("case"):
		return {}
	return {"available": true, "denari": _ledger_balance(), "reserve_available": _ledger_balance() >= 6}

func get_seat_case_record() -> Dictionary:
	return SaveManager.get_seat_case()

func get_seat_inquiry() -> Dictionary:
	if not can_start_run() or _phase != RunPhase.BET_PRESENT or not _waiting_for_bet or _run_state.arena_index != 1 or _run_state.seat_inquiry_deferred:
		return {}
	var choice: String = str(SaveManager.get_seat_case().choice)
	var followup: String = "seat_reserved_followup" if choice == "reserve" else "seat_witness_followup" if choice == "witness" else ""
	var inquiry: Dictionary = SaveManager.get_seat_inquiry()
	if followup == "" or not SaveManager.has_seen_campaign_dialogue(followup) or bool(inquiry.complete) or not _seat_step_open("inquiry"):
		return {}
	return {"choice": choice, "seen": int(inquiry.seen)}

func get_seat_inquiry_record() -> Dictionary:
	return SaveManager.get_seat_inquiry()

func get_seat_copy() -> Dictionary:
	if not can_start_run() or _phase != RunPhase.BET_PRESENT or not _waiting_for_bet or _run_state.arena_index != 1 or _run_state.seat_copy_deferred:
		return {}
	var choice: String = str(SaveManager.get_seat_case().choice)
	var response: String = "seat_receipt_after_inquiry" if choice == "reserve" else "seat_voice_after_inquiry" if choice == "witness" else ""
	if response == "" or not bool(SaveManager.get_seat_inquiry().complete) or not SaveManager.has_seen_campaign_dialogue(response) or SaveManager.get_seat_copy() != "" or not _seat_step_open("copy"):
		return {}
	return {"denari": _ledger_balance(), "copy_available": _ledger_balance() >= 5 and not _final_ledger_closed()}

func get_seat_copy_record() -> String:
	return SaveManager.get_seat_copy()

func get_seat_copy_discount_active() -> bool:
	return _seat_copy_insurance_discount()

func _on_request_seat_copy_choice(choice: String) -> void:
	if get_seat_copy().is_empty() or choice not in ["copy", "keep", "defer"]:
		return
	if choice == "copy" and _final_ledger_closed():
		return
	if choice == "defer":
		_run_state.seat_copy_deferred = true
		_autosave_run_checkpoint(RunSaveFlowStepContractScript.BET_OFFER, &"")
		GameEvents.seat_copy_resolved.emit({"choice": choice})
		return
	if not SaveManager.resolve_seat_copy(choice):
		return
	if choice == "copy":
		_run_state.ledger_lost += 5
		_emit_ledger("", -5)
		_autosave_run_checkpoint(RunSaveFlowStepContractScript.BET_OFFER, &"")
	GameEvents.seat_copy_resolved.emit({"choice": choice})

func _on_request_seat_inquiry_action(action: String) -> void:
	var view := get_seat_inquiry()
	if view.is_empty():
		return
	if action == "defer":
		_run_state.seat_inquiry_deferred = true
		_autosave_run_checkpoint(RunSaveFlowStepContractScript.BET_OFFER, &"")
		GameEvents.seat_inquiry_changed.emit({"result": "deferred"})
		return
	if action == "inspect_copy" or action == "inspect_trace":
		if SaveManager.mark_seat_evidence(1 if action == "inspect_copy" else 2):
			var current := get_seat_inquiry()
			current["result"] = action
			GameEvents.seat_inquiry_changed.emit(current)
		return
	if int(view.seen) != 3:
		return
	if action == "infer_identity":
		view["result"] = "unsupported"
		GameEvents.seat_inquiry_changed.emit(view)
	elif action == "conclude_copy" and SaveManager.complete_seat_inquiry():
		GameEvents.seat_inquiry_changed.emit({"result": "complete"})

func _on_request_seat_case_choice(choice: String) -> void:
	var case_view := get_seat_case()
	if case_view.is_empty() or choice not in ["reserve", "witness", "defer"]:
		return
	if choice == "defer":
		_run_state.seat_case_deferred = true
		_autosave_run_checkpoint(RunSaveFlowStepContractScript.BET_OFFER, &"")
		GameEvents.seat_case_resolved.emit({"choice": choice})
		return
	var price := 6 if choice == "reserve" else 0
	if not SaveManager.resolve_seat_case(choice, _registry_era, price):
		return
	if price > 0:
		_run_state.ledger_lost += price
		_emit_ledger("", -price)
		_autosave_run_checkpoint(RunSaveFlowStepContractScript.BET_OFFER, &"")
	GameEvents.seat_case_resolved.emit({"choice": choice})

func _on_request_dismiss_campaign_dialogue(id: String) -> void:
	if str(get_campaign_dialogue().get("id", "")) == id and id != "":
		SaveManager.mark_campaign_dialogue_seen(id)
		if id == "final_bando":
			# Orvo's announcement makes this percorso's bando the last one.
			SaveManager.set_final_bando("open")
			_ease_last_bando()
		if not _run_state.campaign_scenes_heard.has(id):
			_run_state.campaign_scenes_heard.append(id)
			_autosave_run_checkpoint(RunSaveFlowStepContractScript.BET_OFFER, &"")

func _registry_effect_progress() -> float:
	if _registry_era <= 0:
		return 0.0
	var ramp: float = minf(float(int(SaveManager.get_registry_evolution().get("ramp_runs", 3)) + 1) / 3.0, 1.0)
	return minf(float(_registry_era - 1) + ramp, 3.0)

func _export_run_summary(finale: Dictionary) -> void:
	var summary: Dictionary = _build_run_summary(finale)
	var json_text: String = JSON.stringify(summary, "\t")
	var file_path: String = "user://run_summary_%d.json" % _run_state.run_seed
	var file: FileAccess = FileAccess.open(file_path, FileAccess.WRITE)
	if file == null:
		DisplayServer.clipboard_set(json_text)
		return
	file.store_string(json_text)
	file.close()

func _build_run_summary(finale: Dictionary) -> Dictionary:
	return _run_end_payload_builder.build_run_summary(_run_state, finale, Time.get_ticks_msec())

func _build_game_over_stats_payload(bet_names: Array[String]) -> Dictionary:
	return {
		"cashouts": _run_state.level3_cashouts,
		"doubles": _run_state.level3_doubles,
		"bets": bet_names,
		"max_escalation": _run_state.level3_max_escalation,
		"arena_target": _run_state.level3_target_arenas,
		"arena_count": _run_state.arena_index,
	}

func _build_game_over_anomaly_flow_tag() -> String:
	match _register_state.flow_phase:
		RegisterState.FLOW_PHASE_ATTRITO:
			return "ATTRITO"
		RegisterState.FLOW_PHASE_DERIVA:
			return "DERIVA"
		RegisterState.FLOW_PHASE_MEMORIA:
			return "MEMORIA"
		RegisterState.FLOW_PHASE_SOSPENSIONE:
			return "SOSPENSIONE"
		_:
			return ""

func _build_game_over_finale_inputs(
	ending_id: StringName,
	run_completed: bool,
	scars_copy: Array,
	stats_payload: Dictionary,
	pacts_signed: Array[StringName],
	anomaly_flow_tag: String
) -> Dictionary:
	return {
		"ending_id": String(ending_id),
		"is_anomalous": _register_state.flow_phase != RegisterState.FLOW_PHASE_STABLE,
		"register_flow_phase": String(_register_state.flow_phase),
		"anomaly_flow_tag": anomaly_flow_tag,
		"run_completed": run_completed,
		"scars": scars_copy,
		"stats": stats_payload,
		"pacts_signed": pacts_signed,
	}

func _build_game_over_copy_inputs(finale: Dictionary) -> Dictionary:
	return {
		"title": str(finale.get("title", "")),
		"body": str(finale.get("text", "")),
	}

func _get_completed_bets_count() -> int:
	return _run_state.bets_history.size()

func _is_register_final() -> bool:
	return _get_register_final_ending_key() != ""

func _get_register_final_ending_key() -> String:
	if _get_completed_bets_count() < MIN_BETS_FOR_SENTENCE:
		return ""
	var segni: int = _run_state.scars_payload.size()
	if segni >= SEGNI_COMPROMISE_THRESHOLD or SaveManager.get_ledger_denari() < 0:
		return REGISTER_ENDING_CORRUPTION
	if _run_state.glory >= GLORY_FINAL_THRESHOLD:
		return REGISTER_ENDING_GLORY
	if segni >= SCARS_FINAL_THRESHOLD:
		return REGISTER_ENDING_SCARS
	return REGISTER_ENDING_PATTERN

func _pick_from_pool(pool: Array[String]) -> String:
	if pool.is_empty():
		return ""
	return pool[randi() % pool.size()]

func _pick_register_message(ending_key: String) -> String:
	if ending_key == "":
		return _pick_from_pool(REGISTER_POOL_PROVISIONAL)
	match ending_key:
		REGISTER_ENDING_CORRUPTION:
			return _pick_from_pool(REGISTER_POOL_FINAL_CORRUPTION)
		REGISTER_ENDING_GLORY:
			return _pick_from_pool(REGISTER_POOL_FINAL_GLORY)
		REGISTER_ENDING_SCARS:
			return _pick_from_pool(REGISTER_POOL_FINAL_SCARS)
		REGISTER_ENDING_PATTERN:
			return _pick_from_pool(REGISTER_POOL_FINAL_PATTERN)
		_:
			return _pick_from_pool(REGISTER_POOL_FINAL_PATTERN)

func _select_ending_identity() -> StringName:
	if _closure_ending_id != &"":
		return _closure_ending_id
	var scar_count: int = _run_state.scars_history.size()
	var ending_id: StringName = _run_state.forced_ending_id
	var run_completed: bool = _run_state.level3_target_arenas > 0 and _run_state.arena_index >= _run_state.level3_target_arenas
	if _registry_has_precedent and ending_id == &"THE_LIBERTY":
		ending_id = &""
	if ending_id == &"":
		var ending_trace: Dictionary = _build_level3_ending_trace()
		var rule_match: Dictionary = _finale_builder.select_level3_ending_key(_run_state, ending_trace)
		var matched_rule_id: String = str(rule_match.get("id", ""))
		if matched_rule_id != "":
			_flow_log("ending_rule_matched", matched_rule_id)
		var matched_ending: StringName = StringName(str(rule_match.get("ending_key", "")))
		if matched_ending != &"":
			ending_id = matched_ending
	if ending_id == &"":
		if _run_state.run_end_reason == "DOUBLE_OR_DIE":
			ending_id = &"THE_FOOL"
		else:
			var physical_scars: int = _count_scars_with_tag(&"physical")
			var many_cashouts: bool = _run_state.level3_cashouts >= 3 and _run_state.level3_doubles <= 0
			var high_escalation: bool = _run_state.level3_max_escalation >= 3
			var debt_marked: bool = _has_scar(SCAR_DEBT_BRAND)
			if run_completed and physical_scars >= 2:
				ending_id = &"THE_MARTYR"
			elif debt_marked or high_escalation:
				ending_id = &"THE_DEBTOR"
			elif many_cashouts:
				ending_id = &"THE_CROWD_PET"
			elif scar_count <= 0:
				ending_id = &"THE_SURVIVOR"
			elif scar_count == 1:
				ending_id = &"THE_MARKED"
			else:
				ending_id = &"THE_BROKEN"
	return ending_id

func _select_run_finale() -> Dictionary:
	_update_hidden_run_metrics()
	var ending_id: StringName = _select_ending_identity()
	var scars_copy: Array = _run_state.scars_payload.duplicate(true)
	var run_completed: bool = _run_state.level3_target_arenas > 0 and _run_state.arena_index >= _run_state.level3_target_arenas
	var bet_names: Array[String] = []
	for bet_id: StringName in _run_state.level3_bets_used:
		bet_names.append(_get_bet_display_name(String(bet_id)))
	var pacts_signed: Array[StringName] = _run_state.bets_history.duplicate()
	var stats_payload: Dictionary = _build_game_over_stats_payload(bet_names)
	var anomaly_flow_tag: String = _build_game_over_anomaly_flow_tag()
	var finale_inputs: Dictionary = _build_game_over_finale_inputs(
		ending_id,
		run_completed,
		scars_copy,
		stats_payload,
		pacts_signed,
		anomaly_flow_tag
	)
	var finale_payload: Dictionary = _phase_game_over_handler.build_ui_payload(_run_state, finale_inputs)
	var finale: Dictionary = _finale_builder.build_finale_payload(finale_payload)
	var pacts_text: String = str(finale.get("pacts_text", ""))
	var condanne_text: String = str(finale.get("condanne_text", ""))
	var crowd_text: String = str(finale.get("crowd_text", ""))
	var copy_inputs: Dictionary = _build_game_over_copy_inputs(finale)
	var copy: Dictionary = _phase_game_over_handler.build_view(_run_state, pacts_text, condanne_text, crowd_text, copy_inputs)
	finale["title"] = str(copy.get("title", ""))
	finale["subtitle"] = str(copy.get("subtitle", ""))
	finale["body"] = str(copy.get("body", ""))
	finale["hint"] = str(copy.get("hint", ""))
	finale["footer"] = str(copy.get("footer", ""))
	finale["pacts_text"] = str(copy.get("pacts_text", ""))
	finale["condanne_text"] = str(copy.get("condanne_text", ""))
	finale["crowd_text"] = str(copy.get("crowd_text", ""))
	var meta_payload: Dictionary = finale.get("meta", {}) as Dictionary
	var register_ending_key: String = _get_register_final_ending_key()
	meta_payload["register_message"] = _pick_register_message(register_ending_key)
	meta_payload["register_final"] = register_ending_key != ""
	meta_payload["register_ending_key"] = register_ending_key
	meta_payload["next_bet_enabled"] = register_ending_key == ""
	finale["meta"] = meta_payload
	return finale

func _build_level3_ending_trace() -> Dictionary:
	# Condanna source is intentionally unique for ending rules:
	# registry-issued condanne_this_run only (not inferred PYL actions).
	var condanna_registry_count: int = _run_state.condanne_this_run.size()
	var trace: Dictionary = _finale_builder.build_path_trace_from_bet_history(_run_state.bets_history)
	trace["cashout_count"] = _run_state.push_luck_cashouts
	trace["double_count"] = _run_state.push_luck_doubles
	trace["condanna_count"] = condanna_registry_count
	trace["condanna_registry_count"] = condanna_registry_count
	trace["provoke_armed"] = _run_state.provoke_armed
	return trace

func _update_hidden_run_metrics() -> void:
	_run_state.glory = maxi(_run_state.glory, 0)
	_sync_corruption_from_segni()

func _is_high_risk_behavior(behavior_id: StringName) -> bool:
	return behavior_id == BET_DOUBLE_OR_DIE_L3 or behavior_id == BET_DEBT_CHAIN or behavior_id == BET_BLOOD_TAX or behavior_id == BET_LAST_BREATH

func _pick_audience_message_for_risk(risk_level: String) -> String:
	var pool: Array[String]
	match risk_level:
		"safe":
			pool = AUDIENCE_POOL_SAFE
		"mid":
			pool = AUDIENCE_POOL_MID
		"high":
			pool = AUDIENCE_POOL_HIGH
		_:
			pool = AUDIENCE_POOL_MID
	if pool.is_empty():
		return ""
	return pool[randi() % pool.size()]

func _register_pact_corruption(bet_id: StringName) -> void:
	if bet_id == &"":
		return
	if _run_state.last_pact_corruption_arena_index == _run_state.arena_index and _run_state.last_pact_corruption_bet_id == bet_id:
		return
	var behavior_id: StringName = _get_level3_bet_behavior(bet_id)
	if not _is_high_risk_behavior(behavior_id):
		return
	_run_state.last_pact_corruption_arena_index = _run_state.arena_index
	_run_state.last_pact_corruption_bet_id = bet_id
	_try_apply_pact_scar_pool()

func _count_scars_with_tag(tag: StringName) -> int:
	var count: int = 0
	for scar_value: Dictionary in _run_state.scars_payload:
		var tags: Array = scar_value.get("tags", []) as Array
		for tag_value in tags:
			if StringName(tag_value) == tag:
				count += 1
				break
	return count

func get_available_level3_pacts() -> Array[StringName]:
	# The active offer builder uses this catalogue, not legacy unlock gates.
	return BetCatalogScript.level3_active_bet_ids()

# The Archive shows a sealed page with the ladder step that opens it (0 = open).
func get_level3_pact_open_step(pact_id: StringName) -> int:
	if _is_level3_bet_unlocked(pact_id):
		return 0
	var unlock_id: StringName = BetCatalogScript.get_level3_pact_unlock(pact_id)
	return int(BANDO_PACT_STEPS.get(unlock_id, 0))

func get_level3_pact_title(pact_id: StringName) -> String:
	if BetCatalogScript.level3_active_bet_ids().has(pact_id):
		return BetCatalogScript.get_level3_display_title(pact_id)
	for bet_value: Dictionary in LEVEL3_BETS:
		var bet: Dictionary = bet_value as Dictionary
		var bet_id: StringName = StringName(str(bet.get("id", "")))
		if bet_id == pact_id:
			return str(bet.get("name", ""))
	return str(pact_id)

func get_level3_pact_reveal_text(pact_id: StringName) -> String:
	return get_pact_reveal_line(pact_id)

func get_pact_reveal_line(pact_id: StringName) -> String:
	if LYING_PACT_REVEALS.has(pact_id):
		return str(LYING_PACT_REVEALS.get(pact_id, ""))
	return ""

func get_available_arena_themes() -> Array[StringName]:
	return _get_available_arena_theme_ids()

func is_harsh_crowd_unlocked() -> bool:
	return _is_unlocked(CONDANNA_VISTO_DAL_PUBBLICO)

func get_crowd_line_count_base() -> int:
	return _count_crowd_lines(AUDIENCE_CONTEXT_PHRASES)

func get_crowd_line_count_harsh() -> int:
	return _count_crowd_lines(AUDIENCE_CONTEXT_PHRASES_HARSH)

func _count_crowd_lines(source: Dictionary) -> int:
	var count: int = 0
	for context_value in source.values():
		var mood_bucket: Dictionary = context_value as Dictionary
		for lines_value in mood_bucket.values():
			var lines: Array = lines_value as Array
			count += lines.size()
	return count

func get_arena() -> Node:
	return _arena

func get_arena_index() -> int:
	return int(run.get("arena_index", 0))

func get_run_glory() -> int:
	# Read-only presentation query for the HUD rail.
	return maxi(_run_state.glory, 0) if _run_state != null else 0

func get_run_stake() -> int:
	return maxi(_run_state.stake_glory, 0) if _run_state != null else 0

func get_arena_limit() -> int:
	return maxi(_run_state.level3_target_arenas, 0) if _run_state != null else 0

func is_rite_learned() -> bool:
	# After the first percorso the tablet passes by itself and the seal takes one strike.
	return SaveManager.has_learned_rite()

func is_live() -> bool:
	return _gameplay_phase == RunPhase.LIVE

func is_level3_mode() -> bool:
	return true

func is_visual_only() -> bool:
	return true

func _set_phase(next: RunPhase, reason: String) -> void:
	if _phase == next:
		return
	if not _has_enter_phase_handler(next):
		push_error(_flow_diagnostics.format_missing_enter_phase_error(_phase_to_name(next), _flow_logger.dump_last(30)))
		return
	var previous_phase: RunPhase = _phase
	_flow_logger.log_phase(_phase_to_name(next), "from=%s reason=%s" % [_phase_to_name(previous_phase), reason])
	var now_ms: int = Time.get_ticks_msec()
	_last_phase_change_ms = now_ms
	_last_activity_ms = now_ms
	_phase = next
	if not _run_enter_phase(next):
		push_error(_flow_diagnostics.format_missing_enter_phase_error(_phase_to_name(next), _flow_logger.dump_last(30)))
		return
	if _is_smoke_mode():
		print("SMOKE:PHASE=%s" % _phase_to_name(next))

func _touch_request_activity(request_name: String) -> void:
	_last_request = request_name
	_last_activity_ms = Time.get_ticks_msec()

func _watchdog_stall_hint(now_ms: int) -> String:
	return _flow_watchdog.watchdog_stall_hint(
		now_ms,
		_last_phase_change_ms,
		_last_ui_render_ms,
		_last_activity_ms,
		_last_request,
		WATCHDOG_STALL_MS
	)

func _watchdog_tick() -> void:
	if not _watchdog_enabled:
		return
	if _phase == RunPhase.NONE or _phase == RunPhase.MAIN_MENU or _phase == RunPhase.GAME_OVER:
		return
	if _phase == RunPhase.BET_PRESENT and _waiting_for_bet:
		return
	if _phase == RunPhase.INTERMEDIATE_CHOICE and _waiting_for_intermediate_choice:
		return
	if _phase == RunPhase.INTERMEDIATE_CHOICE and _resolving_ritual:
		return
	if _phase == RunPhase.PUSH_YOUR_LUCK and _waiting_for_push_luck:
		return
	var now_ms: int = Time.get_ticks_msec()
	if not _flow_watchdog.should_report_stall(now_ms, _last_activity_ms, WATCHDOG_STALL_MS):
		return
	var stall_ms: int = now_ms - _last_activity_ms
	var hint: String = _watchdog_stall_hint(now_ms)
	push_error(_flow_diagnostics.format_watchdog_stall_error(stall_ms, hint, _flow_snapshot("stall")))
	_watchdog_enabled = false

func _has_enter_phase_handler(next: RunPhase) -> bool:
	match next:
		RunPhase.MAIN_MENU, RunPhase.RUN_INIT, RunPhase.BET_PRESENT, RunPhase.BET_COMMITTED, RunPhase.INTERMEDIATE_CHOICE, RunPhase.PUSH_YOUR_LUCK, RunPhase.NEXT_BET, RunPhase.GAME_OVER:
			return true
		_:
			return false

func _run_enter_phase(next: RunPhase) -> bool:
	match next:
		RunPhase.MAIN_MENU:
			_enter_main_menu()
			return true
		RunPhase.RUN_INIT:
			_enter_intro()
			return true
		RunPhase.BET_PRESENT:
			_enter_bet_present()
			return true
		RunPhase.BET_COMMITTED:
			_enter_bet_committed()
			return true
		RunPhase.INTERMEDIATE_CHOICE:
			_enter_mid_choice()
			return true
		RunPhase.PUSH_YOUR_LUCK:
			_enter_push_your_luck()
			return true
		RunPhase.NEXT_BET:
			_enter_next_bet()
			return true
		RunPhase.GAME_OVER:
			_enter_end_run_phase()
			return true
		_:
			return false

func _enter_main_menu() -> void:
	_emit_ui(_build_phase_ui_payload(RunPhase.MAIN_MENU, "MAIN MENU"))

func _enter_intro() -> void:
	var ui_payload: RunUiPayload = _build_phase_ui_payload(RunPhase.RUN_INIT, "INIZIO RUN")
	var payload: Dictionary = _phase_run_init_handler.build_ui_payload(_run_state, {})
	ui_payload.meta = payload
	_emit_ui(ui_payload)

func _enter_bet_present() -> void:
	# The opening operation publishes the prepared offer, including same-phase reopen.
	_smoke_mark("BET_PRESENT")

func _enter_bet_committed() -> void:
	_emit_ui(_build_phase_ui_payload(RunPhase.BET_COMMITTED, "PATTO SIGILLATO"))

func _enter_next_bet() -> void:
	_emit_ui(_build_phase_ui_payload(RunPhase.NEXT_BET, "PROSSIMO PATTO"))

func _enter_end_run_phase() -> void:
	_emit_ui(_build_phase_ui_payload(RunPhase.GAME_OVER, "FINE RUN"))

func set_phase(p: Variant) -> void:
	var legacy_intent: String = "phase=%s reason=legacy_set_phase" % [_phase_variant_to_name(p)]
	_flow_log("legacy_set_phase_rejected", legacy_intent)
	push_error("RunManager: legacy set_phase call rejected (%s)" % legacy_intent)
	if OS.is_debug_build():
		assert(false, "RunManager legacy set_phase backdoor invoked")

func _set_runtime_gate_phase(next: RunPhase) -> void:
	_gameplay_phase = next
	GameEvents.run_phase_changed.emit(int(_gameplay_phase))
	_apply_phase()

func _apply_phase() -> void:
	if GameEvents.has_method("set_gameplay_enabled"):
		var gameplay_enabled: bool = _gameplay_phase == RunPhase.LIVE and not is_visual_only()
		GameEvents.set_gameplay_enabled(gameplay_enabled)

func _update_arena_visual_only() -> void:
	var desired: bool = is_visual_only()
	if desired == _arena_visual_only:
		return
	_arena_visual_only = desired
	if _arena == null or not is_instance_valid(_arena):
		_arena = get_node_or_null(arena_path)
	if _arena != null and _arena.has_method("set_visual_only"):
		_arena.call("set_visual_only", _arena_visual_only)
	_apply_phase()

func _reset_upgrades() -> void:
	run["upgrades"] = {}

func _register_condanna(id: StringName) -> void:
	if id == &"":
		return
	if not _run_state.condanne_this_run.has(id):
		_run_state.condanne_this_run.append(id)
	if SaveManager.has_unlocked(id):
		return
	SaveManager.set_unlocked(id, true)
	if GameEvents.has_signal("condanna_registered"):
		GameEvents.condanna_registered.emit(id)

func _is_unlocked(id: StringName) -> bool:
	return SaveManager.has_unlocked(id)

func _reset_scars() -> void:
	_runstate_kernel.reset_scars(_run_state)
	_emit_scars_updated()

func _emit_scars_updated() -> void:
	_sync_corruption_from_segni()
	var scars_copy: Array = _run_state.scars_payload.duplicate(true)
	GameEvents.scars_updated.emit(scars_copy)

func _has_scar(scar_id: StringName) -> bool:
	for scar_name: StringName in _run_state.scars_history:
		if scar_name == scar_id:
			return true
	return false

func _add_scar(scar: Dictionary) -> void:
	var scar_id: StringName = StringName(str(scar.get("id", "")))
	if scar_id == &"":
		return
	var trigger: StringName = StringName(str(scar.get("trigger", SCAR_TRIGGER_IRREVERSIBLE_BET)))
	var run_scar: Scar = _build_run_scar(scar_id, String(str(scar.get("origin", ""))), trigger)
	var inserted: bool = _runstate_kernel.upsert_run_scar(_run_state, String(scar_id), _run_state.arena_index, {
		"scar_payload": scar,
		"run_scar": run_scar,
	})
	if not inserted:
		return
	_emit_register_annotation_from_scar(scar_id)
	_runstate_kernel.recompute_scar_modifiers(_run_state)
	var hunted_changed: bool = _runstate_kernel.recompute_scar_synergies(_run_state)
	if hunted_changed:
		_check_audience_condanne()
	_emit_scars_updated()
	if GameEvents.has_signal("scar_applied"):
		GameEvents.scar_applied.emit(scar)

func _emit_register_annotation_from_scar(scar_id: StringName) -> void:
	if not GameEvents.has_signal("register_annotation"):
		return
	var payload: Dictionary = _register_state.record_scar_annotation(scar_id, _run_state.arena_index, _build_register_metrics())
	if payload.is_empty():
		return
	if bool(SaveManager.get_registry_evolution().get("fixed", false)):
		payload["text"] = "Condizione registrata."
	GameEvents.register_annotation.emit(payload)

func _emit_register_annotation_from_run_end(reason: String) -> void:
	if not GameEvents.has_signal("register_annotation"):
		return
	var payload: Dictionary = _register_state.record_run_end_annotation(reason, _run_state.scars.size(), _build_register_metrics())
	if payload.is_empty():
		return
	if bool(SaveManager.get_registry_evolution().get("fixed", false)):
		payload["text"] = "Configurazione stabile."
	GameEvents.register_annotation.emit(payload)

func _build_register_metrics() -> Dictionary:
	var irreversible_scar_count: int = 0
	var risk_threshold_scar_count: int = 0
	for scar_entry: Scar in _run_state.scars:
		if scar_entry.trigger == SCAR_TRIGGER_IRREVERSIBLE_BET:
			irreversible_scar_count += 1
		elif scar_entry.trigger == SCAR_TRIGGER_RISK_THRESHOLD:
			risk_threshold_scar_count += 1
	return {
		"irreversible_scar_count": irreversible_scar_count,
		"risk_threshold_scar_count": risk_threshold_scar_count,
		"refused_closure_count": _run_state.refuse_cashout_count_this_run,
		"scar_count": _run_state.scars.size(),
		"max_escalation": _run_state.max_escalation,
	}

func _build_run_scar(scar_id: StringName, origin: String, trigger: StringName) -> Scar:
	var scar: Scar = Scar.new()
	scar.id = scar_id
	scar.origin = origin
	scar.trigger = trigger
	scar.arena_index = _run_state.arena_index
	scar.escalation_level = _run_state.escalation_level
	return scar

func _register_run_scar(scar_id: StringName, origin: String, trigger: StringName) -> void:
	if scar_id == &"":
		return
	for scar_entry: Scar in _run_state.scars:
		if scar_entry.id == scar_id:
			return
	var inserted: bool = _runstate_kernel.upsert_run_scar(_run_state, String(scar_id), _run_state.arena_index, {
		"run_scar": _build_run_scar(scar_id, origin, trigger),
		"append_history": false,
	})
	if not inserted:
		return
	_emit_register_annotation_from_scar(scar_id)

func _try_register_refused_closure_scar() -> void:
	var should_try: bool = _scar_policy.should_try_scar(String(SCAR_EVENT_REFUSED_CLOSURE), {
		"already_registered": _run_state.refused_closure_scar_registered,
		"refuse_cashout_count_this_run": _run_state.refuse_cashout_count_this_run,
		"refuse_cashout_threshold": SCAR_REFUSE_CASHOUT_THRESHOLD,
		"arena_index": _run_state.arena_index,
		"last_scar_arena_index": _run_state.last_scar_arena_index,
		"min_arena_interval": SCAR_MIN_ARENA_INTERVAL,
	})
	if not should_try:
		return
	_register_run_scar(SCAR_EVENT_REFUSED_CLOSURE, "Rifiuto chiusura ripetuto (%d)" % _run_state.refuse_cashout_count_this_run, SCAR_TRIGGER_REFUSED_CLOSURE)
	_run_state.refused_closure_scar_registered = true

func _try_register_risk_threshold_scar() -> void:
	var should_try: bool = _scar_policy.should_try_scar(String(SCAR_EVENT_RISK_THRESHOLD), {
		"already_registered": _run_state.risk_threshold_scar_registered,
		"escalation_level": _run_state.escalation_level,
		"risk_escalation_threshold": SCAR_RISK_ESCALATION_THRESHOLD,
		"arena_index": _run_state.arena_index,
		"last_scar_arena_index": _run_state.last_scar_arena_index,
		"min_arena_interval": SCAR_MIN_ARENA_INTERVAL,
	})
	if not should_try:
		return
	_register_run_scar(SCAR_EVENT_RISK_THRESHOLD, "Soglia rischio raggiunta (%d)" % _run_state.escalation_level, SCAR_TRIGGER_RISK_THRESHOLD)
	_run_state.risk_threshold_scar_registered = true

func _recompute_scar_modifiers() -> void:
	_runstate_kernel.recompute_scar_modifiers(_run_state)

func _recompute_scar_synergies() -> void:
	var hunted_changed: bool = _runstate_kernel.recompute_scar_synergies(_run_state)
	if hunted_changed:
		_check_audience_condanne()

func _get_bet_display_name(bet_id: String) -> String:
	var bet_data: Dictionary = _get_bet_data(bet_id)
	if bet_data.is_empty():
		return bet_id
	return str(bet_data.get("display_title", bet_data.get("name", bet_id)))

func _try_apply_open_wound_scar(chain_level: int) -> void:
	var should_try: bool = _scar_policy.should_try_scar(String(SCAR_OPEN_WOUND), {
		"existing_scar_ids": _serialize_stringname_array(_run_state.scars_history),
	})
	if not should_try:
		return
	var bet_name: String = _get_bet_display_name(BET_PURE_BLOOD)
	var origin_text: String = "Condanna: %s (catena %d)" % [bet_name, chain_level]
	var scar_def: Dictionary = _get_scar_def(SCAR_OPEN_WOUND)
	var scar: Dictionary = _scar_system.build_scar_payload(
		SCAR_OPEN_WOUND,
		origin_text,
		scar_def,
		"FERITA APERTA",
		"Il sangue non si e mai fermato.",
		"Tenuta rituale ridotta e recupero meno efficace."
	)
	_add_scar(scar)

func _try_apply_cracked_bones_scar(bet_id: String, chain_level: int) -> void:
	var should_try: bool = _scar_policy.should_try_scar(String(SCAR_CRACKED_BONES), {
		"chain_level": chain_level,
		"existing_scar_ids": _serialize_stringname_array(_run_state.scars_history),
	})
	if not should_try:
		return
	var bet_name: String = _get_bet_display_name(bet_id)
	var origin_text: String = "Push Your Luck: %s (x%d)" % [bet_name, chain_level]
	var scar_def: Dictionary = _get_scar_def(SCAR_CRACKED_BONES)
	var scar: Dictionary = _scar_system.build_scar_payload(
		SCAR_CRACKED_BONES,
		origin_text,
		scar_def,
		"OSSA INCRINATE",
		"Ogni passo fa male.",
		"Movimento rallentato e blocco meno efficace."
	)
	_add_scar(scar)
