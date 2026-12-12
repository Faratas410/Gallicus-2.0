extends CanvasLayer

const ManifestoKit = preload("res://scripts/ui/manifesto_kit.gd")
const Palette = preload("res://scripts/ui/manifesto_palette.gd")
const RitualEnvironment = preload("res://scripts/ui/ritual_environment.gd")
const PixelScene = preload("res://scripts/ui/pixel_scene.gd")
const ArenaPresence = preload("res://scripts/ui/verdict_atmosphere.gd")
const StatusHeader = preload("res://scripts/ui/ritual_status_header.gd")
const PixelRitualStage = preload("res://scripts/ui/ritual_pixel_stage.gd")

# -----------------------------------------------------------------------------
# ROLE / OWNERSHIP
# - This script is responsible for: Rendering UI based on run/game state signals.
# - This script must NOT: decide gameplay outcomes or mutate run state directly.
#
# FLOW CONTRACT (high level)
# - Inputs (signals/events it listens to): GameEvents.run_started/run_failed/etc. (state updates)
# - Outputs (signals/events it emits): GameEvents.request_* intents, GameEvents.modal_opened/closed
# - Critical invariants: UI is reactive; RunManager and systems own state changes.
# -----------------------------------------------------------------------------


const FAST_SELECTION_SECONDS: int = 12
const MIN_MODAL_READ_TIME_SEC: float = 0.5
const SENTENCE_BANNER_SECONDS: float = 0.8
const REGISTER_ANNOTATION_FALLBACK_SECONDS: float = 1.2
const FADE_IN_SEC: float = 0.22
const FADE_OUT_SEC: float = 0.18
const ENDING_FADE_IN_SEC: float = 0.46
const ENDING_FADE_OUT_SEC: float = 0.34
const SIGN_LOCK_FEEDBACK_SECONDS: float = 0.18
const SIGN_LOCK_DARKEN_RGB: float = 0.76
const SIGN_PREVIEW_SCALE: float = 1.015
const MOTION_KIND_STANDARD: String = "standard"
const MOTION_KIND_RITUAL: String = "ritual"
const MOTION_KIND_ENDING: String = "ending"
const MOTION_BASE_OFFSETS_META: StringName = &"motion_base_offsets"
const BACKDROP_BASE_SCALE_META: StringName = &"backdrop_base_scale"
const BACKDROP_SHADE_ALPHA_META: StringName = &"backdrop_shade_alpha"
const PUSH_LUCK_DETAILS_MAX_LINES: int = 3
const PUSH_LUCK_DETAIL_MAX_CHARS: int = 72
const QUICK_CUT_MAX_SECONDS: float = 1.5
const VERDICT_REVEAL_STEP_SECONDS: float = 0.22
const VERDICT_REVEAL_HOLD_SECONDS: float = 0.12
const VERDICT_STAGE_SUBTITLE_DELAY_SECONDS: float = 0.24
const VERDICT_STAGE_BODY_DELAY_SECONDS: float = 0.26
const VERDICT_STAGE_DETAILS_DELAY_SECONDS: float = 0.22
const VERDICT_STAGE_BUTTONS_DELAY_SECONDS: float = 0.18
const RESOLUTION_RITUAL_STRIKES_REQUIRED: int = 3
const RESOLUTION_RITUAL_BEAT_SECONDS: float = 0.9
const RESOLUTION_RITUAL_HIT_WINDOW_SECONDS: float = 0.18
# Centres of the three bronze sockets under the wax, as fractions of the seal texture.
const JUDGMENT_SEAL_SOCKET_ANCHORS: Array[Vector2] = [Vector2(0.081, 0.73), Vector2(0.148, 0.73), Vector2(0.214, 0.73)]
const JUDGMENT_SEAL_PIP_RADIUS: float = 6.0
const JUDGMENT_SEAL_PIP_WAX: Color = Color(0.66, 0.17, 0.12, 1.0)
const JUDGMENT_SEAL_PIP_CRACKED: Color = Color(0.16, 0.13, 0.11, 1.0)
const JUDGMENT_SEAL_PIP_WAX_ON_BEAT: Color = Color(0.82, 0.24, 0.14, 1.0)
const BUTTON_STYLE_PRIMARY_NORMAL_PATH: String = "res://assets/ui/official/styleboxes/sb_button_primary_normal.tres"
const BUTTON_STYLE_PRIMARY_HOVER_PATH: String = "res://assets/ui/official/styleboxes/sb_button_primary_hover.tres"
const BUTTON_STYLE_PRIMARY_PRESSED_PATH: String = "res://assets/ui/official/styleboxes/sb_button_primary_pressed.tres"
const BUTTON_STYLE_PRIMARY_DISABLED_PATH: String = "res://assets/ui/official/styleboxes/sb_button_primary_disabled.tres"
const ImpactFeedbackScript = preload("res://scripts/ui/impact_feedback.gd")
const IMPACT_WAX: Color = Color(0.72, 0.16, 0.1, 1.0)
const IMPACT_ASH: Color = Color(0.2, 0.17, 0.15, 1.0)
const IMPACT_BONE: Color = Color(0.93, 0.87, 0.74, 1.0)
const IMPACT_SAND: Color = Color(0.82, 0.68, 0.45, 1.0)
const IMPACT_COIN: Color = Color(0.93, 0.74, 0.32, 1.0)
const RECEIPT_STYLE_PRESSED: StyleBox = preload("res://assets/ui/official/objects/receipt/sb_registry_receipt_pressed.tres")
const RECEIPT_STYLE_DISABLED: StyleBox = preload("res://assets/ui/official/objects/receipt/sb_registry_receipt_disabled.tres")
const RECEIPT_TAKEN_META: StringName = &"registry_receipt_taken"
const CONDEMNATION_MARK_STYLE_REGISTERED: StyleBox = preload("res://assets/ui/official/objects/condemnation_mark/sb_registry_condemnation_mark_registered.tres")
const CONDEMNATION_MARK_STYLE_DISABLED: StyleBox = preload("res://assets/ui/official/objects/condemnation_mark/sb_registry_condemnation_mark_disabled.tres")
const CONDEMNATION_MARK_REGISTERED_META: StringName = &"registry_condemnation_mark_registered"
const SECOND_INCISION_STYLE_SEALED: StyleBox = preload("res://assets/ui/official/objects/second_incision/sb_registry_second_incision_sealed.tres")
const SECOND_INCISION_STYLE_DISABLED: StyleBox = preload("res://assets/ui/official/objects/second_incision/sb_registry_second_incision_disabled.tres")
const SECOND_INCISION_SEALED_META: StringName = &"registry_second_incision_sealed"
const PACT_TABLET_VALIDATED_META: StringName = &"registry_pact_tablet_validated"
const PACT_TABLET_WATCHDOG_SECONDS: float = 1.25
const GESTURE_CHOICE_STATE_META: StringName = &"arena_gesture_choice_state"
const GESTURE_CHOICE_WATCHDOG_SECONDS: float = 1.25
const JUDGMENT_SEAL_STYLE_NORMAL: StyleBox = preload("res://assets/ui/official/objects/judgment_seal/sb_registry_judgment_seal_normal.tres")
const JUDGMENT_SEAL_STYLE_FOCUS: StyleBox = preload("res://assets/ui/official/objects/judgment_seal/sb_registry_judgment_seal_focus.tres")
const JUDGMENT_SEAL_STYLE_PRESSED: StyleBox = preload("res://assets/ui/official/objects/judgment_seal/sb_registry_judgment_seal_pressed.tres")
const JUDGMENT_SEAL_STYLE_STRIKE_1: StyleBox = preload("res://assets/ui/official/objects/judgment_seal/sb_registry_judgment_seal_strike_1.tres")
const JUDGMENT_SEAL_STYLE_STRIKE_2: StyleBox = preload("res://assets/ui/official/objects/judgment_seal/sb_registry_judgment_seal_strike_2.tres")
const JUDGMENT_SEAL_STYLE_RESOLVED: StyleBox = preload("res://assets/ui/official/objects/judgment_seal/sb_registry_judgment_seal_resolved.tres")
const JUDGMENT_SEAL_STYLE_DISABLED: StyleBox = preload("res://assets/ui/official/objects/judgment_seal/sb_registry_judgment_seal_disabled.tres")
const JUDGMENT_SEAL_STATE_META: StringName = &"registry_judgment_seal_state"
const JUDGMENT_SEAL_WATCHDOG_SECONDS: float = 1.25
const FINAL_DOSSIER_STYLE_OPEN: StyleBox = preload("res://assets/ui/official/objects/final_dossier/sb_registry_final_dossier_open.tres")
const FINAL_DOSSIER_STYLE_UPDATED: StyleBox = preload("res://assets/ui/official/objects/final_dossier/sb_registry_final_dossier_updated.tres")
const FINAL_DOSSIER_STYLE_CLOSED: StyleBox = preload("res://assets/ui/official/objects/final_dossier/sb_registry_final_dossier_closed.tres")
const FINAL_DOSSIER_TAB_STYLE_NORMAL: StyleBox = preload("res://assets/ui/official/objects/final_dossier/sb_registry_final_dossier_tab_normal.tres")
const FINAL_DOSSIER_TAB_STYLE_FOCUS: StyleBox = preload("res://assets/ui/official/objects/final_dossier/sb_registry_final_dossier_tab_focus.tres")
const FINAL_DOSSIER_TAB_STYLE_PRESSED: StyleBox = preload("res://assets/ui/official/objects/final_dossier/sb_registry_final_dossier_tab_pressed.tres")
const FINAL_DOSSIER_TAB_STYLE_SELECTED: StyleBox = preload("res://assets/ui/official/objects/final_dossier/sb_registry_final_dossier_tab_selected.tres")
const FINAL_DOSSIER_TAB_STYLE_DISABLED: StyleBox = preload("res://assets/ui/official/objects/final_dossier/sb_registry_final_dossier_tab_disabled.tres")
const FINAL_DOSSIER_ROUTE_SELECTED_META: StringName = &"registry_final_dossier_route_selected"
const FINAL_DOSSIER_STATE_OPEN: StringName = &"open"
const FINAL_DOSSIER_STATE_UPDATED: StringName = &"updated"
const FINAL_DOSSIER_STATE_CLOSED: StringName = &"closed"
const FINAL_DOSSIER_WATCHDOG_SECONDS: float = 1.5
const CondannaDataScript = preload("res://data/condanne.gd")
const VerdictLinesScript = preload("res://data/verdict_lines.gd")
const RunUiPayloadScript = preload("res://scripts/ui/run_ui_payload.gd")
const SCARS_PANEL_BASE_HEIGHT: float = 92.0
const SCARS_PANEL_ROW_HEIGHT: float = 24.0
const SCARS_PANEL_MIN_HEIGHT: float = 102.0
const SCARS_PANEL_MAX_HEIGHT: float = 168.0
const ENDING_ICON_FALLBACK_PATH: String = "res://assets/ui/generated/registry_emblem.png"
const _BOOT_FAIL_CONTRACT_PATHS: Array[Dictionary] = [
	{"label": "Modals/BetModal", "fallback": "UI_RunRoot/Phase_INTRO"},
	{"label": "Modals/PactSealedModal", "fallback": "UI_RunRoot/Phase_FIRST_REACTION"},
	{"label": "Modals/ResolveRitualModal", "fallback": "UI_RunRoot/Phase_RESOLUTION"},
	{"label": "Modals/GameOverModal", "fallback": "UI_RunRoot/Phase_END_RUN"},
]
const ENDING_UI_MAP: Dictionary = {
	"ending_corruption": {
		"title": "FASCICOLO CHIUSO - COMPROMISSIONE",
		"icon": "res://assets/ui/generated/registry_emblem.png",
	},
	"ending_glory": {
		"title": "FASCICOLO CHIUSO - ASCESA",
		"icon": "res://assets/ui/generated/registry_emblem.png",
	},
	"ending_scars": {
		"title": "FASCICOLO CHIUSO - CONSUMO",
		"icon": "res://assets/ui/generated/registry_emblem.png",
	},
	"ending_pattern": {
		"title": "FASCICOLO CHIUSO - PATTERN",
		"icon": "res://assets/ui/generated/registry_emblem.png",
	},
}
const _PHASE_CONTAINER_PATHS: Array[String] = [
	"UI_RunRoot/Phase_INTRO",
	"UI_RunRoot/Phase_FIRST_REACTION",
	"UI_RunRoot/Phase_MID_CHOICE",
	"UI_RunRoot/Phase_PUSH_YOUR_LUCK",
	"UI_RunRoot/Phase_RESOLUTION",
	"UI_RunRoot/Phase_END_RUN",
]
const _GAME_EVENT_WIRING_REQUIRED: Array[Dictionary] = [
	{"signal": &"bet_placed", "handler": &"_on_bet_placed"},
	{"signal": &"run_started", "handler": &"_on_run_started"},
	{"signal": &"run_failed", "handler": &"_on_run_failed"},
	{"signal": &"bet_failed", "handler": &"_on_bet_failed"},
	{"signal": &"bet_ui_opened", "handler": &"_on_bet_ui_opened"},
	{"signal": &"bet_ui_closed", "handler": &"_on_bet_ui_closed"},
	{"signal": &"arena_started", "handler": &"_on_arena_started"},
	{"signal": &"countdown_requested", "handler": &"_on_countdown_requested"},
]
const _GAME_EVENT_WIRING_GUARDED: Array[Dictionary] = [
	{"signal": &"run_ended", "handler": &"_on_run_ended"},
	{"signal": &"run_finale_selected", "handler": &"_on_run_finale_selected"},
	{"signal": &"sentence_banner_requested", "handler": &"_on_sentence_banner_requested"},
	{"signal": &"audience_context_line_emitted", "handler": &"_on_audience_context_line_emitted"},
	{"signal": &"register_annotation", "handler": &"_on_register_annotation"},
	{"signal": &"micro_interpretive_quick_cut_requested", "handler": &"_on_micro_interpretive_quick_cut_requested"},
	{"signal": &"escalation_changed", "handler": &"_on_escalation_changed"},
	{"signal": &"special_arena_started", "handler": &"_on_special_arena_started"},
	{"signal": &"arena_theme_changed", "handler": &"_on_arena_theme_changed"},
	{"signal": &"bet_selected", "handler": &"_on_bet_selected"},
	{"signal": &"pact_sealed_opened", "handler": &"_on_pact_sealed_opened"},
	{"signal": &"pact_sealed_closed", "handler": &"_on_pact_sealed_closed"},
	{"signal": &"resolve_ritual_opened", "handler": &"_on_resolve_ritual_opened"},
	{"signal": &"resolve_ritual_closed", "handler": &"_on_resolve_ritual_closed"},
	{"signal": &"seal_strike_resolved", "handler": &"_on_seal_strike_resolved"},
	{"signal": &"crowd_favor_changed", "handler": &"_on_crowd_favor_changed"},
	{"signal": &"ledger_changed", "handler": &"_on_ledger_changed"},
	{"signal": &"bando_changed", "handler": &"_on_bando_changed"},
	{"signal": &"bet_placed", "handler": &"_on_bet_placed_impact"},
	{"signal": &"push_luck_opened", "handler": &"_on_push_luck_opened"},
	{"signal": &"push_luck_closed", "handler": &"_on_push_luck_closed"},
	{"signal": &"scars_updated", "handler": &"_on_scars_updated"},
	{"signal": &"scar_applied", "handler": &"_on_scar_applied"},
]
const _ERA2_THEME_IDS: Array[StringName] = [
	&"ARENA_BLOOD",
]
const _ERA3_THEME_IDS: Array[StringName] = []
const _SILENCE_THEME_ID: StringName = &"ARENA_SILENCE"
const _SILENCE_OVERLAY_ALPHA: float = 0.24
const _ERA2_PANEL_MATERIAL: Material = preload("res://assets/ui/official/era2/materials/era2_grade_noise.tres")
const _ERA3_GLOBAL_MATERIAL: Material = preload("res://assets/ui/official/era3/materials/era3_global_grade_noise.tres")
const _SILENCE_OVERLAY_MATERIAL: Material = preload("res://assets/ui/official/silence/materials/silence_overlay_noise.tres")
const _VISUAL_TIER_BASE: int = 0
const _VISUAL_TIER_ERA2: int = 1
const _VISUAL_TIER_ERA3: int = 2

var _active_visual_tier: int = _VISUAL_TIER_BASE
var _silence_overlay_active: bool = false

# Restored UI/state declarations (were dropped, causing wide "identifier not declared" parse failures).
var _run_manager_port: RunManagerUiPort = null
var _arena: Node = null
var _phase_node_map: Dictionary = {}
var _last_shown_phase: int = -1

var _button_style_primary_normal: StyleBox = null
var _button_style_primary_hover: StyleBox = null
var _button_style_primary_pressed: StyleBox = null
var _button_style_primary_disabled: StyleBox = null

var _glory: int = 0
var _last_finale_glory: int = 0
var _escalation_level: int = 0
var _escalation_max: int = 0
var _selected_bet_id: StringName = &""
var _pending_confirm_bet_id: StringName = &""
var _current_bet_offer: Array[Dictionary] = []
var _require_bet_confirm: bool = false
var _ending_mode_active: bool = false
var _current_modal: Control = null
var _is_signing: bool = false

var _pending_bets: Array = []
var _bets_by_id: Dictionary = {}
var _bet_buttons: Array = []
var _bet_select_buttons_by_id: Dictionary = {}
var _bet_signature_buttons_by_id: Dictionary = {}
var _pyl_locked_buttons: Array = []
var _sign_feedback_buttons: Array = []
var _sign_feedback_panel: Control = null

var _pyl_locked: bool = false
var _pyl_request_sequence_id: int = 0
var _fast_countdown_active: bool = false
var _has_seen_controls: bool = false
var _controls_first_run_active: bool = true
var _sentence_banner_sequence_id: int = 0

var _special_arena_payload: Dictionary = {}
var _arena_theme_payload: Dictionary = {}
var _last_ritual_outcome_snapshot: Dictionary = {}

var _last_finale_title: String = ""
var _last_finale_title_key: String = ""
var _last_finale_text: String = ""
var _last_final_report: Dictionary = {}
var _last_finale_scars: Array = []
var _last_finale_ending_id: String = ""
var _last_finale_seed: int = 0
var _last_finale_stats: Dictionary = {}
var _last_finale_hint: String = ""
var _last_ending_icon_path: String = ENDING_ICON_FALLBACK_PATH
var _last_next_bet_enabled: bool = false
var _last_register_message: String = ""
var _last_register_message_key: String = ""
var _last_register_final: bool = false
var _last_register_ending_key: String = ""
var _last_verdict_outcome: StringName = &"LOSS"
var _last_verdict_sentence: String = ""
var _last_verdict_charge: String = ""
var _last_verdict_crowd_line: String = ""
# Lauro's strophe over the closed percorso (RunManager payload "gesta").
var _last_gesta: Dictionary = {}
var _last_verdict_crowd_line_key: String = ""
var _character_audience_source: String = ""
var _last_verdict_pacts: Array[String] = []
var _last_verdict_condanne: Array[String] = []
var _final_dossier_state: StringName = FINAL_DOSSIER_STATE_OPEN
var _final_dossier_route_locked: bool = false
var _final_dossier_request_sequence_id: int = 0
var _scars_detail_text: String = ""
var _bet_confirm_default_text: String = ""

var _arena_resolution_tween: Tween = null
var _scar_popup_tween: Tween = null
var _register_annotation_tween: Tween = null
var _quick_cut_tween: Tween = null
var _sign_feedback_tween: Tween = null
var _pyl_lock_feedback_tween: Tween = null
var _bet_modal_fade_tween: Tween = null
var _pact_sealed_modal_fade_tween: Tween = null
var _resolve_ritual_modal_fade_tween: Tween = null
var _intermediate_choice_modal_fade_tween: Tween = null
var _push_luck_modal_fade_tween: Tween = null
var _game_over_modal_fade_tween: Tween = null
var _verdict_reveal_tween: Tween = null
var _verdict_reveal_sequence_id: int = 0
var _pressure_pulse_tween: Tween = null

var _betting_overlay_hud_visibility_cached: bool = false
var _betting_overlay_hud_visible_before: bool = true
var _betting_overlay_bet_badge_visible_before: bool = true
var _betting_overlay_glory_visible_before: bool = true
var _betting_overlay_scars_visible_before: bool = true
var _betting_overlay_scars_visibility_cached: bool = false
var _betting_overlay_theme_visibility_cached: bool = false
var _betting_overlay_theme_title_visible_before: bool = true
var _betting_overlay_theme_subtitle_visible_before: bool = true

var boot_fail_overlay: Control = null
var boot_fail_body: Label = null
var boot_fail_button: Button = null
var controls_hint_panel: Control = null
var hud_root: Control = null
var modals_root: Control = null
var modal_dimmer: ColorRect = null
var hud_top_left_stats_box: Control = null
var run_safe_margin: Control = null

var glory_value_label: Label = null
var bet_badge_value_label: Label = null
var escalation_row: Control = null
var escalation_label: Label = null
var escalation_bar: Range = null
var pressure_state_label: Label = null
var _pressure_fill_style: StyleBoxFlat = null
var _pressure_background_style: StyleBoxFlat = null
var special_arena_label: Label = null
var condanna_focus_label: Label = null
var audience_context_panel: Control = null
var audience_context_label: Label = null
var countdown_label: Label = null
var countdown_panel: Control = null

var scars_panel: Control = null
var crowd_favor_panel: Control = null
var _gesture_exchange: Dictionary = {}
var _ledger_denari: int = 0
var _crowd_favor_value: int = 0
var _scars_count: int = 0
# The balance row: the five numbers a bet weighs, always in the rail.
var balance_row: HBoxContainer = null
var _balance_cells: Dictionary = {}
const BALANCE_CELL_KEYS: Array[String] = ["posta", "pressure", "favor", "scars", "ledger", "arena"]
var crowd_favor_bar: ProgressBar = null
var crowd_favor_body: Label = null
var crowd_favor_note: Label = null
var bando_panel: Control = null
var bando_bar: ProgressBar = null
var bando_body: Label = null
var bando_note: Label = null
var _bando_view: Dictionary = {}
var _bando_receipt_preview: Dictionary = {}
var scars_label: Label = null
var scars_detail_panel: Control = null
var scars_detail_text: RichTextLabel = null
var scars_detail_close: Button = null

var sentence_banner: Control = null
var sentence_title_label: Label = null
var sentence_rule_label: Label = null
var sentence_doom_label: Label = null
var register_blocker: Control = null
var register_annotation_label: Label = null
var quick_cut_blocker: Control = null
var quick_cut_shade: ColorRect = null
var quick_cut_label_panel: Control = null
var quick_cut_label: Label = null
var silence_overlay: ColorRect = null
var torch_flicker_overlay: ColorRect = null
var torch_flicker_player: AnimationPlayer = null
var ending_background: Control = null

var arena_theme_title_panel: Control = null
var arena_theme_title_label: Label = null
var arena_theme_subtitle_panel: Control = null
var arena_theme_subtitle_label: Label = null
var arena_resolution_panel: Control = null
var arena_resolution_label: Label = null
var _pending_resolution_context_line: String = ""
var _resolve_ritual_base_body: String = ""

var bet_panel: Control = null
var bet_modal: Control = null
var stake_row: Control = null
var stake_input: SpinBox = null
var bet_buttons_container: Control = null
var bet_confirm_row: Control = null
var bet_confirm_label: Label = null
var bet_confirm_button: Button = null
var betting_circle: BettingCircleUI = null

var pact_sealed_modal: Control = null
var pact_sealed_panel: Control = null
var pact_sealed_title: Label = null
var pact_sealed_subtitle: Label = null
var resolve_ritual_modal: Control = null
var resolve_ritual_panel: Control = null
var resolve_ritual_title: Label = null
var resolve_ritual_subtitle: Label = null
var resolve_ritual_prompt: Label = null
var resolve_ritual_strike_button: Button = null
var resolve_ritual_seal_pips: Array[Panel] = []
var pact_sealed_advance_button: Button = null
var resolve_ritual_advance_button: Button = null
var _pact_tablet_locked: bool = false
var _pact_tablet_request_sequence_id: int = 0
var _resolve_ritual_strike_count: int = 0
var _resolve_ritual_strike_on_beat: bool = false
var _seal_awaiting_scar_choice: bool = false
var _impact: Node = null
var _resolve_ritual_started_msec: int = 0
var _resolve_ritual_pulse_tween: Tween = null
var _resolve_ritual_hit_tween: Tween = null
var _judgment_seal_locked: bool = false
var _judgment_seal_request_sequence_id: int = 0

var intermediate_choice_modal: Control = null
var intermediate_choice_panel: Control = null
var intermediate_choice_label: Label = null
var intermediate_choice_audience_label: Label = null
var intermediate_choice_placa_button: Button = null
var intermediate_choice_provoca_button: Button = null
var _gesture_choice_locked: bool = false
var _gesture_choice_request_sequence_id: int = 0

var push_luck_modal: Control = null
var push_luck_panel: Control = null
var push_luck_title: Label = null
var push_luck_info: Label = null
var push_luck_details: Label = null
var push_luck_audience_label: Label = null
var push_luck_audience_reason: Label = null
var push_luck_cashout_button: Button = null
var push_luck_cashout_note: Label = null
var push_luck_condanna_button: Button = null
var push_luck_condanna_note: Label = null
var push_luck_double_button: Button = null
var push_luck_double_note: Label = null

var game_over_modal: Control = null
var game_over_panel: Control = null
var game_over_scroll: ScrollContainer = null
var ending_text: RichTextLabel = null
var verdict_header: Label = null
var verdict_outcome: Label = null
var verdict_icon: TextureRect = null
var verdict_sentence_label: Label = null
var verdict_charge_label: Label = null
var verdict_sections: Control = null
var verdict_pacts_text: RichTextLabel = null
var verdict_condanne_text: RichTextLabel = null
var verdict_crowd_section: Control = null
var verdict_crowd_text: Label = null
var next_bet_button: Button = null
var restart_button: Button = null
var quit_button: Button = null

var fast_countdown_panel: Control = null
var fast_countdown_label: Label = null
var fast_blink_timer: Timer = null

var intro_select_win_button: Button = null
var intro_select_fast_button: Button = null
var _lbl_intro_title: Label = null
var _lbl_intro_subtitle: Label = null
var _lbl_intro_body: Label = null
var _lbl_intro_body_stake: Label = null
var _lbl_intro_footer: Label = null

var _checkpoint_save_failed := false
var scar_popup_panel: Control = null
var scar_popup: RichTextLabel = null

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_run_manager_port = RunManagerUiPort.new(get_tree())
	_bind_scene_nodes()
	GameEvents.run_checkpoint_save_status_changed.connect(_on_run_checkpoint_save_status_changed)
	_impact = ImpactFeedbackScript.new()
	_impact.name = "ImpactFeedback"
	add_child(_impact)
	_impact.setup(self, Callable(self, "_is_reduced_motion"))
	if GameEvents != null and GameEvents.has_signal("settings_changed"):
		var settings_callable: Callable = Callable(self, "_on_settings_changed")
		if not GameEvents.settings_changed.is_connected(settings_callable):
			GameEvents.settings_changed.connect(settings_callable)
	if boot_fail_button != null:
		var boot_fail_callable: Callable = Callable(self, "_on_boot_fail_back_to_menu")
		if not boot_fail_button.pressed.is_connected(boot_fail_callable):
			boot_fail_button.pressed.connect(boot_fail_callable)
	if not _validate_ui_boot():
		return
	if not _validate_ui_contract_or_show_boot_fail():
		return
	_button_style_primary_normal = _safe_load_stylebox(BUTTON_STYLE_PRIMARY_NORMAL_PATH)
	_button_style_primary_hover = _safe_load_stylebox(BUTTON_STYLE_PRIMARY_HOVER_PATH)
	_button_style_primary_pressed = _safe_load_stylebox(BUTTON_STYLE_PRIMARY_PRESSED_PATH)
	_button_style_primary_disabled = _safe_load_stylebox(BUTTON_STYLE_PRIMARY_DISABLED_PATH)
	if controls_hint_panel != null:
		controls_hint_panel.visible = true
		_has_seen_controls = false
		_controls_first_run_active = true
	_init_phase_node_map()
	_verify_phase_paths()
	_wire_standard_game_event_signals()
	_refresh_scars_ui([])

	if bet_panel == null:
		push_warning("Bet UI missing, disabling betting panel.")
	else:
		_set_bet_modal(false)
		if stake_input == null or bet_buttons_container == null:
			push_warning("Bet UI nodes incomplete, disabling betting panel.")
			_set_bet_modal(false)
		else:
			if stake_row != null:
				stake_row.visible = false
			stake_input.editable = false
			stake_input.value = 0
			_clear_bet_buttons()
			_reset_bet_confirmation()
			if bet_confirm_button != null:
				var confirm_callable: Callable = Callable(self, "_on_bet_confirm_pressed")
				if not bet_confirm_button.pressed.is_connected(confirm_callable):
					bet_confirm_button.pressed.connect(confirm_callable)
				_wire_sign_preview(bet_confirm_button)

	if scar_popup_panel != null:
		scar_popup_panel.visible = false
	if arena_resolution_label != null:
		arena_resolution_label.visible = false
	if arena_resolution_panel != null:
		arena_resolution_panel.visible = false

	if fast_blink_timer != null:
		var blink_callable: Callable = Callable(self, "_on_fast_blink_tick")
		if not fast_blink_timer.timeout.is_connected(blink_callable):
			fast_blink_timer.timeout.connect(blink_callable)

	if restart_button != null:
		if not restart_button.pressed.is_connected(Callable(self, "_on_restart_pressed")):
			restart_button.pressed.connect(Callable(self, "_on_restart_pressed"))
		_wire_sign_preview(restart_button)
	if next_bet_button != null:
		if not next_bet_button.pressed.is_connected(Callable(self, "_on_retry_pressed")):
			next_bet_button.pressed.connect(Callable(self, "_on_retry_pressed"))
		_wire_sign_preview(next_bet_button)
	if quit_button != null:
		if not quit_button.pressed.is_connected(Callable(self, "_on_quit_pressed")):
			quit_button.pressed.connect(Callable(self, "_on_quit_pressed"))
		_wire_sign_preview(quit_button)
	if push_luck_panel != null:
		_set_push_luck_modal(false)
	if modal_dimmer != null:
		modal_dimmer.visible = false
		modal_dimmer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if scars_panel != null:
		var scars_gui_callable: Callable = Callable(self, "_on_scars_panel_gui_input")
		if not scars_panel.gui_input.is_connected(scars_gui_callable):
			scars_panel.gui_input.connect(scars_gui_callable)
	if scars_detail_panel != null:
		scars_detail_panel.visible = false
		if scars_detail_close != null:
			var close_callable: Callable = Callable(self, "_on_scars_detail_closed")
			if not scars_detail_close.pressed.is_connected(close_callable):
				scars_detail_close.pressed.connect(close_callable)
			_wire_sign_preview(scars_detail_close)
	_wire_intermediate_choice_buttons()
	_wire_push_luck_buttons()
	_wire_ritual_advance_buttons()
	_wire_intro_phase_buttons()
	_apply_manifesto_print()
	PixelRitualStage.install(self, pact_sealed_panel, "FIRST_REACTION")
	PixelRitualStage.install(self, intermediate_choice_panel, "MID_CHOICE")
	PixelRitualStage.install(self, resolve_ritual_panel, "RESOLUTION")
	_install_arena_presence()
	var status_header := StatusHeader.new()
	status_header.name = "RitualStatusHeader"
	hud_root.add_child(status_header)
	status_header.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	call_deferred("_apply_campaign_environment")

	_refresh_runtime_group_cache(true)

func _wire_standard_game_event_signals() -> void:
	for required_spec: Dictionary in _GAME_EVENT_WIRING_REQUIRED:
		var required_signal_name: StringName = StringName(str(required_spec.get("signal", "")))
		var required_handler_name: StringName = StringName(str(required_spec.get("handler", "")))
		_connect_game_event_signal(required_signal_name, required_handler_name, false)
	for guarded_spec: Dictionary in _GAME_EVENT_WIRING_GUARDED:
		var guarded_signal_name: StringName = StringName(str(guarded_spec.get("signal", "")))
		var guarded_handler_name: StringName = StringName(str(guarded_spec.get("handler", "")))
		_connect_game_event_signal(guarded_signal_name, guarded_handler_name, true)

func _connect_game_event_signal(signal_name: StringName, handler_name: StringName, require_has_signal: bool) -> void:
	if signal_name == StringName() or handler_name == StringName():
		return
	var signal_name_text: String = str(signal_name)
	if not GameEvents.has_signal(signal_name_text):
		if require_has_signal:
			return
		push_error("UI wiring missing required GameEvents signal: %s" % signal_name_text)
		return
	var handler_callable: Callable = Callable(self, handler_name)
	if GameEvents.is_connected(signal_name, handler_callable):
		return
	var connect_error: int = GameEvents.connect(signal_name, handler_callable)
	if connect_error != OK:
		push_error("UI wiring failed for GameEvents.%s -> %s (error=%d)" % [
			signal_name_text,
			str(handler_name),
			connect_error,
		])

func _emit_game_event_signal_if_available(signal_name: StringName, args: Array = []) -> bool:
	if GameEvents == null:
		return false
	var signal_name_text: String = str(signal_name)
	if signal_name_text == "":
		return false
	if not GameEvents.has_signal(signal_name_text):
		return false
	var emit_payload: Array = [signal_name_text]
	emit_payload.append_array(args)
	GameEvents.callv("emit_signal", emit_payload)
	return true

func _has_game_event_signal(signal_name: StringName) -> bool:
	if GameEvents == null:
		return false
	var signal_name_text: String = str(signal_name)
	if signal_name_text == "":
		return false
	return GameEvents.has_signal(signal_name_text)

func _emit_modal_telemetry(modal_key: String, active: bool) -> void:
	if active:
		_emit_game_event_signal_if_available(&"modal_opened", [modal_key])
	else:
		_emit_game_event_signal_if_available(&"modal_closed", [modal_key])

func _bind_scene_nodes() -> void:
	# Core roots / overlays
	hud_root = get_node_or_null("HUD") as Control
	modals_root = get_node_or_null("UI_RunRoot") as Control
	modal_dimmer = get_node_or_null("UI_RunRoot/ModalDimmer") as ColorRect
	run_safe_margin = get_node_or_null("UI_RunRoot/SafeMargin") as Control
	controls_hint_panel = get_node_or_null("UI_RunRoot/SafeMargin/Grid/BottomHintRow") as Control
	boot_fail_overlay = get_node_or_null("UI_RunRoot/Overlays/BootFailOverlay") as Control
	boot_fail_body = get_node_or_null("UI_RunRoot/Overlays/BootFailOverlay/Center/Panel/VBox/Lbl_BootFail_Body") as Label
	boot_fail_button = get_node_or_null("UI_RunRoot/Overlays/BootFailOverlay/Center/Panel/VBox/Btn_BootFail_BackToMenu") as Button
	silence_overlay = get_node_or_null("UI_RunRoot/Overlays/SilenceOverlay/SilenceRect") as ColorRect
	torch_flicker_overlay = get_node_or_null("UI_RunRoot/TorchFlickerOverlay") as ColorRect
	torch_flicker_player = get_node_or_null("UI_RunRoot/TorchFlickerPlayer") as AnimationPlayer
	ending_background = get_node_or_null("UI_RunRoot/EndingBackground") as Control

	# HUD labels
	bet_badge_value_label = get_node_or_null("HUD/SafeMargin/TopRow/LeftColumn/BetBadge/BetBadgeMargin/BetBadgeContent/BetBadgeValuePanel/BetBadgeValue") as Label
	glory_value_label = get_node_or_null("HUD/SafeMargin/TopRow/LeftColumn/GloryPanel/GloryMargin/GloryContent/GloryValuePanel/GloryValueLabel") as Label
	hud_top_left_stats_box = get_node_or_null("HUD/SafeMargin/TopRow/LeftColumn") as Control
	escalation_row = get_node_or_null("HUD/PressureRail") as Control
	escalation_label = get_node_or_null("HUD/PressureRail/PressureRailMargin/EscalationRow/EscalationLabelPanel/EscalationLabel") as Label
	escalation_bar = get_node_or_null("HUD/PressureRail/PressureRailMargin/EscalationRow/EscalationBar") as Range
	pressure_state_label = get_node_or_null("HUD/PressureRail/PressureRailMargin/EscalationRow/PressureStateLabelPanel/PressureStateLabel") as Label
	scars_panel = get_node_or_null("HUD/ScarsPanel") as Control
	crowd_favor_panel = get_node_or_null("HUD/CrowdFavorPanel") as Control
	crowd_favor_bar = get_node_or_null("HUD/CrowdFavorPanel/CrowdFavorVBox/CrowdFavorBar") as ProgressBar
	crowd_favor_body = get_node_or_null("HUD/CrowdFavorPanel/CrowdFavorVBox/CrowdFavorBody") as Label
	crowd_favor_note = get_node_or_null("HUD/CrowdFavorPanel/CrowdFavorVBox/CrowdFavorNote") as Label
	bando_panel = get_node_or_null("HUD/BandoPanel") as Control
	bando_bar = get_node_or_null("HUD/BandoPanel/BandoVBox/BandoBar") as ProgressBar
	bando_body = get_node_or_null("HUD/BandoPanel/BandoVBox/BandoBody") as Label
	bando_note = get_node_or_null("HUD/BandoPanel/BandoVBox/BandoNote") as Label
	scars_label = get_node_or_null("HUD/ScarsPanel/ScarsVBox/ScarsScroll/ScarsEntries/ScarsLabelPanel/ScarsLabel") as Label
	audience_context_panel = get_node_or_null("HUD/AudienceContextLabelPanel") as Control
	audience_context_label = get_node_or_null("HUD/AudienceContextLabelPanel/AudienceContextLabel") as Label
	register_blocker = get_node_or_null("HUD/RegisterAnnotationBlocker") as Control
	register_annotation_label = get_node_or_null("HUD/RegisterAnnotationBlocker/RegisterAnnotationLabelPanel/RegisterAnnotationLabel") as Label
	quick_cut_blocker = get_node_or_null("HUD/QuickCutBlocker") as Control
	quick_cut_shade = get_node_or_null("HUD/QuickCutBlocker/QuickCutShade") as ColorRect
	quick_cut_label_panel = get_node_or_null("HUD/QuickCutBlocker/QuickCutLabelPanel") as Control
	quick_cut_label = get_node_or_null("HUD/QuickCutBlocker/QuickCutLabelPanel/QuickCutLabel") as Label
	sentence_banner = get_node_or_null("HUD/SentenceBanner") as Control
	sentence_title_label = get_node_or_null("HUD/SentenceBanner/SentencePanel/SentenceMargin/SentenceVBox/SentenceTitlePanel/SentenceTitle") as Label
	sentence_rule_label = get_node_or_null("HUD/SentenceBanner/SentencePanel/SentenceMargin/SentenceVBox/SentenceRulePanel/SentenceRule") as Label
	sentence_doom_label = get_node_or_null("HUD/SentenceBanner/SentencePanel/SentenceMargin/SentenceVBox/SentenceDoomPanel/SentenceDoom") as Label
	arena_theme_title_panel = get_node_or_null("HUD/ArenaThemeTitleLabelPanel") as Control
	arena_theme_title_label = get_node_or_null("HUD/ArenaThemeTitleLabelPanel/ArenaThemeTitleLabel") as Label
	arena_theme_subtitle_panel = get_node_or_null("HUD/ArenaThemeSubtitleLabelPanel") as Control
	arena_theme_subtitle_label = get_node_or_null("HUD/ArenaThemeSubtitleLabelPanel/ArenaThemeSubtitleLabel") as Label
	special_arena_label = arena_theme_title_label
	condanna_focus_label = arena_theme_subtitle_label

	# Intro / betting
	bet_modal = get_node_or_null("UI_RunRoot/Phase_INTRO") as Control
	bet_panel = get_node_or_null("UI_RunRoot/Phase_INTRO/Panel_INTRO") as Control
	bet_buttons_container = get_node_or_null("UI_RunRoot/Phase_INTRO/Panel_INTRO/BetMargin/BetScroll/Box_INTRO/BetButtons") as Control
	stake_row = get_node_or_null("UI_RunRoot/Phase_INTRO/Panel_INTRO/BetMargin/BetScroll/Box_INTRO/StakeRow") as Control
	stake_input = get_node_or_null("UI_RunRoot/Phase_INTRO/Panel_INTRO/BetMargin/BetScroll/Box_INTRO/StakeRow/StakeInput") as SpinBox
	bet_confirm_row = get_node_or_null("UI_RunRoot/Phase_INTRO/Panel_INTRO/BetMargin/BetScroll/Box_INTRO/BetConfirmRow") as Control
	bet_confirm_label = get_node_or_null("UI_RunRoot/Phase_INTRO/Panel_INTRO/BetMargin/BetScroll/Box_INTRO/BetConfirmRow/Lbl_INTRO_FOOTERPanel/Lbl_INTRO_FOOTER") as Label
	bet_confirm_button = get_node_or_null("UI_RunRoot/Phase_INTRO/Panel_INTRO/BetMargin/BetScroll/Box_INTRO/BetConfirmRow/Btn_INTRO_CONFIRM") as Button
	betting_circle = get_node_or_null("UI_RunRoot/BettingCircle") as BettingCircleUI

	# Pact / resolve
	pact_sealed_modal = get_node_or_null("UI_RunRoot/Phase_FIRST_REACTION") as Control
	pact_sealed_panel = get_node_or_null("UI_RunRoot/Phase_FIRST_REACTION/Panel_FIRST_REACTION") as Control
	pact_sealed_title = get_node_or_null("UI_RunRoot/Phase_FIRST_REACTION/Panel_FIRST_REACTION/Box_FIRST_REACTION/Lbl_FIRST_REACTION_TITLEPanel/Lbl_FIRST_REACTION_TITLE") as Label
	pact_sealed_subtitle = get_node_or_null("UI_RunRoot/Phase_FIRST_REACTION/Panel_FIRST_REACTION/Box_FIRST_REACTION/Lbl_FIRST_REACTION_BODYPanel/Lbl_FIRST_REACTION_BODY") as Label
	pact_sealed_advance_button = get_node_or_null("UI_RunRoot/Phase_FIRST_REACTION/Panel_FIRST_REACTION/Box_FIRST_REACTION/Btn_FIRST_REACTION_NEXT") as Button
	resolve_ritual_modal = get_node_or_null("UI_RunRoot/Phase_RESOLUTION") as Control
	resolve_ritual_panel = get_node_or_null("UI_RunRoot/Phase_RESOLUTION/Panel_RESOLUTION") as Control
	resolve_ritual_title = get_node_or_null("UI_RunRoot/Phase_RESOLUTION/Panel_RESOLUTION/Box_RESOLUTION/Lbl_RESOLUTION_TITLEPanel/Lbl_RESOLUTION_TITLE") as Label
	resolve_ritual_subtitle = get_node_or_null("UI_RunRoot/Phase_RESOLUTION/Panel_RESOLUTION/Box_RESOLUTION/Lbl_RESOLUTION_BODYPanel/Lbl_RESOLUTION_BODY") as Label
	resolve_ritual_prompt = get_node_or_null("UI_RunRoot/Phase_RESOLUTION/Panel_RESOLUTION/Box_RESOLUTION/Lbl_RESOLUTION_RITUAL_PROMPTPanel/Lbl_RESOLUTION_RITUAL_PROMPT") as Label
	resolve_ritual_strike_button = get_node_or_null("UI_RunRoot/Phase_RESOLUTION/Panel_RESOLUTION/Box_RESOLUTION/Btn_RESOLUTION_STRIKE") as Button
	resolve_ritual_seal_pips = _build_judgment_seal_pips(resolve_ritual_strike_button)
	resolve_ritual_advance_button = get_node_or_null("UI_RunRoot/Phase_RESOLUTION/Panel_RESOLUTION/Box_RESOLUTION/Btn_RESOLUTION_NEXT") as Button

	# Mid choice
	intermediate_choice_modal = get_node_or_null("UI_RunRoot/Phase_MID_CHOICE") as Control
	intermediate_choice_panel = get_node_or_null("UI_RunRoot/Phase_MID_CHOICE/Panel_MID_CHOICE") as Control
	intermediate_choice_label = get_node_or_null("UI_RunRoot/Phase_MID_CHOICE/Panel_MID_CHOICE/Box_MID_CHOICE/Lbl_MID_CHOICE_TITLEPanel/Lbl_MID_CHOICE_TITLE") as Label
	intermediate_choice_audience_label = get_node_or_null("UI_RunRoot/Phase_MID_CHOICE/Panel_MID_CHOICE/Box_MID_CHOICE/Lbl_MID_CHOICE_AUDIENCEPanel/Lbl_MID_CHOICE_AUDIENCE") as Label
	intermediate_choice_placa_button = get_node_or_null("UI_RunRoot/Phase_MID_CHOICE/Panel_MID_CHOICE/Box_MID_CHOICE/Box_MID_CHOICE_CHOICES/Btn_MID_CHOICE_SELECT_0") as Button
	intermediate_choice_provoca_button = get_node_or_null("UI_RunRoot/Phase_MID_CHOICE/Panel_MID_CHOICE/Box_MID_CHOICE/Box_MID_CHOICE_CHOICES/Btn_MID_CHOICE_SELECT_1") as Button

	# Push your luck
	push_luck_modal = get_node_or_null("UI_RunRoot/Phase_PUSH_YOUR_LUCK") as Control
	push_luck_panel = get_node_or_null("UI_RunRoot/Phase_PUSH_YOUR_LUCK/Panel_PUSH_YOUR_LUCK") as Control
	push_luck_title = get_node_or_null("UI_RunRoot/Phase_PUSH_YOUR_LUCK/Panel_PUSH_YOUR_LUCK/Box_PUSH_YOUR_LUCK/Lbl_PUSH_YOUR_LUCK_TITLEPanel/Lbl_PUSH_YOUR_LUCK_TITLE") as Label
	push_luck_info = get_node_or_null("UI_RunRoot/Phase_PUSH_YOUR_LUCK/Panel_PUSH_YOUR_LUCK/Box_PUSH_YOUR_LUCK/Lbl_PUSH_YOUR_LUCK_BODYPanel/Lbl_PUSH_YOUR_LUCK_BODY") as Label
	push_luck_details = get_node_or_null("UI_RunRoot/Phase_PUSH_YOUR_LUCK/Panel_PUSH_YOUR_LUCK/Box_PUSH_YOUR_LUCK/Lbl_PUSH_YOUR_LUCK_SUBTITLEPanel/Lbl_PUSH_YOUR_LUCK_SUBTITLE") as Label
	push_luck_audience_label = get_node_or_null("UI_RunRoot/Phase_PUSH_YOUR_LUCK/Panel_PUSH_YOUR_LUCK/Box_PUSH_YOUR_LUCK/Lbl_PUSH_YOUR_LUCK_HINTPanel/Lbl_PUSH_YOUR_LUCK_HINT") as Label
	push_luck_audience_reason = get_node_or_null("UI_RunRoot/Phase_PUSH_YOUR_LUCK/Panel_PUSH_YOUR_LUCK/Box_PUSH_YOUR_LUCK/Lbl_PUSH_YOUR_LUCK_FOOTERPanel/Lbl_PUSH_YOUR_LUCK_FOOTER") as Label
	push_luck_cashout_button = get_node_or_null("UI_RunRoot/Phase_PUSH_YOUR_LUCK/Panel_PUSH_YOUR_LUCK/Box_PUSH_YOUR_LUCK/Box_PUSH_YOUR_LUCK_CHOICES/Box_PUSH_YOUR_LUCK_CHOICE_0/Btn_PUSH_YOUR_LUCK_CASHOUT") as Button
	push_luck_cashout_note = get_node_or_null("UI_RunRoot/Phase_PUSH_YOUR_LUCK/Panel_PUSH_YOUR_LUCK/Box_PUSH_YOUR_LUCK/Box_PUSH_YOUR_LUCK_CHOICES/Box_PUSH_YOUR_LUCK_CHOICE_0/Lbl_PUSH_YOUR_LUCK_CHOICE_0Panel/Lbl_PUSH_YOUR_LUCK_CHOICE_0") as Label
	push_luck_condanna_button = get_node_or_null("UI_RunRoot/Phase_PUSH_YOUR_LUCK/Panel_PUSH_YOUR_LUCK/Box_PUSH_YOUR_LUCK/Box_PUSH_YOUR_LUCK_CHOICES/Box_PUSH_YOUR_LUCK_CHOICE_1/Btn_PUSH_YOUR_LUCK_CONDANNA") as Button
	push_luck_condanna_note = get_node_or_null("UI_RunRoot/Phase_PUSH_YOUR_LUCK/Panel_PUSH_YOUR_LUCK/Box_PUSH_YOUR_LUCK/Box_PUSH_YOUR_LUCK_CHOICES/Box_PUSH_YOUR_LUCK_CHOICE_1/Lbl_PUSH_YOUR_LUCK_CHOICE_1Panel/Lbl_PUSH_YOUR_LUCK_CHOICE_1") as Label
	push_luck_double_button = get_node_or_null("UI_RunRoot/Phase_PUSH_YOUR_LUCK/Panel_PUSH_YOUR_LUCK/Box_PUSH_YOUR_LUCK/Box_PUSH_YOUR_LUCK_CHOICES/Box_PUSH_YOUR_LUCK_CHOICE_2/Btn_PUSH_YOUR_LUCK_DOUBLE") as Button
	push_luck_double_note = get_node_or_null("UI_RunRoot/Phase_PUSH_YOUR_LUCK/Panel_PUSH_YOUR_LUCK/Box_PUSH_YOUR_LUCK/Box_PUSH_YOUR_LUCK_CHOICES/Box_PUSH_YOUR_LUCK_CHOICE_2/Lbl_PUSH_YOUR_LUCK_FOOTER_CHOICEPanel/Lbl_PUSH_YOUR_LUCK_FOOTER_CHOICE") as Label

	# End run
	scar_popup_panel = get_node_or_null("HUD/ScarPopupPanel") as Control
	if scar_popup_panel != null:
		ManifestoKit.apply_panel(scar_popup_panel, &"ink")
	scar_popup = get_node_or_null("HUD/ScarPopupPanel/ScarPopupMargin/ScarPopupTextPanel/ScarPopup") as RichTextLabel
	scars_detail_panel = get_node_or_null("UI_RunRoot/ScarsDetailPanel") as Control
	scars_detail_text = get_node_or_null("UI_RunRoot/ScarsDetailPanel/ScarsDetailVBox/ScarsDetailTextPanel/ScarsDetailText") as RichTextLabel
	scars_detail_close = get_node_or_null("UI_RunRoot/ScarsDetailPanel/ScarsDetailVBox/ScarsDetailClose") as Button
	scars_detail_panel.visibility_changed.connect(_sync_scars_detail_blocker)
	game_over_modal = get_node_or_null("UI_RunRoot/Phase_END_RUN") as Control
	game_over_panel = get_node_or_null("UI_RunRoot/Phase_END_RUN/Panel_END_RUN") as Control
	verdict_header = get_node_or_null("UI_RunRoot/Phase_END_RUN/Panel_END_RUN/Box_END_RUN/Lbl_END_RUN_TITLE") as Label
	verdict_icon = get_node_or_null("UI_RunRoot/Phase_END_RUN/Panel_END_RUN/Box_END_RUN/EndingIcon") as TextureRect
	verdict_outcome = get_node_or_null("UI_RunRoot/Phase_END_RUN/Panel_END_RUN/Box_END_RUN/Lbl_END_RUN_SUBTITLEPanel/Lbl_END_RUN_SUBTITLE") as Label
	verdict_sentence_label = get_node_or_null("UI_RunRoot/Phase_END_RUN/Panel_END_RUN/Box_END_RUN/Lbl_END_RUN_BODY") as Label
	verdict_charge_label = get_node_or_null("UI_RunRoot/Phase_END_RUN/Panel_END_RUN/Box_END_RUN/Lbl_END_RUN_HINTPanel/Lbl_END_RUN_HINT") as Label
	game_over_scroll = get_node_or_null("UI_RunRoot/Phase_END_RUN/Panel_END_RUN/Box_END_RUN/Box_END_RUN_SCROLL") as ScrollContainer
	ending_text = get_node_or_null("UI_RunRoot/Phase_END_RUN/Panel_END_RUN/Box_END_RUN/Box_END_RUN_SCROLL/Box_END_RUN_MARGIN/Lbl_END_RUN_FOOTERPanel/Lbl_END_RUN_FOOTER") as RichTextLabel
	verdict_sections = get_node_or_null("UI_RunRoot/Phase_END_RUN/Panel_END_RUN/Box_END_RUN/Box_END_RUN_DETAILS") as Control
	verdict_pacts_text = get_node_or_null("UI_RunRoot/Phase_END_RUN/Panel_END_RUN/Box_END_RUN/Box_END_RUN_DETAILS/Box_END_RUN_PACTS/Lbl_END_RUN_PACTS_BODYPanel/Lbl_END_RUN_PACTS_BODY") as RichTextLabel
	verdict_condanne_text = get_node_or_null("UI_RunRoot/Phase_END_RUN/Panel_END_RUN/Box_END_RUN/Box_END_RUN_DETAILS/Box_END_RUN_CONDANNE/Lbl_END_RUN_CONDANNE_BODYPanel/Lbl_END_RUN_CONDANNE_BODY") as RichTextLabel
	verdict_crowd_section = get_node_or_null("UI_RunRoot/Phase_END_RUN/Panel_END_RUN/Box_END_RUN/Box_END_RUN_DETAILS/Box_END_RUN_CROWD") as Control
	verdict_crowd_text = get_node_or_null("UI_RunRoot/Phase_END_RUN/Panel_END_RUN/Box_END_RUN/Box_END_RUN_DETAILS/Box_END_RUN_CROWD/Lbl_END_RUN_CROWD_BODYPanel/Lbl_END_RUN_CROWD_BODY") as Label
	restart_button = get_node_or_null("UI_RunRoot/Phase_END_RUN/Panel_END_RUN/Box_END_RUN/EndRunRouteTabs/Btn_END_RUN_RESTART") as Button
	next_bet_button = get_node_or_null("UI_RunRoot/Phase_END_RUN/Panel_END_RUN/Box_END_RUN/EndRunRouteTabs/Btn_END_RUN_NEXT_BET") as Button
	quit_button = get_node_or_null("UI_RunRoot/Phase_END_RUN/Panel_END_RUN/Box_END_RUN/EndRunRouteTabs/Btn_END_RUN_QUIT") as Button

func _init_phase_node_map() -> void:
	_phase_node_map = {
		RunPhaseContract.MAIN_MENU: bet_modal,
		RunPhaseContract.RUN_INIT: bet_modal,
		RunPhaseContract.BET_PRESENT: bet_modal,
		RunPhaseContract.BET_COMMITTED: pact_sealed_modal,
		RunPhaseContract.INTERMEDIATE_CHOICE: intermediate_choice_modal,
		RunPhaseContract.PUSH_YOUR_LUCK: push_luck_modal,
		RunPhaseContract.NEXT_BET: bet_modal,
		RunPhaseContract.GAME_OVER: game_over_modal,
	}

func _verify_phase_paths() -> void:
	if get_node_or_null("UI_RunRoot") == null:
		push_error("UI: missing node UI_RunRoot")
	for path: String in _PHASE_CONTAINER_PATHS:
		if get_node_or_null(path) == null:
			push_error("UI: missing node %s" % path)
	for phase_key: Variant in _phase_node_map.keys():
		var mapped_phase: int = int(phase_key)
		var mapped_node: Control = _phase_node_map.get(mapped_phase, null) as Control
		if mapped_node == null:
			push_error("UI: missing phase mapping target for %s" % RunPhaseContract.get_phase_name(mapped_phase))

func show_phase(phase: int) -> void:
	_last_shown_phase = phase
	if phase != RunPhaseContract.PUSH_YOUR_LUCK and not _bando_receipt_preview.is_empty():
		_bando_receipt_preview.clear()
		_render_bando_panel()
	if _phase_node_map.is_empty():
		push_error("UI: missing phase mapping for %s" % RunPhaseContract.get_phase_name(phase))
		return
	for mapped_phase_key: Variant in _phase_node_map.keys():
		var mapped_phase: int = int(mapped_phase_key)
		var phase_node: Control = _phase_node_map.get(mapped_phase, null) as Control
		if phase_node != null:
			phase_node.visible = false
	var target: Control = _phase_node_map.get(phase, null) as Control
	if target == null:
		push_error("UI: unmapped phase %s" % RunPhaseContract.get_phase_name(phase))
		_refresh_modal_dimmer()
		return
	target.visible = true
	_current_modal = target
	_reset_sign_feedback()
	_reset_pyl_lock_state()
	_reset_pact_tablet_state()
	_reset_gesture_choice_state()
	_reset_judgment_seal_state()
	if phase == RunPhaseContract.BET_PRESENT or phase == RunPhaseContract.NEXT_BET:
		_reset_decision_surface(bet_panel, _bet_buttons, condanna_focus_label)
	elif phase == RunPhaseContract.PUSH_YOUR_LUCK:
		_reset_decision_surface(push_luck_panel, _collect_pyl_buttons(), push_luck_audience_reason)
	if hud_top_left_stats_box != null:
		hud_top_left_stats_box.visible = phase != RunPhaseContract.GAME_OVER
	if arena_theme_title_panel != null:
		arena_theme_title_panel.visible = false
	if arena_theme_subtitle_panel != null:
		arena_theme_subtitle_panel.visible = false
	_apply_visual_tier(_active_visual_tier)
	_set_silence_overlay_active(_silence_overlay_active)
	_refresh_modal_dimmer()
	_update_escalation_bar()

func _validate_ui_boot() -> bool:
	var errors: Array[String] = []
	if get_node_or_null("UI_RunRoot/BettingCircle") == null:
		errors.append("UI_RunRoot/BettingCircle")
	var ending_text_path: String = "UI_RunRoot/Phase_END_RUN/Panel_END_RUN/Box_END_RUN/Box_END_RUN_SCROLL/Box_END_RUN_MARGIN/Lbl_END_RUN_FOOTERPanel/Lbl_END_RUN_FOOTER"
	if get_node_or_null(ending_text_path) == null:
		errors.append(ending_text_path)
	var required_nodes: Array[String] = [
		"UI_RunRoot/Phase_INTRO",
		"UI_RunRoot/Phase_RESOLUTION",
		"UI_RunRoot/Phase_MID_CHOICE",
		"UI_RunRoot/Phase_MID_CHOICE/Panel_MID_CHOICE",
		"UI_RunRoot/Phase_PUSH_YOUR_LUCK",
		"UI_RunRoot/Phase_PUSH_YOUR_LUCK/Panel_PUSH_YOUR_LUCK",
		"UI_RunRoot/Phase_END_RUN",
		"UI_RunRoot/Phase_END_RUN/Panel_END_RUN",
		"HUD/PressureRail/PressureRailMargin/EscalationRow/EscalationLabelPanel/EscalationLabel",
		"HUD/PressureRail/PressureRailMargin/EscalationRow/PressureStateLabelPanel/PressureStateLabel",
		"UI_RunRoot/Phase_INTRO/Panel_INTRO/BetMargin/BetScroll/Box_INTRO/BetButtons",
	]
	for node_path: String in required_nodes:
		if get_node_or_null(node_path) == null:
			errors.append(node_path)
	if errors.size() > 0:
		_show_boot_fail(errors)
		return false
	return true

func _disable_ui_interactions() -> void:
	process_mode = Node.PROCESS_MODE_DISABLED
	set_process(false)
	set_process_input(false)
	set_process_unhandled_input(false)

func _validate_ui_contract_or_show_boot_fail() -> bool:
	var missing: Array[String] = []
	for contract_path in _BOOT_FAIL_CONTRACT_PATHS:
		var label_path: String = str(contract_path.get("label", ""))
		var fallback_path: String = str(contract_path.get("fallback", ""))
		if label_path == "":
			continue
		var has_primary: bool = has_node(label_path)
		var has_fallback: bool = fallback_path != "" and has_node(fallback_path)
		if not has_primary and not has_fallback:
			missing.append(label_path)
	if missing.is_empty():
		return true
	_show_boot_fail(missing)
	return false

func _show_boot_fail(missing: Array[String]) -> void:
	if run_safe_margin != null:
		run_safe_margin.visible = false
	if modal_dimmer != null:
		modal_dimmer.visible = false
	for path: String in _PHASE_CONTAINER_PATHS:
		var phase_node: Control = get_node_or_null(path) as Control
		if phase_node != null:
			phase_node.visible = false
	if boot_fail_body != null:
		boot_fail_body.text = "%s\n%s\n- %s\n\n%s" % [
			tr("Interfaccia non inizializzata."),
			tr("Elementi mancanti:"),
			"\n- ".join(missing),
			tr("Torna al menu e riavvia."),
		]
	if boot_fail_overlay != null:
		boot_fail_overlay.visible = true
	push_error("UI BOOT FAIL: missing=%s" % ", ".join(missing))

func _on_boot_fail_back_to_menu() -> void:
	_play_sfx(&"button_click")
	_emit_game_event_signal_if_available(&"request_show_main_menu")

func _wire_intro_phase_buttons() -> void:
	if intro_select_win_button != null:
		var win_callable: Callable = Callable(self, "_on_bet_win_pressed")
		if not intro_select_win_button.pressed.is_connected(win_callable):
			intro_select_win_button.pressed.connect(win_callable)
		_wire_sign_preview(intro_select_win_button)
	if intro_select_fast_button != null:
		var fast_callable: Callable = Callable(self, "_on_bet_fast_pressed")
		if not intro_select_fast_button.pressed.is_connected(fast_callable):
			intro_select_fast_button.pressed.connect(fast_callable)
		_wire_sign_preview(intro_select_fast_button)

func _show_scar_popup(scar: Dictionary) -> void:
	if scar_popup == null:
		return
	var scar_name: String = tr(str(scar.get("name", "")))
	if scar_name == "":
		scar_name = str(scar.get("id", "Scar"))
	var effect_text: String = str(scar.get("effect_text", ""))
	if effect_text == "":
		effect_text = str(scar.get("effect", ""))
	var text_lines: Array[String] = ["[b]%s[/b]" % scar_name]
	if effect_text != "":
		text_lines.append(tr("[b]Effetto:[/b] %s") % tr(effect_text))
	scar_popup.text = "\n".join(text_lines)
	if scar_popup_panel == null:
		return
	if _scar_popup_tween != null and _scar_popup_tween.is_valid():
		_scar_popup_tween.kill()
	scar_popup_panel.visible = true
	scar_popup_panel.scale = Vector2.ONE
	scar_popup_panel.modulate.a = 1.0 if _is_reduced_motion() else 0.0
	_scar_popup_tween = create_tween()
	if not _is_reduced_motion():
		_scar_popup_tween.tween_property(scar_popup_panel, "modulate:a", 1.0, 0.15)
	_scar_popup_tween.tween_interval(3.5)
	if not _is_reduced_motion():
		_scar_popup_tween.tween_property(scar_popup_panel, "modulate:a", 0.0, 0.25)
	_scar_popup_tween.tween_callback(_hide_scar_popup)

func _hide_scar_popup() -> void:
	if scar_popup_panel != null:
		scar_popup_panel.visible = false

func _should_show_arena_resolution_overlay() -> bool:
	if arena_resolution_label == null:
		return false
	if _run_manager_port == null:
		return false
	return _run_manager_port.is_visual_only()

func _show_arena_resolution_overlay() -> void:
	if arena_resolution_label == null:
		return
	if resolve_ritual_modal != null and resolve_ritual_modal.visible:
		return
	arena_resolution_label.visible = true
	if arena_resolution_panel != null:
		arena_resolution_panel.visible = true
	if _is_reduced_motion():
		arena_resolution_label.modulate.a = 1.0
		return
	arena_resolution_label.modulate.a = 0.0
	if _arena_resolution_tween != null and _arena_resolution_tween.is_valid():
		_arena_resolution_tween.kill()
	_arena_resolution_tween = create_tween()
	_arena_resolution_tween.set_trans(Tween.TRANS_QUAD)
	_arena_resolution_tween.set_ease(Tween.EASE_OUT)
	_arena_resolution_tween.tween_property(arena_resolution_label, "modulate:a", 1.0, 0.18)
	_arena_resolution_tween.tween_interval(0.7)
	_arena_resolution_tween.set_ease(Tween.EASE_IN)
	_arena_resolution_tween.tween_property(arena_resolution_label, "modulate:a", 0.0, 0.25)
	_arena_resolution_tween.tween_callback(Callable(self, "_hide_arena_resolution_overlay"))

func _hide_arena_resolution_overlay() -> void:
	if arena_resolution_label != null:
		arena_resolution_label.visible = false
	if arena_resolution_panel != null:
		arena_resolution_panel.visible = false

func _build_resolution_body(primary_text: String) -> String:
	var body: String = primary_text.strip_edges()
	var context_line: String = tr(_pending_resolution_context_line.strip_edges())
	if context_line == "":
		return body
	if body == "" or body == context_line:
		return context_line
	return "%s\n%s" % [context_line, body]

func _set_resolve_ritual_body(primary_text: String) -> void:
	if resolve_ritual_subtitle == null:
		return
	resolve_ritual_subtitle.text = _build_resolution_body(primary_text)
	_force_label_readable(resolve_ritual_subtitle)

func _force_label_readable(label: Label) -> void:
	if label == null:
		return
	label.visible = true
	label.modulate.a = 1.0
	label.clip_text = false
	label.set_anchors_preset(Control.PRESET_FULL_RECT)
	label.offset_left = 0.0
	label.offset_top = 0.0
	label.offset_right = 0.0
	label.offset_bottom = 0.0
	label.custom_minimum_size = Vector2(0.0, 72.0)
	var parent_canvas := label.get_parent() as CanvasItem
	if parent_canvas != null:
		parent_canvas.visible = true
		parent_canvas.modulate.a = 1.0
	if audience_context_label != null:
		audience_context_label.visible = false
	if audience_context_panel != null:
		audience_context_panel.visible = false
	_hide_arena_resolution_overlay()

func show_countdown(seconds: int = 3) -> void:
	if countdown_label == null:
		return
	countdown_label.visible = true
	if countdown_panel != null:
		countdown_panel.visible = true
	for i in range(seconds, 0, -1):
		countdown_label.text = str(i)
		await get_tree().create_timer(1.0).timeout
	countdown_label.text = "GO"
	await get_tree().create_timer(0.5).timeout
	countdown_label.visible = false
	if countdown_panel != null:
		countdown_panel.visible = false

# FLOW: MainMenu -> GameEvents.request_new_run -> RunManager.start_new_run -> UI updates
# Preconditions: RunManager emitted GameEvents.run_started; UI nodes are initialized.
# Postconditions: HUD/modals reset and visible state reflects a fresh run.
func _install_arena_presence() -> void:
	for path: String in ["UI_RunRoot/Phase_RESOLUTION/ResolveBackdrop", "UI_RunRoot/Phase_MID_CHOICE/MidChoiceBackdrop"]:
		var backdrop: Control = get_node(path)
		if backdrop is TextureRect and backdrop.texture == PixelRitualStage.ARENA:
			continue # This arena already contains the pixel-art crowd and judges.
		var presence := ArenaPresence.new()
		presence.name = "ArenaPresence"
		presence.draw_background = false
		presence.staging = &"crowd" if path.contains("MID_CHOICE") else &"arena"
		backdrop.add_child(presence)
		presence.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

func _apply_campaign_environment() -> void:
	var presentation: Dictionary = _run_manager_port.get_registry_presentation()
	var fade: float = float(presentation.get("material_fade", 0.0))
	RitualEnvironment.apply_scene(get_parent(), fade)
	for presence: Node in get_tree().get_nodes_in_group("arena_presence"):
		presence.call("present_environment", fade)

func _on_run_started() -> void:
	_set_crowd_favor_visible(false)
	_apply_campaign_environment()
	_reset_pact_tablet_state()
	_reset_gesture_choice_state()
	_reset_final_dossier_route_interaction()
	_refresh_runtime_group_cache(false)
	if escalation_row != null:
		escalation_row.visible = true
	if escalation_bar != null:
		escalation_bar.visible = true
	_escalation_level = 0
	_update_escalation_bar()
	set_active_bet_text(tr("Nessuna scommessa attiva"))
	_set_bet_modal(false)
	_reset_bet_confirmation()
	# IMPORTANT: if the player picked FAST, we must keep the FAST timer state into the round.
	# countdown_requested will drive the actual seconds during the round.
	if not _fast_countdown_active:
		_reset_fast_countdown()
	else:
		if fast_countdown_label != null:
			fast_countdown_label.visible = true
			if fast_countdown_panel != null:
				fast_countdown_panel.visible = true
			fast_countdown_label.text = "FAST: %ds" % FAST_SELECTION_SECONDS
			fast_countdown_label.modulate.a = 1.0
	_set_push_luck_modal(false)
	_pending_bets = []
	_last_ritual_outcome_snapshot = {}
	_set_game_over_modal(false)
	_last_register_message = ""
	_last_register_message_key = ""
	_last_register_final = false
	_last_register_ending_key = ""
	_last_ending_icon_path = ""
	_last_next_bet_enabled = false
	if next_bet_button != null:
		next_bet_button.visible = false
		next_bet_button.disabled = true
	_last_finale_title = tr("PERCORSO FALLITO")
	_last_finale_title_key = "PERCORSO FALLITO"
	_last_finale_text = ""
	_last_final_report = {}
	_last_finale_scars = []
	_last_finale_ending_id = ""
	_last_finale_seed = 0
	_last_finale_stats = {}
	_last_finale_hint = ""
	_last_verdict_pacts = []
	_last_verdict_condanne = []
	_last_verdict_crowd_line = ""
	_last_verdict_crowd_line_key = ""
	_last_gesta = {}
	_last_verdict_outcome = &"LOSS"
	_special_arena_payload = {}
	if special_arena_label != null:
		special_arena_label.visible = false
	if condanna_focus_label != null:
		condanna_focus_label.visible = false
	_refresh_game_over_scars()
	_refresh_game_over_meta()
	if not _fast_countdown_active:
		_reset_fast_countdown()
	_refresh_modal_dimmer()
	_hide_scars_detail()
	if controls_hint_panel != null:
		controls_hint_panel.visible = _controls_first_run_active and (not _has_seen_controls)

func _on_sentence_banner_requested(payload: Dictionary) -> void:
	if sentence_banner == null:
		return
	if sentence_title_label == null or sentence_rule_label == null or sentence_doom_label == null:
		return
	var title: String = str(payload.get("sentence_title", "SENTENZA"))
	var rule: String = str(payload.get("sentence_rule", "VINCI"))
	var doom: String = str(payload.get("sentence_doom", ""))
	sentence_title_label.text = title
	sentence_rule_label.text = rule
	sentence_doom_label.text = doom
	sentence_banner.visible = true
	_sentence_banner_sequence_id += 1
	var sequence_id: int = _sentence_banner_sequence_id
	await get_tree().create_timer(SENTENCE_BANNER_SECONDS).timeout
	if sequence_id != _sentence_banner_sequence_id:
		return
	if sentence_banner != null:
		sentence_banner.visible = false

func _on_audience_context_line_emitted(text: String) -> void:
	if audience_context_label == null:
		return
	_pending_resolution_context_line = text.strip_edges()
	var localized_text: String = tr(_pending_resolution_context_line)
	if resolve_ritual_modal != null and resolve_ritual_modal.visible:
		_set_resolve_ritual_body(_resolve_ritual_base_body)
		return
	audience_context_label.text = localized_text
	audience_context_label.visible = localized_text != ""
	if audience_context_panel != null:
		audience_context_panel.visible = localized_text != ""

func _clear_audience_context_overlay() -> void:
	_pending_resolution_context_line = ""
	if audience_context_label != null:
		audience_context_label.text = ""
		audience_context_label.visible = false
	if audience_context_panel != null:
		audience_context_panel.visible = false



func _on_register_annotation(payload: Dictionary) -> void:
	if register_blocker == null or register_annotation_label == null:
		return
	var text: String = tr(str(payload.get("text", "")).strip_edges())
	if text == "":
		return
	var duration: float = float(payload.get("duration", REGISTER_ANNOTATION_FALLBACK_SECONDS))
	if duration <= 0.0:
		duration = REGISTER_ANNOTATION_FALLBACK_SECONDS
	register_annotation_label.text = text
	register_blocker.visible = true
	register_blocker.modulate.a = 0.0
	if _register_annotation_tween != null and _register_annotation_tween.is_valid():
		_register_annotation_tween.kill()
	_register_annotation_tween = create_tween()
	_register_annotation_tween.set_trans(Tween.TRANS_QUAD)
	_register_annotation_tween.set_ease(Tween.EASE_OUT)
	_register_annotation_tween.tween_property(register_blocker, "modulate:a", 1.0, 0.12)
	_register_annotation_tween.tween_interval(duration)
	_register_annotation_tween.set_ease(Tween.EASE_IN)
	_register_annotation_tween.tween_property(register_blocker, "modulate:a", 0.0, 0.2)
	_register_annotation_tween.tween_callback(Callable(self, "_hide_register_annotation"))

func _hide_register_annotation() -> void:
	if register_blocker != null:
		register_blocker.visible = false

func _on_micro_interpretive_quick_cut_requested(payload: Dictionary) -> void:
	if quick_cut_blocker == null or quick_cut_shade == null or quick_cut_label == null or quick_cut_label_panel == null:
		return
	if _quick_cut_tween != null and _quick_cut_tween.is_valid():
		_quick_cut_tween.kill()
	var duration: float = clampf(float(payload.get("duration", 1.0)), 0.8, QUICK_CUT_MAX_SECONDS)
	var show_text: bool = bool(payload.get("show_text", true))
	quick_cut_blocker.visible = true
	quick_cut_blocker.mouse_filter = Control.MOUSE_FILTER_STOP
	var desaturation: float = clampf(float(payload.get("desaturation", 0.75)), 0.70, 0.85)
	var luminance_dim: float = clampf(float(payload.get("luminance_dim", 0.10)), 0.0, 0.15)
	var base: float = clampf(1.0 - luminance_dim, 0.0, 1.0)
	var neutral: float = clampf(base * (1.0 - desaturation) + 0.5 * desaturation, 0.0, 1.0)
	quick_cut_shade.color = Color(neutral, neutral, neutral, desaturation)
	quick_cut_label.visible = show_text
	quick_cut_label_panel.visible = show_text
	if show_text:
		var text: String = tr(str(payload.get("text", "")).strip_edges())
		if text.length() > 60:
			text = text.substr(0, 60)
		quick_cut_label.text = text
		quick_cut_label.modulate = Color(1.0, 1.0, 1.0, 1.0)
		quick_cut_label.position = Vector2.ZERO
		quick_cut_label_panel.add_theme_constant_override("separation", 0)
		_apply_quick_cut_glitch(str(payload.get("glitch", "")))
	await get_tree().create_timer(duration).timeout
	if quick_cut_blocker != null:
		quick_cut_blocker.visible = false
		quick_cut_blocker.mouse_filter = Control.MOUSE_FILTER_IGNORE

func _apply_quick_cut_glitch(glitch: String) -> void:
	if quick_cut_label == null:
		return
	match glitch:
		"text_shift":
			quick_cut_label.position = Vector2(1.0, 0.0)
			await get_tree().process_frame
			if quick_cut_label != null:
				quick_cut_label.position = Vector2.ZERO
		"char_offset":
			quick_cut_label.position = Vector2(0.0, -1.0)
			await get_tree().process_frame
			if quick_cut_label != null:
				quick_cut_label.position = Vector2.ZERO
		"opacity_jitter":
			quick_cut_label.modulate.a = 0.95
			await get_tree().create_timer(0.08).timeout
			if quick_cut_label != null:
				quick_cut_label.modulate.a = 1.0
		"kerning_compress":
			if quick_cut_label_panel != null:
				quick_cut_label_panel.add_theme_constant_override("separation", -1)
			await get_tree().process_frame
			if quick_cut_label_panel != null:
				quick_cut_label_panel.add_theme_constant_override("separation", 0)
		_:
			return

func _on_run_finale_selected(payload: Dictionary) -> void:
	if payload.has("title"):
		_last_finale_title_key = str(payload["title"])
	else:
		_last_finale_title_key = "PERCORSO FALLITO"
	_last_finale_title = tr(_last_finale_title_key)
	_last_final_report = (payload.get("final_report", {}) as Dictionary).duplicate(true)
	if payload.has("text"):
		_last_finale_text = _localize_final_report(_last_final_report, str(payload["text"]))
	else:
		_last_finale_text = ""
	if payload.has("scars"):
		_last_finale_scars = (payload["scars"] as Array).duplicate(true)
	else:
		_last_finale_scars = []
	if payload.has("ending_id"):
		_last_finale_ending_id = str(payload["ending_id"])
	else:
		_last_finale_ending_id = ""
	if payload.has("seed"):
		_last_finale_seed = int(payload["seed"])
	else:
		_last_finale_seed = 0
	if payload.has("stats"):
		_last_finale_stats = payload["stats"] as Dictionary
	else:
		_last_finale_stats = {}
	var finale_meta: Dictionary = payload.get("meta", {}) as Dictionary
	_last_finale_glory = int(payload.get("glory", 0))
	_last_register_message_key = str(finale_meta.get("register_message", ""))
	_last_register_message = tr(_last_register_message_key)
	_last_register_final = bool(finale_meta.get("register_final", false))
	_last_register_ending_key = str(finale_meta.get("register_ending_key", ""))
	if _last_register_final:
		var ending_ui_data: Dictionary = ENDING_UI_MAP.get(_last_register_ending_key, {}) as Dictionary
		_last_finale_title_key = str(ending_ui_data.get("title", "FASCICOLO CHIUSO"))
		_last_finale_title = tr(_last_finale_title_key)
		_last_ending_icon_path = str(ending_ui_data.get("icon", ENDING_ICON_FALLBACK_PATH))
	else:
		_last_finale_title_key = "AGGIORNAMENTO DEL REGISTRO"
		_last_finale_title = tr(_last_finale_title_key)
		_last_ending_icon_path = ""
	_last_next_bet_enabled = bool(finale_meta.get("next_bet_enabled", false))
	if next_bet_button != null:
		next_bet_button.visible = _last_next_bet_enabled
		next_bet_button.disabled = not _last_next_bet_enabled
		next_bet_button.text = tr("PROSSIMA SCOMMESSA")
	var pacts_payload: Array = []
	if payload.has("pacts_signed"):
		pacts_payload = payload.get("pacts_signed", []) as Array
	elif payload.has("pacts"):
		pacts_payload = payload.get("pacts", []) as Array
	_last_verdict_pacts = _coerce_string_list(pacts_payload)
	var condanne_payload: Array = payload.get("condanne_this_run", []) as Array
	_last_verdict_condanne = _coerce_string_list(condanne_payload)
	_last_verdict_crowd_line_key = str(payload.get("last_crowd_line", ""))
	_last_verdict_crowd_line = tr(_last_verdict_crowd_line_key)
	_last_gesta = (payload.get("gesta", {}) as Dictionary).duplicate(true)
	var outcome_value: Variant = payload.get("outcome", &"LOSS")
	_last_verdict_outcome = StringName(str(outcome_value))
	var summary: Dictionary = _build_verdict_summary(payload, pacts_payload, condanne_payload)
	_last_verdict_sentence = VerdictLinesScript.pick_sentence(summary)
	_last_verdict_charge = VerdictLinesScript.pick_charge(summary)
	_refresh_game_over_scars()
	_refresh_game_over_meta()
	_set_final_dossier_state(FINAL_DOSSIER_STATE_OPEN)
	_reset_final_dossier_route_interaction()
	_refresh_verdict_panel()

func _on_run_failed() -> void:
	_reset_pact_tablet_state()
	_reset_gesture_choice_state()
	_set_bet_modal(false)
	if escalation_row != null:
		escalation_row.visible = false
	if escalation_bar != null:
		escalation_bar.visible = false
	if special_arena_label != null:
		special_arena_label.visible = false
	if condanna_focus_label != null:
		condanna_focus_label.visible = false
	_reset_fast_countdown()
	_set_push_luck_modal(false)
	_set_game_over_modal(true)
	_set_verdict_mode(true)
	if next_bet_button != null:
		next_bet_button.visible = _last_next_bet_enabled
		next_bet_button.disabled = not _last_next_bet_enabled
	if restart_button != null:
		restart_button.text = tr("NUOVO PERCORSO")
	if quit_button != null:
		quit_button.text = tr("TORNA AL MENU")
	_last_finale_hint = ""
	if _last_register_final and _last_register_message == "":
		_last_register_message_key = "fascicolo registrato"
		_last_register_message = fmt_system_state(tr(_last_register_message_key))
	_refresh_game_over_scars()
	_refresh_game_over_meta()
	_refresh_verdict_panel()
	await _play_verdict_reveal_sequence()
	_reset_fast_countdown()
	_refresh_end_run_button_visuals()
	_refresh_modal_dimmer()
	_hide_scars_detail()
	if controls_hint_panel != null and _has_seen_controls:
		controls_hint_panel.visible = false

func _on_run_ended(_reason: String, _summary: Dictionary) -> void:
	_set_crowd_favor_visible(false)
	_set_bando_visible(false)
	if _reason == "REGISTRY_SILENCE" or _reason == "REGISTRY_ABSENCE":
		_set_game_over_modal(false)
		return
	if game_over_modal == null:
		return
	if game_over_modal.visible:
		return
	_set_game_over_modal(true)
	_refresh_modal_dimmer()

func _coerce_string_list(values: Array) -> Array[String]:
	var result: Array[String] = []
	for value in values:
		var text: String = str(value).strip_edges()
		if text != "":
			result.append(text)
	return result

func _localize_final_report(report: Dictionary, fallback_text: String = "") -> String:
	if report.is_empty():
		return tr(fallback_text)
	var opening: String = tr(str(report.get("opening", "")))
	var fracture: String = tr(str(report.get("fracture", "")))
	var final_state: String = tr(str(report.get("final_state", "")))
	var pattern_lines: PackedStringArray = []
	for pattern_value: Variant in report.get("patterns", []) as Array:
		pattern_lines.append(tr(str(pattern_value)))
	var sections: PackedStringArray = []
	sections.append("%s\n%s" % [tr("I. APERTURA - CONSTATAZIONE"), opening])
	sections.append("%s\n- %s" % [tr("II. CORPO - LETTURA DEI PATTERN"), "\n- ".join(pattern_lines)])
	if fracture != "":
		sections.append("%s\n%s" % [tr("III. FRATTURA"), fracture])
	sections.append(tr("Stato finale: %s.") % final_state)
	return "\n\n".join(sections)

func _format_verdict_list(values: Array[String]) -> String:
	if values.is_empty():
		return "-"
	var lines: PackedStringArray = []
	var visible_count: int = mini(values.size(), 2)
	for index: int in range(visible_count):
		lines.append("- %s" % values[index])
	if values.size() > visible_count:
		lines.append(tr("+%d altre") % (values.size() - visible_count))
	return "\n".join(lines)

func _format_verdict_pacts_list(values: Array[String]) -> String:
	# The player reads the promises they signed, not a count of conditions.
	if values.is_empty():
		return tr("Nessun patto firmato.")
	var titles: Array[String] = []
	for value: String in values:
		titles.append(tr(BetCatalog.get_level3_display_title(StringName(value))))
	return _format_verdict_list(titles)

func _build_smart_register_summary() -> String:
	var pact_count: int = _last_verdict_pacts.size()
	var condanna_count: int = _last_verdict_condanne.size()
	var pressure_peak: int = _resolve_final_pressure_max()
	var outcome_line: String = tr("Il Registro conserva la traccia del percorso.")
	if _last_register_final:
		outcome_line = tr("Il Registro chiude il fascicolo e classifica l'esito.")
	elif _last_verdict_outcome == &"CASHOUT":
		outcome_line = tr("Posta incassata. Il percorso è chiuso.")
	elif _last_verdict_outcome == &"WIN":
		outcome_line = tr("Il patto regge: il percorso può proseguire.")
	else:
		outcome_line = tr("Condanna iscritta. I segni restano nel fascicolo.")
	# What the player wants from a dossier: what was earned, what was paid,
	# how close the crowd came. Archive unlocks stay in their own column.
	var stakes: Array[String] = [
		tr("Gloria del percorso: %d") % maxi(_last_finale_glory, 0),
		tr("Segni: %d") % _last_finale_scars.size(),
		tr("Pressione massima: %d/%d") % [pressure_peak, _get_pressure_max(_escalation_max)],
	]
	var bando_line: String = _dossier_bando_line()
	if bando_line == "":
		return "%s\n%s" % [outcome_line, "  ·  ".join(stakes)]
	return "%s\n%s\n%s" % [outcome_line, "  ·  ".join(stakes), bando_line]

func _dossier_bando_line() -> String:
	# The dossier closes on what comes next: the bando's outcome and the next quota.
	var status: String = str(_bando_view.get("status", ""))
	if status == "":
		return ""
	if bool(_bando_view.get("last", false)):
		# No bando follows the last one: only its outcome.
		return tr("Ultimo bando chiuso: Lauro ne fa l'ultima strofa.") if status == "closed" else tr("Ultimo bando mancato: Lauro lo canta lo stesso.")
	var parts: Array[String] = []
	if status == "closed":
		parts.append(tr("Bando chiuso: gradino %d di %d.") % [int(_bando_view.get("step", 0)), int(_bando_view.get("steps", 0))])
	else:
		parts.append(tr("Bando mancato: %d Gloria entro l'arena %d.") % [int(_bando_view.get("quota", 0)), int(_bando_view.get("deadline", 0))])
	if not bool(_bando_view.get("ladder_complete", false)):
		parts.append(tr("Prossimo bando: %d Gloria entro l'arena %d.") % [int(_bando_view.get("next_quota", 0)), int(_bando_view.get("next_deadline", 0))])
		var tale: String = str(_bando_view.get("prize_tale", ""))
		if tale != "":
			parts.append(tr("In palio il racconto «%s».") % tr(tale))
	return " ".join(parts)

func _format_gesta() -> String:
	# Body: the three verses Lauro sings. Note: his highest gesta, with units.
	if _last_gesta.is_empty():
		return ""
	var verses: Array[String] = []
	for line_value: Variant in _last_gesta.get("lines", []) as Array:
		var line: Dictionary = line_value as Dictionary
		var verse: String = tr(str(line.get("key", "")))
		var value: int = int(line.get("value", -1))
		if value >= 0 and verse.contains("%d"):
			verse = verse % value
		verses.append(verse)
	# One sung line across the dossier: the strophe reads as a verse, not a list.
	var text: String = " ".join(verses)
	var best_glory: int = int(_last_gesta.get("best_glory", 0))
	if best_glory <= 0:
		return text
	var arenas: int = int(_last_gesta.get("best_arenas", 0))
	var note: String = ""
	if bool(_last_gesta.get("new_best", false)):
		note = tr("Nuova gesta più alta: %d Gloria in un'arena.") % best_glory if arenas <= 1 else tr("Nuova gesta più alta: %d Gloria in %d arene.") % [best_glory, arenas]
	else:
		note = tr("Gesta più alta: %d Gloria in un'arena.") % best_glory if arenas <= 1 else tr("Gesta più alta: %d Gloria in %d arene.") % [best_glory, arenas]
	return "%s\n%s" % [text, note]

func _resolve_condanna_titles(values: Array[String]) -> Array[String]:
	if values.is_empty():
		return []
	var entries: Array[CondannaData] = CondannaDataScript.defaults()
	var titles_by_id: Dictionary = {}
	for entry in entries:
		titles_by_id[str(entry.id)] = entry.title
	var result: Array[String] = []
	for value in values:
		var key: String = value
		var title: String = str(titles_by_id.get(key, ""))
		if title == "":
			title = value
		result.append(tr(title))
	return result

func _refresh_verdict_panel() -> void:
	if _last_finale_title_key != "":
		_last_finale_title = tr(_last_finale_title_key)
	if not _last_final_report.is_empty():
		_last_finale_text = _localize_final_report(_last_final_report, _last_finale_text)
	if _last_register_message_key != "":
		_last_register_message = tr(_last_register_message_key)
	if _last_verdict_crowd_line_key != "":
		_last_verdict_crowd_line = tr(_last_verdict_crowd_line_key)
	if restart_button != null:
		restart_button.text = tr("NUOVO PERCORSO")
	if next_bet_button != null:
		next_bet_button.text = tr("PROSSIMA SCOMMESSA")
	if quit_button != null:
		quit_button.text = tr("TORNA AL MENU")
	var pacts_title := get_node_or_null("UI_RunRoot/Phase_END_RUN/Panel_END_RUN/Box_END_RUN/Box_END_RUN_DETAILS/Box_END_RUN_PACTS/Lbl_END_RUN_PACTS_TITLEPanel/Lbl_END_RUN_PACTS_TITLE") as Label
	if pacts_title != null:
		pacts_title.text = tr("PATTI FIRMATI")
	var condanne_title := get_node_or_null("UI_RunRoot/Phase_END_RUN/Panel_END_RUN/Box_END_RUN/Box_END_RUN_DETAILS/Box_END_RUN_CONDANNE/Lbl_END_RUN_CONDANNE_TITLEPanel/Lbl_END_RUN_CONDANNE_TITLE") as Label
	if condanne_title != null:
		condanne_title.text = tr("NUOVE VOCI D'ARCHIVIO")
	var crowd_title := get_node_or_null("UI_RunRoot/Phase_END_RUN/Panel_END_RUN/Box_END_RUN/Box_END_RUN_DETAILS/Box_END_RUN_CROWD/Lbl_END_RUN_CROWD_TITLEPanel/Lbl_END_RUN_CROWD_TITLE") as Label
	if crowd_title != null:
		if _last_gesta.is_empty():
			crowd_title.text = tr("ULTIMA VOCE")
		else:
			crowd_title.text = tr("L'ULTIMA STROFA") if bool(_last_gesta.get("last", false)) else tr("LA GESTA DI LAURO")
	if verdict_header != null:
		var title_text: String = _last_finale_title.strip_edges()
		if title_text == "":
			title_text = tr("AGGIORNAMENTO DEL REGISTRO")
		verdict_header.text = title_text
	if verdict_outcome != null:
		if _last_register_final:
			verdict_outcome.text = tr("Protocollo di classificazione completato.")
		elif _last_verdict_outcome == &"CASHOUT":
			verdict_outcome.text = tr("%d Gloria incassate") % maxi(_last_finale_glory, 0)
		elif _last_verdict_outcome == &"WIN":
			verdict_outcome.text = tr("Arena superata.")
		else:
			verdict_outcome.text = tr("Condanna registrata.")
	if verdict_icon != null:
		verdict_icon.texture = null
		verdict_icon.hide()
	if verdict_sentence_label != null:
		verdict_sentence_label.text = _build_smart_register_summary()
	if verdict_charge_label != null:
		var status_text: String = tr("Le nuove voci sono consultabili nell’Archivio.")
		if _last_next_bet_enabled:
			status_text = tr("Il Registro resta aperto. Puoi proseguire o tornare al menu.")
		verdict_charge_label.text = status_text
	if ending_text != null:
		_refresh_ending_text()
		if ending_text.text.strip_edges() == "":
			ending_text.text = tr("[center][i]Sigillo del Registro - la folla arretra, il verbale resta.[/i][/center]")
	if verdict_pacts_text != null:
		var pacts_text: String = _format_verdict_pacts_list(_last_verdict_pacts).strip_edges()
		verdict_pacts_text.text = pacts_text
		var pacts_panel := verdict_pacts_text.get_parent() as CanvasItem
		if pacts_panel != null:
			pacts_panel.visible = true
			var pacts_title_panel := pacts_panel.get_parent().get_node_or_null("Lbl_END_RUN_PACTS_TITLEPanel") as CanvasItem
			if pacts_title_panel != null:
				pacts_title_panel.visible = true
	if verdict_condanne_text != null:
		var condanne_titles: Array[String] = _resolve_condanna_titles(_last_verdict_condanne)
		var condanne_text: String = _format_verdict_list(condanne_titles).strip_edges()
		verdict_condanne_text.text = condanne_text
		var condanne_panel := verdict_condanne_text.get_parent() as CanvasItem
		if condanne_panel != null:
			condanne_panel.visible = true
			var condanne_title_panel := condanne_panel.get_parent().get_node_or_null("Lbl_END_RUN_CONDANNE_TITLEPanel") as CanvasItem
			if condanne_title_panel != null:
				condanne_title_panel.visible = true
	var crowd_line: String = _format_gesta()
	if crowd_line == "":
		crowd_line = _last_verdict_crowd_line.strip_edges()
	if verdict_crowd_section != null:
		verdict_crowd_section.visible = true
	if verdict_crowd_text != null:
		verdict_crowd_text.text = crowd_line if crowd_line != "" else "-"
	if verdict_sections != null:
		verdict_sections.visible = true
	if game_over_scroll != null:
		game_over_scroll.visible = false
	if ending_text != null:
		ending_text.visible = false
	_apply_final_dossier_palette()

func _set_verdict_canvas_alpha(alpha: float) -> void:
	var targets: Array[CanvasItem] = []
	if verdict_header != null:
		targets.append(verdict_header)
	if verdict_outcome != null:
		targets.append(verdict_outcome)
	if verdict_icon != null and verdict_icon.visible:
		targets.append(verdict_icon)
	if verdict_sentence_label != null:
		targets.append(verdict_sentence_label)
	if verdict_charge_label != null:
		targets.append(verdict_charge_label)
	if verdict_sections != null:
		targets.append(verdict_sections)
	if verdict_crowd_section != null and verdict_crowd_section.visible:
		targets.append(verdict_crowd_section)
	if ending_text != null:
		targets.append(ending_text)
	for node in targets:
		node.modulate.a = alpha

func _reveal_verdict_group(group: Array[CanvasItem], sequence_id: int) -> bool:
	var reveal_targets: Array[CanvasItem] = []
	for node in group:
		if node != null and node.visible:
			node.modulate.a = 0.0
			reveal_targets.append(node)
	if reveal_targets.is_empty():
		return sequence_id == _verdict_reveal_sequence_id
	if _is_reduced_motion():
		for node: CanvasItem in reveal_targets:
			node.modulate.a = 1.0
		return sequence_id == _verdict_reveal_sequence_id
	if _verdict_reveal_tween != null and _verdict_reveal_tween.is_valid():
		_verdict_reveal_tween.kill()
	_verdict_reveal_tween = create_tween()
	_verdict_reveal_tween.set_trans(Tween.TRANS_SINE)
	_verdict_reveal_tween.set_ease(Tween.EASE_OUT)
	for node in reveal_targets:
		_verdict_reveal_tween.parallel().tween_property(node, "modulate:a", 1.0, VERDICT_REVEAL_STEP_SECONDS)
	await _verdict_reveal_tween.finished
	if sequence_id != _verdict_reveal_sequence_id:
		return false
	await get_tree().create_timer(VERDICT_REVEAL_HOLD_SECONDS).timeout
	return sequence_id == _verdict_reveal_sequence_id

func _play_verdict_reveal_sequence() -> void:
	_verdict_reveal_sequence_id += 1
	_set_verdict_canvas_alpha(1.0)
	_set_end_run_buttons_enabled(true)

func _wait_verdict_delay(seconds: float, sequence_id: int) -> bool:
	if seconds <= 0.0:
		return sequence_id == _verdict_reveal_sequence_id
	await get_tree().create_timer(seconds).timeout
	return sequence_id == _verdict_reveal_sequence_id

func _set_end_run_buttons_enabled(enabled: bool) -> void:
	if restart_button != null:
		restart_button.visible = true
		restart_button.disabled = not enabled
	if quit_button != null:
		quit_button.visible = true
		quit_button.disabled = not enabled
	if next_bet_button != null:
		next_bet_button.visible = _last_next_bet_enabled
		next_bet_button.disabled = (not enabled) or (not _last_next_bet_enabled)
	_refresh_end_run_button_visuals()

func _refresh_end_run_button_visuals() -> void:
	_apply_end_run_button_visual(restart_button, true)
	_apply_end_run_button_visual(quit_button, true)
	_apply_end_run_button_visual(next_bet_button, _last_next_bet_enabled)

func _apply_end_run_button_visual(button: Button, can_be_active: bool) -> void:
	if button == null:
		return
	var active: bool = button.visible and can_be_active and not button.disabled
	var selected: bool = bool(button.get_meta(FINAL_DOSSIER_ROUTE_SELECTED_META, false))
	button.scale = Vector2.ONE
	button.modulate = Color.WHITE
	button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND if active else Control.CURSOR_ARROW
	# Same printed action as the stake screen, compact for dossier routes.
	# Ink is the available continuation; paper subordinates utility on the page.
	var material: StringName = &"ink"
	if not selected and _final_dossier_state != FINAL_DOSSIER_STATE_CLOSED and (button == quit_button or (button == restart_button and _last_next_bet_enabled)):
		material = &"paper"
	ManifestoKit.apply_action(button, material, true, selected)

func _set_final_dossier_state(state: StringName) -> void:
	_final_dossier_state = state
	if game_over_panel == null:
		return
	var trace := game_over_panel.get_node_or_null("WaxSeal") as TextureRect
	if trace != null:
		trace.visible = state != FINAL_DOSSIER_STATE_OPEN
	var style: StyleBox = FINAL_DOSSIER_STYLE_OPEN
	match state:
		FINAL_DOSSIER_STATE_UPDATED:
			style = FINAL_DOSSIER_STYLE_UPDATED
		FINAL_DOSSIER_STATE_CLOSED:
			style = FINAL_DOSSIER_STYLE_CLOSED
		_:
			_final_dossier_state = FINAL_DOSSIER_STATE_OPEN
	game_over_panel.add_theme_stylebox_override("panel", style)
	_apply_final_dossier_palette()
	_refresh_end_run_button_visuals()

func _apply_final_dossier_palette() -> void:
	var closed: bool = _final_dossier_state == FINAL_DOSSIER_STATE_CLOSED
	var heading_color: Color = Palette.IVORY if closed else Palette.INK
	var body_color: Color = Palette.IVORY if closed else Palette.INK
	var detail_color: Color = Palette.MUTED if closed else Palette.INK
	for label: Label in [verdict_header, verdict_outcome, verdict_charge_label]:
		if label != null:
			label.add_theme_color_override("font_color", heading_color)
	if verdict_sentence_label != null:
		verdict_sentence_label.add_theme_color_override("font_color", body_color)
	for rich_label: RichTextLabel in [verdict_pacts_text, verdict_condanne_text]:
		if rich_label != null:
			rich_label.add_theme_color_override("default_color", detail_color)
	if verdict_crowd_text != null:
		verdict_crowd_text.add_theme_color_override("font_color", detail_color)
	for title_path: String in [
		"UI_RunRoot/Phase_END_RUN/Panel_END_RUN/Box_END_RUN/Box_END_RUN_DETAILS/Box_END_RUN_PACTS/Lbl_END_RUN_PACTS_TITLEPanel/Lbl_END_RUN_PACTS_TITLE",
		"UI_RunRoot/Phase_END_RUN/Panel_END_RUN/Box_END_RUN/Box_END_RUN_DETAILS/Box_END_RUN_CONDANNE/Lbl_END_RUN_CONDANNE_TITLEPanel/Lbl_END_RUN_CONDANNE_TITLE",
		"UI_RunRoot/Phase_END_RUN/Panel_END_RUN/Box_END_RUN/Box_END_RUN_DETAILS/Box_END_RUN_CROWD/Lbl_END_RUN_CROWD_TITLEPanel/Lbl_END_RUN_CROWD_TITLE",
	]:
		var title_label := get_node_or_null(title_path) as Label
		if title_label != null:
			title_label.add_theme_color_override("font_color", heading_color)

func _apply_final_dossier_meta_state(sequence_id: int) -> void:
	if sequence_id != _final_dossier_request_sequence_id or game_over_modal == null or not game_over_modal.visible:
		return
	if _last_register_final:
		_set_final_dossier_state(FINAL_DOSSIER_STATE_CLOSED)
		_play_sfx(&"registry_dossier_close")
	else:
		_set_final_dossier_state(FINAL_DOSSIER_STATE_UPDATED)
		_play_sfx(&"registry_dossier_update")

func _reset_final_dossier_route_interaction(restore_buttons: bool = true) -> void:
	_final_dossier_request_sequence_id += 1
	_final_dossier_route_locked = false
	for button: Button in [restart_button, next_bet_button, quit_button]:
		if button != null:
			button.set_meta(FINAL_DOSSIER_ROUTE_SELECTED_META, false)
	if restore_buttons:
		_set_end_run_buttons_enabled(true)
	else:
		_set_end_run_buttons_enabled(false)

func _select_final_dossier_route(button: Button) -> void:
	for route_button: Button in [restart_button, next_bet_button, quit_button]:
		if route_button != null:
			route_button.set_meta(FINAL_DOSSIER_ROUTE_SELECTED_META, route_button == button)
	_refresh_end_run_button_visuals()

func _on_final_dossier_watchdog(sequence_id: int) -> void:
	if sequence_id != _final_dossier_request_sequence_id:
		return
	_reset_final_dossier_route_interaction()

func _activate_final_dossier_route(button: Button, signal_name: StringName) -> void:
	if _final_dossier_route_locked or button == null or button.disabled or not button.visible:
		return
	_select_final_dossier_route(button)
	_final_dossier_route_locked = true
	_set_end_run_buttons_enabled(false)
	_play_sfx(&"registry_dossier_route")
	if not _emit_game_event_signal_if_available(signal_name):
		_reset_final_dossier_route_interaction()
		return
	_final_dossier_request_sequence_id += 1
	var sequence_id: int = _final_dossier_request_sequence_id
	get_tree().create_timer(FINAL_DOSSIER_WATCHDOG_SECONDS).timeout.connect(
		Callable(self, "_on_final_dossier_watchdog").bind(sequence_id),
		CONNECT_ONE_SHOT
	)

func _set_verdict_mode(active: bool) -> void:
	if verdict_header != null:
		verdict_header.visible = active
	if verdict_outcome != null:
		verdict_outcome.visible = active
	if verdict_icon != null:
		verdict_icon.visible = active and verdict_icon.texture != null
	if verdict_sentence_label != null:
		verdict_sentence_label.visible = active
	if verdict_charge_label != null:
		verdict_charge_label.visible = active
	if verdict_sections != null:
		verdict_sections.visible = active
	if verdict_crowd_section != null and active:
		verdict_crowd_section.visible = not _last_gesta.is_empty() or _last_verdict_crowd_line.strip_edges() != ""
	if game_over_scroll != null:
		game_over_scroll.visible = false
	if ending_text != null:
		ending_text.visible = active

func _get_verdict_outcome_text(outcome: StringName) -> String:
	match outcome:
		&"CASHOUT":
			return fmt_system_state(tr("incasso accettato"))
		&"WIN":
			return fmt_system_state(tr("arena continuata"))
		_:
			return fmt_system_state(tr("percorso registrato"))

func _build_verdict_summary(payload: Dictionary, pacts_payload: Array, condanne_payload: Array) -> Dictionary:
	var stats_payload: Dictionary = payload.get("stats", {}) as Dictionary
	var max_escalation: int = int(stats_payload.get("max_escalation", payload.get("max_escalation", 0)))
	var refuse_cashout: int = int(stats_payload.get("refuse_cashout_count_this_run", payload.get("refuse_cashout_count_this_run", 0)))
	var seed_value: int = int(payload.get("seed", 0))
	var summary: Dictionary = {
		"outcome": str(payload.get("outcome", "LOSS")),
		"pacts_signed_count": pacts_payload.size(),
		"condanne_this_run_count": condanne_payload.size(),
		"max_escalation": max_escalation,
		"refuse_cashout_count": refuse_cashout,
		"lying_pact_present": _payload_has_lying_pact(pacts_payload),
		"seed": seed_value,
	}
	return summary

func _payload_has_lying_pact(pacts_payload: Array) -> bool:
	if pacts_payload.is_empty():
		return false
	if _run_manager_port == null:
		return false
	for pact in pacts_payload:
		var pact_key: StringName = StringName(str(pact))
		if _run_manager_port.has_lying_pact_reveal(pact_key):
			return true
	return false

func _on_escalation_changed(level: int, max_value: int) -> void:
	var previous_level: int = _escalation_level
	_escalation_level = level
	_escalation_max = max_value
	_update_escalation_bar()
	_pulse_pressure_indicator(previous_level, _escalation_level)

func _update_escalation_bar() -> void:
	var safe_max: int = _get_pressure_max(_escalation_max)
	var clamped_level: int = clampi(_escalation_level, 0, safe_max)
	if escalation_label != null:
		escalation_label.text = _format_pressure_label(clamped_level, safe_max)
	if pressure_state_label != null:
		pressure_state_label.text = _format_run_status_line(clamped_level)
	if escalation_bar != null:
		escalation_bar.max_value = float(safe_max)
		escalation_bar.value = float(clamped_level)
		_apply_pressure_bar_color(_get_pressure_color(clamped_level))
	if push_luck_panel != null:
		push_luck_panel.call("present_pressure", clamped_level)

func _format_run_status_line(pressure_level: int) -> String:
	# Under the balance row: the crowd's mood and the chain, in words.
	_refresh_balance_row(pressure_level)
	var parts: Array[String] = [_get_pressure_state_text(pressure_level)]
	if _run_manager_port != null and _run_manager_port.has_manager() and _run_manager_port.get_arena_index() > 0:
		var chain_multiplier: float = _run_manager_port.get_seal_chain_multiplier()
		if chain_multiplier > 1.0:
			parts.append(tr("Catena %s") % _chain_multiplier_text(chain_multiplier))
	return "  ·  ".join(parts)

func _build_balance_row() -> void:
	# Marco, October 2026: the numbers a bet weighs stay visible in every phase,
	# always in the same order. The right column keeps the detail behind them.
	if balance_row != null or escalation_label == null:
		return
	var row_parent: Node = escalation_label.get_parent().get_parent()
	balance_row = HBoxContainer.new()
	balance_row.name = "BalanceRow"
	balance_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	balance_row.add_theme_constant_override("separation", 34)
	row_parent.add_child(balance_row)
	row_parent.move_child(balance_row, 0)
	for key: String in BALANCE_CELL_KEYS:
		var cell := Label.new()
		cell.name = "Balance_%s" % key
		cell.mouse_filter = Control.MOUSE_FILTER_STOP
		ManifestoKit.apply_body(cell)
		cell.add_theme_font_size_override("font_size", 16)
		balance_row.add_child(cell)
		_balance_cells[key] = cell
	# The pressure cell now carries "Pressione X/10"; the old caption line stays hidden.
	(escalation_label.get_parent() as CanvasItem).visible = false

func _refresh_balance_row(pressure_level: int) -> void:
	if balance_row == null:
		return
	var safe_max: int = _get_pressure_max(_escalation_max)
	var in_run: bool = _run_manager_port != null and _run_manager_port.has_manager()
	var arena_index: int = _run_manager_port.get_arena_index() if in_run else 0
	var stake: int = _run_manager_port.get_run_stake() if in_run else 0
	_set_balance_cell("posta", tr("In posta %d Gloria") % stake, tr("La Gloria in gioco. La quietanza la incassa; se il sigillo cede, si perde."), false, arena_index > 0)
	_set_balance_cell("pressure", tr("Pressione %d/%d") % [clampi(pressure_level, 0, safe_max), safe_max], tr("Quanto stringe la gradinata. Più è alta, più il sigillo rischia di cedere. Rilanci e sfide la alzano."), pressure_level >= 6)
	_set_balance_cell("favor", tr("Favore %+d") % _crowd_favor_value, "%s %s" % [tr("Quanto ti sostiene la gradinata."), tr(_crowd_favor_band_text(_crowd_favor_value))], _crowd_favor_value < 0)
	_set_balance_cell("scars", tr("Segni %d") % _scars_count, tr("I costi rimasti sul corpo. Pesano sui prossimi sigilli."), false)
	_set_balance_cell("ledger", tr("Conto %d Denari") % _ledger_denari, tr("Il conto con Vessa: si spende al banco. Sotto zero il banco chiude."), _ledger_denari < 0)
	var arena_text: String = ""
	if arena_index > 0:
		var arena_limit: int = _run_manager_port.get_arena_limit()
		arena_text = tr("Arena %d di %d") % [arena_index, arena_limit] if arena_limit > 0 else tr("Arena %d") % arena_index
	_set_balance_cell("arena", arena_text, "", false, arena_index > 0)

func _set_balance_cell(key: String, text: String, tooltip: String, warning: bool, shown: bool = true) -> void:
	var cell := _balance_cells.get(key) as Label
	if cell == null:
		return
	cell.text = text
	cell.tooltip_text = tooltip
	cell.visible = shown and text != ""
	# Warning values take the wax; the wording still carries the sign.
	cell.add_theme_color_override("font_color", Palette.WAX.lightened(0.45) if warning else Palette.IVORY)

func _get_pressure_max(max_value: int) -> int:
	return maxi(max_value, 10)

func _format_pressure_label(level: int, max_value: int) -> String:
	var safe_max: int = _get_pressure_max(max_value)
	return tr("PRESSIONE %d/%d") % [clampi(level, 0, safe_max), safe_max]

func _get_pressure_state_text(level: int) -> String:
	if level <= 2:
		return tr("Sotto controllo")
	if level <= 5:
		return tr("La folla si scalda")
	if level <= 8:
		return tr("Rischio alto")
	return tr("Fuori controllo")

func _get_pressure_color(level: int) -> Color:
	if level <= 2:
		return Color(0.72, 0.55, 0.22, 1.0)
	if level <= 5:
		return Color(0.82, 0.43, 0.12, 1.0)
	if level <= 8:
		return Color(0.64, 0.16, 0.08, 1.0)
	return Color(0.35, 0.03, 0.02, 1.0)

func _apply_pressure_bar_color(color: Color) -> void:
	if escalation_bar == null:
		return
	if _pressure_background_style == null:
		_pressure_background_style = StyleBoxFlat.new()
		_pressure_background_style.bg_color = Color(0.10, 0.055, 0.035, 0.92)
		_pressure_background_style.corner_radius_top_left = 3
		_pressure_background_style.corner_radius_top_right = 3
		_pressure_background_style.corner_radius_bottom_left = 3
		_pressure_background_style.corner_radius_bottom_right = 3
		escalation_bar.add_theme_stylebox_override("background", _pressure_background_style)
	if _pressure_fill_style == null:
		_pressure_fill_style = StyleBoxFlat.new()
		_pressure_fill_style.corner_radius_top_left = 3
		_pressure_fill_style.corner_radius_top_right = 3
		_pressure_fill_style.corner_radius_bottom_left = 3
		_pressure_fill_style.corner_radius_bottom_right = 3
		escalation_bar.add_theme_stylebox_override("fill", _pressure_fill_style)
	_pressure_fill_style.bg_color = color

func _pulse_pressure_indicator(previous: int, next: int) -> void:
	if previous == next or escalation_row == null:
		return
	if _pressure_pulse_tween != null and _pressure_pulse_tween.is_valid():
		_pressure_pulse_tween.kill()
	if _is_reduced_motion():
		escalation_row.scale = Vector2.ONE
		if escalation_label != null:
			escalation_label.modulate = Color.WHITE
		if pressure_state_label != null:
			pressure_state_label.modulate = Color.WHITE
		return
	var increasing: bool = next > previous
	var pulse_color: Color = Color(0.88, 0.26, 0.12, 1.0) if increasing else Color(0.92, 0.68, 0.28, 1.0)
	var pulse_scale: Vector2 = Vector2(1.045, 1.045) if increasing else Vector2(1.025, 1.025)
	var pulse_seconds: float = 0.18 if increasing else 0.22
	escalation_row.pivot_offset = escalation_row.size * 0.5
	escalation_row.scale = pulse_scale
	if escalation_label != null:
		escalation_label.modulate = pulse_color
	if pressure_state_label != null:
		pressure_state_label.modulate = pulse_color
	_pressure_pulse_tween = create_tween()
	_pressure_pulse_tween.set_trans(Tween.TRANS_QUAD)
	_pressure_pulse_tween.set_ease(Tween.EASE_OUT)
	_pressure_pulse_tween.tween_property(escalation_row, "scale", Vector2.ONE, pulse_seconds)
	if escalation_label != null:
		_pressure_pulse_tween.parallel().tween_property(escalation_label, "modulate", Color.WHITE, pulse_seconds)
	if pressure_state_label != null:
		_pressure_pulse_tween.parallel().tween_property(pressure_state_label, "modulate", Color.WHITE, pulse_seconds)

func _on_special_arena_started(payload: Dictionary) -> void:
	_special_arena_payload = payload.duplicate(true)
	if bet_panel != null and bet_panel.visible:
		_update_special_arena_ui()

func _on_arena_theme_changed(payload: Dictionary) -> void:
	_arena_theme_payload = payload.duplicate(true)
	var theme_id: StringName = _extract_theme_id(payload)
	_active_visual_tier = _resolve_visual_tier_from_theme(theme_id)
	_silence_overlay_active = theme_id == _SILENCE_THEME_ID
	_apply_visual_tier(_active_visual_tier)
	_set_silence_overlay_active(_silence_overlay_active)
	_update_arena_theme_ui()

func _extract_theme_id(payload: Dictionary) -> StringName:
	if payload.has("theme_id"):
		return StringName(payload.get("theme_id", &""))
	return &""

func _resolve_visual_tier_from_theme(theme_id: StringName) -> int:
	if _ERA3_THEME_IDS.has(theme_id):
		return _VISUAL_TIER_ERA3
	if _ERA2_THEME_IDS.has(theme_id):
		return _VISUAL_TIER_ERA2
	return _VISUAL_TIER_BASE

func _set_silence_overlay_active(active: bool) -> void:
	if silence_overlay == null:
		return
	silence_overlay.visible = active
	# Apply shader-based overlay to SilenceRect if present.
	# SilenceOverlay is a container; SilenceRect is the ColorRect child.
	var rect := silence_overlay.get_node_or_null("SilenceRect") as CanvasItem
	if rect != null:
		rect.material = _SILENCE_OVERLAY_MATERIAL
	if active:
		silence_overlay.modulate = Color(1.0, 1.0, 1.0, _SILENCE_OVERLAY_ALPHA)
	else:
		silence_overlay.modulate = Color(1.0, 1.0, 1.0, 1.0)

func _apply_visual_tier(_tier: int) -> void:
	# Environmental wear owns the ramp now. Legacy global distortion must not
	# alter live type, paper, focus or the coordinates of interactive surfaces.
	for surface: CanvasItem in [arena_theme_title_panel, arena_theme_subtitle_panel, game_over_panel, hud_root, modals_root, arena_resolution_panel, verdict_header, verdict_sentence_label, verdict_outcome]:
		if surface != null:
			surface.modulate = Color.WHITE
			surface.material = null
	if torch_flicker_overlay != null:
		torch_flicker_overlay.modulate.a = 0.0
	_apply_campaign_environment()

func _on_arena_started(arena_index: int) -> void:
	if not _special_arena_payload.is_empty():
		var special_index: int = int(_special_arena_payload.get("arena_index", -1))
		if arena_index >= special_index and special_index > 0:
			_special_arena_payload = {}
	if _should_show_arena_resolution_overlay():
		_show_arena_resolution_overlay()

func _on_countdown_requested(seconds: int) -> void:
	# FAST countdown must be visible during the round ONLY if the player selected FAST.
	if _fast_countdown_active:
		_handle_fast_countdown(mini(seconds, FAST_SELECTION_SECONDS))
		return
	if seconds <= 0:
		return
	if seconds > 3:
		return
	await show_countdown(seconds)

func _set_glory_value(glory: int) -> void:
	_glory = maxi(glory, 0)
	if glory_value_label != null:
		glory_value_label.text = str(_glory)

func _on_bet_placed(_bet_id: String, _stake: int, _odds: float) -> void:
	var bet_label: String = _get_bet_name(_bet_id)
	set_active_bet(bet_label, _odds)

func set_active_bet(label: String, multiplier: float) -> void:
	if bet_badge_value_label == null:
		return
	bet_badge_value_label.text = "%s x%.1f" % [label, multiplier]

func set_active_bet_text(text: String) -> void:
	if bet_badge_value_label == null:
		return
	bet_badge_value_label.text = text

func _on_bet_ui_opened(bets: Array[Dictionary]) -> void:
	if bet_panel == null:
		return
	if not bets.is_empty():
		var intro_payload: Dictionary = {
			"title": str(bets[0].get("title", bets[0].get("name", ""))),
			"subtitle": str(bets[0].get("subtitle", bets[0].get("archetype_label", ""))),
			"body": str(bets[0].get("body", bets[0].get("condition", ""))),
			"stake_text": str(bets[0].get("stake_text", bets[0].get("pact", ""))),
			"footer": str(bets[0].get("footer", bets[0].get("doom", ""))),
		}
		if _lbl_intro_title != null:
			_lbl_intro_title.text = str(intro_payload.get("title", ""))
		if _lbl_intro_subtitle != null:
			_lbl_intro_subtitle.text = str(intro_payload.get("subtitle", ""))
		if _lbl_intro_body != null:
			_lbl_intro_body.text = str(intro_payload.get("body", ""))
		if _lbl_intro_body_stake != null:
			_lbl_intro_body_stake.text = str(intro_payload.get("stake_text", ""))
		if _lbl_intro_footer != null:
			_lbl_intro_footer.text = str(intro_payload.get("footer", ""))
	if betting_circle != null:
		open_bet_circle(bets)
		return
	if game_over_panel != null and game_over_panel.visible:
		return
	_reset_sign_feedback()
	if push_luck_panel != null and push_luck_panel.visible:
		_pending_bets = bets
		return
	_bets_by_id.clear()
	_current_bet_offer = []
	_require_bet_confirm = false
	for bet_value: Dictionary in bets:
		var bet: Dictionary = bet_value as Dictionary
		var bet_id: String = str(bet.get("id", ""))
		_bets_by_id[bet_id] = bet
		_current_bet_offer.append(bet)
	_build_bet_buttons(_current_bet_offer)
	_reset_bet_confirmation()
	_set_bet_modal(true)
	_update_special_arena_ui()
	_update_condanna_focus()
	_reset_fast_countdown()
	_refresh_modal_dimmer()
	var bet_read_buttons: Array[Button] = []
	bet_read_buttons.append_array(_bet_buttons)
	_apply_modal_read_delay(bet_read_buttons)

func _on_bet_ui_closed() -> void:
	_reset_sign_feedback()
	_set_bet_modal(false)
	if betting_circle != null:
		betting_circle.close()
	_restore_betting_overlay_visual_suppression()
	_reset_bet_confirmation()
	if special_arena_label != null:
		special_arena_label.visible = false
	if condanna_focus_label != null:
		condanna_focus_label.visible = false

func _on_bet_selected(bet_id: String) -> void:
	_selected_bet_id = bet_id

func _character_exchange(context: String) -> String:
	var localized: PackedStringArray = []
	for line: String in _run_manager_port.get_character_dialogue(context):
		localized.append(tr(line))
	return "\n".join(localized)

func _apply_character_pact_text() -> void:
	var exchange: String = _character_exchange("pact")
	if pact_sealed_subtitle != null and exchange != "":
		pact_sealed_subtitle.text = tr("Voci dell’arena") + "\n" + exchange

func _apply_character_gesture_text() -> void:
	var exchange: String = _character_exchange("gesture")
	if intermediate_choice_audience_label != null and exchange != "":
		var audience: String = tr(_character_audience_source)
		intermediate_choice_audience_label.text = (audience + "\n" if audience != "" else "") + exchange
		intermediate_choice_audience_label.show()

func _on_pact_sealed_opened() -> void:
	_reset_sign_feedback()
	_reset_pact_tablet_state()
	_clear_betting_transient_overlays()
	if pact_sealed_title != null:
		pact_sealed_title.text = tr("PATTO SIGILLATO")
	if pact_sealed_subtitle != null:
		pact_sealed_subtitle.text = "%s\n%s" % [
			tr("La pietra ha preso la firma."),
			tr("La gradinata attende il gesto."),
		]
		_apply_character_pact_text()
		_force_label_readable(pact_sealed_subtitle)
	if pact_sealed_advance_button != null:
		pact_sealed_advance_button.text = tr("MOSTRA IL PATTO")
		# After the first percorso the Registry passes the tablet by itself.
		pact_sealed_advance_button.visible = not (_run_manager_port != null and _run_manager_port.has_manager() and _run_manager_port.is_rite_learned())
	_set_pact_sealed_modal(true)
	_refresh_modal_dimmer()

func _on_pact_sealed_closed() -> void:
	_reset_pact_tablet_state()
	_set_pact_sealed_modal(false)
	_refresh_modal_dimmer()

func _on_pact_ritual_next_pressed() -> void:
	if _pact_tablet_locked or pact_sealed_advance_button == null:
		return
	_set_pact_tablet_validated_state(true)
	_pact_tablet_locked = true
	var pact_buttons: Array[Button] = [pact_sealed_advance_button]
	_apply_decision_lock(pact_sealed_panel, pact_buttons, null, null, false)
	_play_sfx(&"registry_pact_validate")
	if not _emit_game_event_signal_if_available(&"request_ritual_advance", ["pact"]):
		_recover_pact_tablet_request_lock()
		return
	_start_pact_tablet_request_watchdog()

func _start_pact_tablet_request_watchdog() -> void:
	_pact_tablet_request_sequence_id += 1
	var request_id: int = _pact_tablet_request_sequence_id
	var timer: SceneTreeTimer = get_tree().create_timer(PACT_TABLET_WATCHDOG_SECONDS)
	timer.timeout.connect(Callable(self, "_recover_pact_tablet_request_if_still_open").bind(request_id), CONNECT_ONE_SHOT)

func _recover_pact_tablet_request_if_still_open(request_id: int) -> void:
	if request_id != _pact_tablet_request_sequence_id:
		return
	if not _pact_tablet_locked:
		return
	if pact_sealed_modal == null or not pact_sealed_modal.visible:
		return
	_recover_pact_tablet_request_lock()

func _recover_pact_tablet_request_lock() -> void:
	_reset_pact_tablet_state()

func _reset_pact_tablet_state() -> void:
	_pact_tablet_request_sequence_id += 1
	_pact_tablet_locked = false
	_set_pact_tablet_validated_state(false)
	if pact_sealed_advance_button == null:
		return
	var pact_buttons: Array[Button] = [pact_sealed_advance_button]
	_reset_decision_surface(pact_sealed_panel, pact_buttons, null)

func _set_pact_tablet_validated_state(validated: bool) -> void:
	if pact_sealed_advance_button == null:
		return
	pact_sealed_advance_button.set_meta(PACT_TABLET_VALIDATED_META, validated)
	ManifestoKit.apply_action(pact_sealed_advance_button, &"ink", true, validated)

func _on_resolve_ritual_opened(payload: Dictionary) -> void:
	_reset_sign_feedback()
	_pre_resolve_tension_boost()
	_last_ritual_outcome_snapshot = _extract_ritual_outcome_snapshot(payload)
	var doom_short: String = str(payload.get("doom_short", ""))
	var subtitle: String = "%s\n%s" % [
		tr("Il Registro pesa il patto."),
		tr("Ogni colpo mette alla prova la cera."),
	]
	if doom_short != "":
		# The seal prompt already explains the strikes: the body keeps only the stake.
		subtitle = tr("Se il patto cede: %s") % _localize_doom_effect(doom_short)
	enqueue_post_bet_message({
		"kind": "resolve_ritual",
		"title": tr("RITO DI GIUDIZIO"),
		"subtitle": subtitle,
	})

func _localize_doom_effect(doom_short: String) -> String:
	# RunManager sends the catalog effect without its "Effetto:" prefix; the
	# catalog key keeps the prefix, so translate the full line and strip it here.
	var line: String = tr("Effetto: %s" % doom_short.strip_edges())
	var colon: int = line.find(":")
	if colon > 0 and colon <= 8:
		line = line.substr(colon + 1).strip_edges()
	return line

func _on_resolve_ritual_closed() -> void:
	_reset_judgment_seal_state()
	_set_resolve_ritual_modal(false)
	_pending_resolution_context_line = ""
	_resolve_ritual_base_body = ""
	_refresh_modal_dimmer()

func _on_resolve_ritual_next_pressed() -> void:
	# ALZA LA MANO: keep what the seal has held and let the Registry advance.
	if resolve_ritual_modal == null or not resolve_ritual_modal.visible:
		return
	if _judgment_seal_locked or _resolve_ritual_strike_count <= 0:
		return
	if _seal_awaiting_scar_choice:
		# MOSTRA UN SEGNO: the body pays so the seal can hold.
		_seal_awaiting_scar_choice = false
		_judgment_seal_locked = true
		_set_seal_choice_buttons_enabled(false)
		if not _emit_game_event_signal_if_available(&"request_ritual_advance", ["show_scar"]):
			_recover_judgment_seal_request_lock()
		return
	_complete_resolution_ritual_interaction()

func _on_resolve_ritual_strike_pressed() -> void:
	if resolve_ritual_modal == null or not resolve_ritual_modal.visible:
		return
	if _judgment_seal_locked:
		return
	if _seal_awaiting_scar_choice:
		# LASCIA CEDERE: the cracked seal gives way with its normal cost.
		_seal_awaiting_scar_choice = false
		_complete_resolution_ritual_interaction()
		return
	if _resolve_ritual_strike_count >= RESOLUTION_RITUAL_STRIKES_REQUIRED:
		return
	# RunManager tests the wax and answers through seal_strike_resolved.
	_resolve_ritual_strike_on_beat = _is_resolution_ritual_on_beat()
	_judgment_seal_locked = true
	_set_seal_choice_buttons_enabled(false)
	_play_sfx(&"registry_judgment_seal_strike")
	if not _emit_game_event_signal_if_available(&"request_ritual_advance", ["strike"]):
		_recover_judgment_seal_request_lock()

func _on_crowd_favor_changed(payload: Dictionary) -> void:
	var favor: int = int(payload.get("favor", 0))
	for presence: Node in get_tree().get_nodes_in_group("arena_presence"):
		presence.set("favor", favor)
	_crowd_favor_value = favor
	# The rail reads the favour too: after a triumph it settles at +4.
	_update_escalation_bar()
	var event: String = str(payload.get("event", ""))
	var note: String = str(payload.get("note", ""))
	if crowd_favor_bar != null:
		var previous: float = crowd_favor_bar.value
		if _impact != null:
			_impact.slide(crowd_favor_bar, "value", float(favor), 0.25)
		else:
			crowd_favor_bar.value = float(favor)
		if _impact != null and event == "":
			if float(favor) > previous:
				_impact.flash(IMPACT_SAND, 0.08, 0.3)
			elif float(favor) < previous:
				_impact.shake(5.0, 0.18)
	if crowd_favor_body != null:
		crowd_favor_body.text = "%s %s" % [tr("Favore %+d.") % favor, tr(_crowd_favor_band_text(favor))]
	if crowd_favor_note != null:
		if event == "triumph":
			crowd_favor_note.text = tr("LA GRADINATA TI PORTA: il favore resta a +4.")
		elif event == "riot":
			crowd_favor_note.text = tr("LA GRADINATA SI RIVOLTA: un Segno, Pressione +1.")
		else:
			crowd_favor_note.text = tr(note) if note != "" else ""
		crowd_favor_note.tooltip_text = crowd_favor_note.text
	if _impact != null:
		if event == "triumph":
			_impact.flash(IMPACT_BONE, 0.22, 0.5)
			_impact_at_control(crowd_favor_panel, IMPACT_SAND, 40, 4.0)
		elif event == "riot":
			_impact.shake(14.0, 0.4)
			_impact.flash(IMPACT_ASH, 0.25, 0.5)
			_impact_at_control(crowd_favor_panel, IMPACT_ASH, 36, 0.0)
	_set_crowd_favor_visible(true)

func _on_ledger_changed(payload: Dictionary) -> void:
	# Vessa's account lives in the rail; coins fly in, debt shakes the stand.
	_ledger_denari = int(payload.get("denari", 0))
	_update_escalation_bar()
	var delta: int = int(payload.get("delta", 0))
	if _impact == null or delta == 0:
		return
	if delta > 0:
		_impact_at_control(_balance_cells.get("ledger", pressure_state_label) as Control, IMPACT_COIN, 10 + 4 * delta, 3.0)
	else:
		_impact.shake(6.0 + 2.0 * float(absi(delta)), 0.25)
		_impact.flash(IMPACT_ASH, 0.12, 0.3)

func _on_bando_changed(payload: Dictionary) -> void:
	# Orvo's quota lives in its own panel, bottom left: posta against the quota.
	_bando_view = payload.duplicate()
	_render_bando_panel()
	var note: String = str(payload.get("note", ""))
	if note == "BANDO CHIUSO" and _impact != null:
		_impact.flash(IMPACT_BONE, 0.2, 0.45)
		_impact_at_control(bando_panel, IMPACT_COIN, 36, 4.0)
	elif note != "" and _impact != null:
		_impact.shake(6.0, 0.2)
	var status: String = str(payload.get("status", ""))
	_set_bando_visible(status == "open" or status == "lapsed")

func _render_bando_panel() -> void:
	if _bando_view.is_empty():
		return
	var status: String = str(_bando_view.get("status", ""))
	var quota: int = maxi(int(_bando_view.get("quota", 0)), 1)
	var posta: int = int(_bando_view.get("posta", 0))
	var deadline: int = int(_bando_view.get("deadline", 0))
	# Keep the quoted net while this exact offer is on screen, even if the
	# general Bando status refreshes separately with the gross stake.
	var quoting := status == "open" and _last_shown_phase == RunPhaseContract.PUSH_YOUR_LUCK \
		and int(_bando_receipt_preview.get("quota", -1)) == quota \
		and int(_bando_receipt_preview.get("deadline", -1)) == deadline \
		and int(_bando_receipt_preview.get("arena", -1)) == int(_bando_view.get("arena", 0))
	var displayed: int = int(_bando_receipt_preview.get("total", posta)) if quoting else posta
	if bando_bar != null:
		bando_bar.max_value = float(quota)
		bando_bar.value = float(quota if status == "closed" else mini(displayed, quota))
	if bando_body != null and quoting:
		bando_body.text = tr("Quietanza %d/%d Gloria · Entro arena %d") % [displayed, quota, deadline]
	elif bando_body != null and bool(_bando_view.get("last", false)) and status != "open":
		# The status sign holds one short line; the dossier tells Lauro's part.
		bando_body.text = tr("Ultimo bando: chiuso.") if status == "closed" else tr("Ultimo bando: mancato.")
	elif bando_body != null:
		match status:
			"closed":
				if int(_bando_view.get("denari", 0)) <= 0:
					bando_body.text = tr("Bando chiuso. Conto chiuso.")
				else:
					bando_body.text = tr("Bando chiuso: Denari +%d e un gradino.") % int(_bando_view.get("denari", 0))
			"lapsed":
				bando_body.text = tr("Bando scaduto: nessun gradino.")
			"missed":
				bando_body.text = tr("Bando mancato: nessun gradino.")
			_:
				bando_body.text = tr("%d di %d Gloria entro l'arena %d.") % [posta, quota, int(_bando_view.get("deadline", 0))]
	if bando_note != null:
		bando_note.text = _bando_ladder_text(_bando_view)

func _bando_ladder_text(view: Dictionary) -> String:
	var steps: int = int(view.get("steps", 12))
	var step: int = int(view.get("step", 0))
	if bool(view.get("last", false)):
		return tr("Ultimo bando: un gradino in meno, tutte le arene.")
	if bool(view.get("ladder_complete", false)):
		return tr("Scala completa: %d gradini.") % steps
	var lines: Array[String] = [tr("Gradino %d di %d.") % [mini(step + 1, steps), steps]]
	var tale: String = str(view.get("prize_tale", ""))
	if tale != "":
		lines.append(tr("In palio il racconto «%s».") % tr(tale))
	if bool(view.get("prize_pacts", false)):
		lines.append(tr("In palio nuovi patti nel Registro."))
	return " ".join(lines)

func _set_bando_visible(visible_now: bool) -> void:
	if bando_panel != null:
		bando_panel.visible = visible_now and not _ending_mode_active

func _crowd_favor_band_text(favor: int) -> String:
	if favor <= -3:
		return "Ostile: blocca la quietanza."
	if favor <= 0:
		return "Fredda: la quietanza rende meno."
	if favor <= 2:
		return "Ben disposta: il sigillo regge un po' di più."
	return "Ti acclama: il sigillo regge di più."

func _set_crowd_favor_visible(visible_now: bool) -> void:
	if crowd_favor_panel != null:
		crowd_favor_panel.visible = visible_now and not _ending_mode_active

func _chain_multiplier_text(multiplier: float) -> String:
	var digits: String = "%d" % roundi(multiplier) if is_equal_approx(multiplier, roundf(multiplier)) else "%.1f" % multiplier
	if not TranslationServer.get_locale().begins_with("en"):
		digits = digits.replace(".", ",")
	return "x" + digits

func _on_seal_strike_resolved(payload: Dictionary) -> void:
	if resolve_ritual_modal == null or not resolve_ritual_modal.visible:
		return
	_resolve_ritual_strike_count = clampi(int(payload.get("strike", _resolve_ritual_strike_count + 1)), 1, RESOLUTION_RITUAL_STRIKES_REQUIRED)
	var held: bool = bool(payload.get("held", false))
	_apply_resolution_ritual_strike_feedback(_resolve_ritual_strike_on_beat, held)
	_play_seal_impact(held, bool(payload.get("scar_shown", false)))
	var held_gain: int = int(payload.get("held_gain", 0))
	var held_line: String = tr("Il sigillo regge: +%d Gloria in posta.") % held_gain
	var chain: int = int(payload.get("chain", 0))
	if held and chain >= 2:
		held_line += " " + tr("Catena %d: posta %s.") % [chain, _chain_multiplier_text(float(payload.get("chain_multiplier", 1.0)))]
	if not held and bool(payload.get("can_show_scar", false)):
		_seal_awaiting_scar_choice = true
		_judgment_seal_locked = false
		_set_resolve_ritual_body("%s\n%s" % [
			tr("La cera si incrina."),
			tr("Mostra un Segno alla gradinata: il sigillo regge, ma il corpo paga con Ossa incrinate (se ci sono già: Pressione +1). Una volta per percorso."),
		])
		if resolve_ritual_prompt != null:
			resolve_ritual_prompt.text = tr("LA CERA SI INCRINA - MOSTRA UN SEGNO O LASCIA CEDERE")
		_set_seal_choice_buttons_enabled(true)
		if resolve_ritual_strike_button != null:
			resolve_ritual_strike_button.text = tr("LASCIA CEDERE")
		if resolve_ritual_advance_button != null:
			resolve_ritual_advance_button.text = tr("MOSTRA UN SEGNO")
		return
	if bool(payload.get("scar_shown", false)):
		_apply_resolution_ritual_strike_feedback(_resolve_ritual_strike_on_beat, true)
	if held and bool(payload.get("can_strike_again", false)):
		_judgment_seal_locked = false
		var next_line: String = tr("Un altro colpo: %s, altri +%d Gloria. Se la cera si incrina, il patto cede.") % [
			tr(str(payload.get("next_odds", ""))).to_lower(),
			int(payload.get("next_gain", 0)),
		]
		if bool(payload.get("bando_strike", false)):
			next_line += " " + tr("Il bando di Orvo è aperto: ogni colpo in più vale doppio.")
		_set_resolve_ritual_body("%s\n%s" % [held_line, next_line])
		if resolve_ritual_prompt != null:
			resolve_ritual_prompt.text = tr("IL SIGILLO REGGE - COLPISCI ANCORA O ALZA LA MANO")
		_set_seal_choice_buttons_enabled(true)
		return
	# A cracked or full seal closes itself: RunManager advances after a short hold.
	_judgment_seal_locked = true
	_set_seal_choice_buttons_enabled(false)
	if resolve_ritual_strike_button != null:
		resolve_ritual_strike_button.text = tr("SIGILLATO")
	if resolve_ritual_advance_button != null:
		resolve_ritual_advance_button.visible = false
	if held:
		_set_resolve_ritual_body(held_line)
		if resolve_ritual_prompt != null:
			if bool(payload.get("scar_shown", false)):
				resolve_ritual_prompt.text = tr("IL SEGNO SALVA IL SIGILLO - IL CORPO PAGA")
			else:
				resolve_ritual_prompt.text = tr("SIGILLO PIENO - IL REGISTRO PUÒ AVANZARE")
				_set_judgment_seal_state(RESOLUTION_RITUAL_STRIKES_REQUIRED)
	elif resolve_ritual_prompt != null:
		resolve_ritual_prompt.text = tr("LA CERA SI INCRINA - IL SIGILLO CEDE")
	_play_sfx(&"registry_judgment_seal_resolve")

func _play_seal_impact(held: bool, scar_shown: bool) -> void:
	# Each strike lands harder than the last; a crack hits hardest.
	if _impact == null:
		return
	var at: Vector2 = _seal_impact_point()
	if scar_shown:
		_impact.shake(10.0, 0.3)
		_impact.flash(IMPACT_BONE, 0.22, 0.4)
		_impact.burst(at, IMPACT_BONE, 26, 420.0)
	elif held:
		var weight: float = float(_resolve_ritual_strike_count)
		_impact.shake(4.0 + weight * 3.0, 0.16 + weight * 0.04)
		_impact.flash(IMPACT_BONE, 0.06 + weight * 0.03, 0.22)
		_impact.burst(at, IMPACT_WAX, 14 + _resolve_ritual_strike_count * 8, 320.0 + weight * 80.0)
	else:
		_impact.shake(16.0, 0.4)
		_impact.flash(IMPACT_WAX, 0.3, 0.5)
		_impact.burst(at, IMPACT_ASH, 40, 520.0, false)

func _seal_impact_point() -> Vector2:
	var index: int = clampi(_resolve_ritual_strike_count - 1, 0, maxi(resolve_ritual_seal_pips.size() - 1, 0))
	if index < resolve_ritual_seal_pips.size() and resolve_ritual_seal_pips[index] != null:
		return resolve_ritual_seal_pips[index].get_global_rect().get_center()
	if resolve_ritual_strike_button != null:
		return resolve_ritual_strike_button.get_global_rect().get_center()
	return get_viewport().get_visible_rect().size * 0.5

func _impact_at_control(control: Control, color: Color, amount: int, strength: float) -> void:
	if _impact == null or control == null:
		return
	_impact.shake(strength, 0.2)
	_impact.burst(control.get_global_rect().get_center(), color, amount, 360.0)

func _on_bet_placed_impact(_bet_id: String, _stake: int, _odds: float) -> void:
	# The Registry now acknowledges acceptance with its own ink/stylus echo.
	if betting_circle != null:
		return
	# The signature presses into the wax: a stamp, not a click.
	if _impact == null:
		return
	_impact.shake(9.0, 0.22)
	_impact.flash(IMPACT_WAX, 0.12, 0.3)
	_impact.burst(get_viewport().get_visible_rect().size * Vector2(0.5, 0.75), IMPACT_WAX, 24, 380.0)

func _set_seal_choice_buttons_enabled(enabled: bool) -> void:
	if resolve_ritual_strike_button != null:
		resolve_ritual_strike_button.disabled = not enabled
		resolve_ritual_strike_button.text = tr("COLPISCI ANCORA") if _resolve_ritual_strike_count > 0 else tr("COLPISCI")
	if resolve_ritual_advance_button != null:
		resolve_ritual_advance_button.text = tr("ALZA LA MANO")
		resolve_ritual_advance_button.visible = _resolve_ritual_strike_count > 0
		resolve_ritual_advance_button.disabled = not enabled or _resolve_ritual_strike_count <= 0

func _reset_resolution_ritual_interaction() -> void:
	_resolve_ritual_strike_count = 0
	_seal_awaiting_scar_choice = false
	_resolve_ritual_started_msec = Time.get_ticks_msec()
	_reset_judgment_seal_state()
	if resolve_ritual_prompt != null:
		resolve_ritual_prompt.text = tr("IMPRIMI IL SIGILLO")
	if resolve_ritual_strike_button != null:
		resolve_ritual_strike_button.visible = true
		resolve_ritual_strike_button.disabled = false
		resolve_ritual_strike_button.text = tr("COLPISCI")
	if resolve_ritual_advance_button != null:
		resolve_ritual_advance_button.visible = false
		resolve_ritual_advance_button.disabled = true
	for pip: Panel in resolve_ritual_seal_pips:
		pip.visible = false
		pip.scale = Vector2.ONE
	_start_resolution_ritual_pulse()

func _stop_resolution_ritual_interaction() -> void:
	if _resolve_ritual_pulse_tween != null and _resolve_ritual_pulse_tween.is_valid():
		_resolve_ritual_pulse_tween.kill()
	if _resolve_ritual_hit_tween != null and _resolve_ritual_hit_tween.is_valid():
		_resolve_ritual_hit_tween.kill()
	if resolve_ritual_strike_button != null:
		resolve_ritual_strike_button.scale = Vector2.ONE

func _start_resolution_ritual_pulse() -> void:
	if resolve_ritual_strike_button == null:
		return
	if _resolve_ritual_pulse_tween != null and _resolve_ritual_pulse_tween.is_valid():
		_resolve_ritual_pulse_tween.kill()
	resolve_ritual_strike_button.modulate = Color.WHITE
	if _is_reduced_motion():
		return
	_resolve_ritual_pulse_tween = create_tween()
	_resolve_ritual_pulse_tween.set_loops(1)
	_resolve_ritual_pulse_tween.set_trans(Tween.TRANS_SINE)
	_resolve_ritual_pulse_tween.set_ease(Tween.EASE_IN_OUT)
	_resolve_ritual_pulse_tween.tween_property(resolve_ritual_strike_button, "modulate", Color(1.0, 0.97, 0.89, 1.0), 0.28)
	_resolve_ritual_pulse_tween.tween_property(resolve_ritual_strike_button, "modulate", Color.WHITE, 0.32)

func _is_resolution_ritual_on_beat() -> bool:
	if _resolve_ritual_started_msec <= 0:
		return false
	var elapsed: float = float(Time.get_ticks_msec() - _resolve_ritual_started_msec) / 1000.0
	var beat_position: float = fmod(elapsed, RESOLUTION_RITUAL_BEAT_SECONDS)
	var beat_distance: float = minf(beat_position, RESOLUTION_RITUAL_BEAT_SECONDS - beat_position)
	return beat_distance <= RESOLUTION_RITUAL_HIT_WINDOW_SECONDS

func _apply_resolution_ritual_strike_feedback(on_beat: bool, held: bool = true) -> void:
	if resolve_ritual_strike_button != null:
		resolve_ritual_strike_button.set_meta("pixel_wax_held", held)
	var mark_index: int = _resolve_ritual_strike_count - 1
	if mark_index >= 0 and mark_index < resolve_ritual_seal_pips.size():
		var pip: Panel = resolve_ritual_seal_pips[mark_index]
		_fill_judgment_seal_pip(pip, on_beat, held)
		if pip != null and not _is_reduced_motion():
			# The drop settles into its socket; the seal itself never moves.
			pip.scale = Vector2(1.6, 1.6)
			var drop := create_tween()
			pip.set_meta("wax_pip", true)
			_track_presentation_tween(pip, drop, &"wax_pip_tween")
			drop.set_trans(Tween.TRANS_BACK)
			drop.set_ease(Tween.EASE_OUT)
			drop.tween_property(pip, "scale", Vector2.ONE, 0.18)
	if resolve_ritual_strike_button != null:
		resolve_ritual_strike_button.text = tr("COLPISCI ANCORA") if _resolve_ritual_strike_count < RESOLUTION_RITUAL_STRIKES_REQUIRED else tr("SIGILLATO")
		_set_judgment_seal_state(_resolve_ritual_strike_count)

func _build_judgment_seal_pips(seal: Button) -> Array[Panel]:
	# Wax drops pressed into the seal's bronze sockets: one per strike, so the
	# count lives on the object instead of a separate row of marks.
	var pips: Array[Panel] = []
	if seal == null:
		return pips
	for anchor_point: Vector2 in JUDGMENT_SEAL_SOCKET_ANCHORS:
		var pip := Panel.new()
		pip.name = "SealPip%d" % (pips.size() + 1)
		pip.mouse_filter = Control.MOUSE_FILTER_IGNORE
		pip.focus_mode = Control.FOCUS_NONE
		pip.anchor_left = anchor_point.x
		pip.anchor_right = anchor_point.x
		pip.anchor_top = anchor_point.y
		pip.anchor_bottom = anchor_point.y
		pip.offset_left = -JUDGMENT_SEAL_PIP_RADIUS
		pip.offset_right = JUDGMENT_SEAL_PIP_RADIUS
		pip.offset_top = -JUDGMENT_SEAL_PIP_RADIUS
		pip.offset_bottom = JUDGMENT_SEAL_PIP_RADIUS
		pip.pivot_offset = Vector2(JUDGMENT_SEAL_PIP_RADIUS, JUDGMENT_SEAL_PIP_RADIUS)
		pip.visible = false
		seal.add_child(pip)
		pips.append(pip)
	return pips

func _fill_judgment_seal_pip(pip: Panel, on_beat: bool, held: bool = true) -> void:
	if pip == null:
		return
	var wax := StyleBoxFlat.new()
	wax.bg_color = JUDGMENT_SEAL_PIP_WAX_ON_BEAT if on_beat else JUDGMENT_SEAL_PIP_WAX
	if not held:
		wax.bg_color = JUDGMENT_SEAL_PIP_CRACKED
	wax.border_color = Color(0.32, 0.08, 0.06, 1.0)
	wax.set_border_width_all(1)
	wax.set_corner_radius_all(int(JUDGMENT_SEAL_PIP_RADIUS))
	wax.anti_aliasing = true
	pip.add_theme_stylebox_override("panel", wax)
	pip.scale = Vector2.ONE
	pip.visible = true

func _complete_resolution_ritual_interaction() -> void:
	if _resolve_ritual_pulse_tween != null and _resolve_ritual_pulse_tween.is_valid():
		_resolve_ritual_pulse_tween.kill()
	if resolve_ritual_prompt != null:
		resolve_ritual_prompt.text = tr("VERBALE INCISO - IL REGISTRO PUÒ AVANZARE")
	_judgment_seal_locked = true
	if resolve_ritual_strike_button != null:
		resolve_ritual_strike_button.disabled = true
	if resolve_ritual_advance_button != null:
		resolve_ritual_advance_button.visible = false
		resolve_ritual_advance_button.disabled = true
	_play_sfx(&"registry_judgment_seal_resolve")
	if not _emit_game_event_signal_if_available(&"request_ritual_advance", ["resolve"]):
		_recover_judgment_seal_request_lock()
	else:
		_start_judgment_seal_request_watchdog()

func _start_judgment_seal_request_watchdog() -> void:
	_judgment_seal_request_sequence_id += 1
	var request_id: int = _judgment_seal_request_sequence_id
	var timer := get_tree().create_timer(JUDGMENT_SEAL_WATCHDOG_SECONDS)
	timer.timeout.connect(Callable(self, "_recover_judgment_seal_request_if_still_open").bind(request_id), CONNECT_ONE_SHOT)

func _recover_judgment_seal_request_if_still_open(request_id: int) -> void:
	if request_id != _judgment_seal_request_sequence_id:
		return
	if not _judgment_seal_locked:
		return
	if resolve_ritual_modal == null or not resolve_ritual_modal.visible:
		return
	_recover_judgment_seal_request_lock()

func _recover_judgment_seal_request_lock() -> void:
	if _resolve_ritual_strike_count <= 0:
		_reset_resolution_ritual_interaction()
		return
	# The seal already answered: give the choice back instead of wiping the wax.
	_judgment_seal_locked = false
	_set_seal_choice_buttons_enabled(true)

func _reset_judgment_seal_state() -> void:
	_judgment_seal_request_sequence_id += 1
	_judgment_seal_locked = false
	if resolve_ritual_strike_button == null:
		return
	resolve_ritual_strike_button.set_meta(JUDGMENT_SEAL_STATE_META, 0)
	resolve_ritual_strike_button.set_meta("pixel_wax_held", true)
	resolve_ritual_strike_button.modulate = Color.WHITE
	resolve_ritual_strike_button.scale = Vector2.ONE
	if resolve_ritual_strike_button.has_node("PixelRitualObject"):
		resolve_ritual_strike_button.get_node("PixelRitualObject").sync_copy()
		return
	resolve_ritual_strike_button.add_theme_stylebox_override("normal", JUDGMENT_SEAL_STYLE_NORMAL)
	resolve_ritual_strike_button.add_theme_stylebox_override("hover", JUDGMENT_SEAL_STYLE_FOCUS)
	resolve_ritual_strike_button.add_theme_stylebox_override("focus", JUDGMENT_SEAL_STYLE_FOCUS)
	resolve_ritual_strike_button.add_theme_stylebox_override("pressed", JUDGMENT_SEAL_STYLE_PRESSED)
	resolve_ritual_strike_button.add_theme_stylebox_override("disabled", JUDGMENT_SEAL_STYLE_DISABLED)

func _set_judgment_seal_state(strike_count: int) -> void:
	if resolve_ritual_strike_button == null:
		return
	resolve_ritual_strike_button.set_meta(JUDGMENT_SEAL_STATE_META, strike_count)
	if resolve_ritual_strike_button.has_node("PixelRitualObject"):
		resolve_ritual_strike_button.get_node("PixelRitualObject").sync_copy()
		return
	var style: StyleBox = null
	if strike_count == 1:
		style = JUDGMENT_SEAL_STYLE_STRIKE_1
	elif strike_count == 2:
		style = JUDGMENT_SEAL_STYLE_STRIKE_2
	elif strike_count >= RESOLUTION_RITUAL_STRIKES_REQUIRED:
		style = JUDGMENT_SEAL_STYLE_RESOLVED
	if style == null:
		_reset_judgment_seal_state()
		return
	resolve_ritual_strike_button.add_theme_stylebox_override("normal", style)
	resolve_ritual_strike_button.add_theme_stylebox_override("hover", style)
	resolve_ritual_strike_button.add_theme_stylebox_override("focus", style)
	resolve_ritual_strike_button.add_theme_stylebox_override("pressed", style)
	resolve_ritual_strike_button.add_theme_stylebox_override("disabled", style if strike_count >= RESOLUTION_RITUAL_STRIKES_REQUIRED else JUDGMENT_SEAL_STYLE_DISABLED)

func enqueue_post_bet_message(payload: Dictionary) -> void:
	_show_post_bet_payload(payload)

func _show_post_bet_payload(payload: Dictionary) -> void:
	var kind: String = str(payload.get("kind", ""))
	if kind == "pact_sealed":
		_reset_pact_tablet_state()
		if pact_sealed_title != null:
			pact_sealed_title.text = tr(str(payload.get("title", "PATTO SIGILLATO")))
		if pact_sealed_subtitle != null:
			var pact_subtitle: String = str(payload.get(
				"subtitle",
				"La pietra ha preso la firma.\nLa gradinata attende il gesto."
			))
			pact_sealed_subtitle.text = _translate_multiline_copy(pact_subtitle)
			_apply_character_pact_text()
			_force_label_readable(pact_sealed_subtitle)
		if pact_sealed_advance_button != null:
			pact_sealed_advance_button.text = tr("MOSTRA IL PATTO")
		_set_pact_sealed_modal(true)
	elif kind == "resolve_ritual":
		if resolve_ritual_title != null:
			resolve_ritual_title.text = str(payload.get("title", tr("RITO DI GIUDIZIO")))
		_resolve_ritual_base_body = str(payload.get("subtitle", fmt_system_state(tr("condanna registrata"))))
		_set_resolve_ritual_body(_resolve_ritual_base_body)
		_force_label_readable(resolve_ritual_subtitle)
		_set_resolve_ritual_modal(true)
	_refresh_modal_dimmer()

func _on_intermediate_choice_opened() -> void:
	_reset_sign_feedback()
	_reset_gesture_choice_state()
	var payload: RunUiPayload = RunUiPayloadScript.new()
	payload.phase = RunPhaseContract.INTERMEDIATE_CHOICE
	payload.title = tr("ATTO DAVANTI ALLA GRADINATA")
	payload.meta = {
		"audience_message": tr("La gradinata pesa il tuo respiro."),
	}
	payload.choices = ["placa", "provoca"]
	payload.show_mid_choice = true
	apply_run_ui_payload(payload)

func apply_run_ui_payload(payload: RunUiPayload) -> void:
	if payload == null:
		return
	_apply_campaign_environment()
	var score: Node = get_node_or_null("../MusicDirector")
	if score != null:
		score.apply_run_ui_payload(payload)
	var target_phase: int = payload.phase
	if payload.show_mid_choice and target_phase != RunPhaseContract.INTERMEDIATE_CHOICE:
		target_phase = RunPhaseContract.INTERMEDIATE_CHOICE
	show_phase(target_phase)
	if payload.show_mid_choice:
		_apply_intermediate_choice_payload(payload)
	if payload.show_push_your_luck:
		_apply_push_luck_payload(payload)

func _apply_intermediate_choice_payload(payload: RunUiPayload) -> void:
	_reset_gesture_choice_state()
	if intermediate_choice_panel == null:
		return
	_set_bet_modal(false)
	var audience_line: String = ""
	if payload.meta.has("audience_message"):
		audience_line = str(payload.meta.get("audience_message", "")).strip_edges()
	var title: String = payload.title.strip_edges()
	if title == "":
		title = tr("ATTO DAVANTI ALLA GRADINATA")
	if title.find("\n") >= 0:
		var parts: PackedStringArray = title.split("\n")
		if audience_line == "" and parts.size() > 0:
			audience_line = parts[0].strip_edges()
		title = parts[parts.size() - 1].strip_edges()
	_character_audience_source = audience_line
	audience_line = tr(audience_line) if audience_line != "" else ""
	title = tr(title) if title != "" else tr("ATTO DAVANTI ALLA GRADINATA")
	if intermediate_choice_audience_label != null:
		intermediate_choice_audience_label.text = audience_line
		intermediate_choice_audience_label.visible = audience_line != ""
		_apply_character_gesture_text()
	# Scambi con la gradinata: the title shows what the crowd is about to do,
	# the tiles the exact price of each answer (RunManager decides both).
	_gesture_exchange = payload.meta.get("exchange", {}) as Dictionary
	if intermediate_choice_label != null:
		var exchange_line: String = str(_gesture_exchange.get("line", ""))
		if exchange_line != "":
			intermediate_choice_label.text = "%s %s" % [
				tr("Scambio %d di %d:") % [int(_gesture_exchange.get("exchange", 1)), int(_gesture_exchange.get("total", 1))],
				tr(exchange_line),
			]
		else:
			intermediate_choice_label.text = title
	_set_intermediate_choice_modal(true)
	var choice_buttons: Array[Button] = []
	if intermediate_choice_placa_button != null:
		intermediate_choice_placa_button.visible = payload.choices.is_empty() or payload.choices.has("placa")
		choice_buttons.append(intermediate_choice_placa_button)
	if intermediate_choice_provoca_button != null:
		intermediate_choice_provoca_button.visible = payload.choices.is_empty() or payload.choices.has("provoca")
		choice_buttons.append(intermediate_choice_provoca_button)
	_refresh_gesture_choice_copy()
	_apply_modal_read_delay(choice_buttons)

func _translate_multiline_copy(source: String) -> String:
	var localized_lines: PackedStringArray = []
	for line: String in source.split("\n"):
		localized_lines.append(tr(line.strip_edges()))
	return "\n".join(localized_lines)

func _refresh_gesture_choice_copy() -> void:
	if intermediate_choice_placa_button != null:
		intermediate_choice_placa_button.text = "%s\n%s\n%s" % [
			tr("ABBASSA LO SGUARDO"),
			tr(str(_gesture_exchange.get("placa_text", "Favore -1."))),
			tr("Il Registro annota misura."),
		]
	if intermediate_choice_provoca_button != null:
		intermediate_choice_provoca_button.text = "%s\n%s\n%s" % [
			tr("SFIDA LA GRADINATA"),
			tr(str(_gesture_exchange.get("provoca_text", "Favore +1, Pressione +1."))),
			tr("Il Registro annota esposizione."),
		]
	for button: Button in [intermediate_choice_placa_button, intermediate_choice_provoca_button]:
		if button != null:
			ManifestoKit.apply_response(button, &"paper" if button == intermediate_choice_placa_button else &"wax", button.get_meta(GESTURE_CHOICE_STATE_META, &"normal") == &"selected")

func _update_special_arena_ui() -> void:
	if special_arena_label == null:
		return
	if _special_arena_payload.is_empty():
		special_arena_label.visible = false
		return
	var title: String = tr(str(_special_arena_payload.get("title", "Arena speciale")))
	var desc: String = tr(str(_special_arena_payload.get("description", "")))
	if desc != "":
		special_arena_label.text = "%s\n%s" % [title, desc]
	else:
		special_arena_label.text = title
	special_arena_label.visible = true

func _update_arena_theme_ui() -> void:
	if arena_theme_title_label == null and arena_theme_subtitle_label == null:
		return
	if _pixel_ritual_visible():
		arena_theme_title_panel.hide()
		arena_theme_subtitle_panel.hide()
		return
	if _arena_theme_payload.is_empty():
		if arena_theme_title_label != null:
			arena_theme_title_label.visible = false
		if arena_theme_title_panel != null:
			arena_theme_title_panel.visible = false
		if arena_theme_subtitle_label != null:
			arena_theme_subtitle_label.visible = false
		if arena_theme_subtitle_panel != null:
			arena_theme_subtitle_panel.visible = false
		return
	var title: String = tr(str(_arena_theme_payload.get("title", "")))
	var subtitle: String = tr(str(_arena_theme_payload.get("subtitle", "")))
	if arena_theme_title_label != null:
		arena_theme_title_label.text = title
		arena_theme_title_label.visible = title != ""
		if arena_theme_title_panel != null:
			arena_theme_title_panel.visible = title != ""
	if arena_theme_subtitle_label != null:
		arena_theme_subtitle_label.text = subtitle
		arena_theme_subtitle_label.visible = subtitle != ""
		if arena_theme_subtitle_panel != null:
			arena_theme_subtitle_panel.visible = subtitle != ""

func _update_condanna_focus() -> void:
	if condanna_focus_label == null:
		return
	var arena_index: int = _get_arena_index()
	condanna_focus_label.visible = arena_index <= 1
	if condanna_focus_label.visible:
		_update_bet_focus_telegraph()

func _update_bet_focus_telegraph() -> void:
	if condanna_focus_label == null or not condanna_focus_label.visible:
		return
	if _selected_bet_id == "":
		condanna_focus_label.text = tr("Firma una via. Il Registro annota il prezzo.")
		return
	var bet: Dictionary = _bets_by_id.get(_selected_bet_id, {}) as Dictionary
	if bet.is_empty():
		condanna_focus_label.text = tr("Firma una via. Il Registro annota il prezzo.")
		return
	var title_text: String = str(bet.get("display_title", bet.get("name", _selected_bet_id))).strip_edges()
	var doom_text: String = str(bet.get("doom_short", bet.get("doom", ""))).strip_edges()
	if doom_text == "":
		doom_text = tr("Clausola non esposta.")
	condanna_focus_label.text = tr("Firma focus: %s | Clausola: %s") % [title_text, doom_text]

func _on_scars_updated(scars: Array) -> void:
	_refresh_scars_ui(scars)

func _on_scar_applied(scar: Dictionary) -> void:
	_play_sfx(&"player_damage")
	_show_scar_popup(scar)

func _refresh_scars_ui(scars: Array) -> void:
	_scars_count = scars.size()
	_update_escalation_bar()
	if scars_label == null:
		return
	if scars_panel != null:
		if _ending_mode_active:
			scars_panel.visible = false
			return
		# Segni stay in the right column while you choose the pact, like Bando and Gradinata.
		scars_panel.visible = true
		# The margin stays fixed; overflow is handled by ScarsScroll.
		var title := scars_panel.get_node("ScarsVBox/ScarsTitlePanel/ScarsTitle") as Label
		title.set_meta("scar_count", scars.size())
		title.text = "%s · %d" % [tr("SEGNI"), scars.size()]
	if scars.is_empty():
		scars_label.text = tr("Registro pulito: nessun segno inciso.")
		scars_label.tooltip_text = ""
		if scars_panel != null:
			scars_panel.tooltip_text = ""
		_scars_detail_text = ""
		return
	var summary_lines: Array[String] = []
	var detail_lines: Array[String] = []
	for scar_value: Dictionary in scars:
		var scar: Dictionary = scar_value as Dictionary
		var visual_tag: String = str(scar.get("visual_tag", ""))
		var short_desc: String = tr(str(scar.get("short_desc", "")))
		var story: String = str(scar.get("narrative_text", ""))
		if story == "":
			story = str(scar.get("story", ""))
		story = _translate_multiline_copy(story)
		var effect_text: String = str(scar.get("effect_text", ""))
		if effect_text == "":
			effect_text = str(scar.get("effect", ""))
		effect_text = tr(effect_text)
		var origin: String = str(scar.get("origin", ""))
		if visual_tag != "":
			summary_lines.append(tr(str(scar.get("name", "Cicatrice"))))
			detail_lines.append("- %s" % tr(visual_tag))
		else:
			summary_lines.append("- %s" % tr("Cicatrice"))
			detail_lines.append("- %s" % tr("Cicatrice"))
		if short_desc != "":
			detail_lines.append("  %s" % short_desc)
		if story != "":
			var story_lines: PackedStringArray = story.split("\n")
			for line: String in story_lines:
				if line != "":
					detail_lines.append("  %s" % line)
		if effect_text != "":
			detail_lines.append(tr("  Effetto: %s") % effect_text)
		if origin != "":
			detail_lines.append(tr("  Origine: %s") % tr(origin))
		detail_lines.append("")
	if summary_lines.size() > 0 and summary_lines[summary_lines.size() - 1] == "":
		summary_lines.remove_at(summary_lines.size() - 1)
	if detail_lines.size() > 0 and detail_lines[detail_lines.size() - 1] == "":
		detail_lines.remove_at(detail_lines.size() - 1)
	var summary_text: String = "\n".join(summary_lines)
	var detail_text: String = "\n".join(detail_lines)
	scars_label.text = summary_text
	scars_label.tooltip_text = summary_text
	_scars_detail_text = detail_text
	if scars_panel != null:
		scars_panel.tooltip_text = summary_text
	# If FAST was selected, keep the FAST countdown state for the round.
	# The label is driven by countdown_requested during the round.
	if not _fast_countdown_active:
		_reset_fast_countdown()
	get_viewport().gui_release_focus()
	_refresh_modal_dimmer()

func _on_scars_panel_gui_input(event: InputEvent) -> void:
	if (event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT) or event.is_action_pressed("ui_accept"):
		_show_scars_detail()
		get_viewport().set_input_as_handled()

func _show_scars_detail() -> void:
	if scars_detail_panel == null or scars_detail_text == null:
		return
	if _scars_detail_text == "":
		return
	scars_detail_panel.show()
	scars_detail_panel.move_to_front()
	scars_detail_text.text = _scars_detail_text
	scars_detail_text.scroll_to_line(0)
	scars_detail_close.grab_focus()
	_set_scars_detail_modal(true)

func _hide_scars_detail() -> void:
	if scars_detail_panel == null:
		return
	scars_detail_panel.visible = false
	_set_scars_detail_modal(false)
	var header: Control = get_node_or_null("HUD/RitualStatusHeader")
	if header != null and header.is_visible_in_tree():
		header.get("scars").grab_focus()
	elif scars_panel != null and scars_panel.is_visible_in_tree():
		scars_panel.grab_focus()

func _on_scars_detail_closed() -> void:
	_play_sfx(&"button_click")
	_hide_scars_detail()

func _set_scars_detail_modal(active: bool) -> void:
	_emit_modal_telemetry("scars_detail", active)
	_refresh_modal_dimmer()

func _refresh_game_over_scars() -> void:
	_refresh_ending_text()

func _refresh_game_over_meta() -> void:
	_refresh_ending_text()

func _refresh_ending_text() -> void:
	if ending_text == null:
		return
	var sections: Array[String] = []
	var title_text: String = _last_finale_title.strip_edges()
	if title_text != "":
		sections.append("[center][b][font_size=32]%s[/font_size][/b][/center]" % title_text)
	if _last_finale_text != "":
		sections.append(_last_finale_text)
	var scars_section: String = _build_ending_scars_section()
	if scars_section != "":
		sections.append(scars_section)
	var meta_section: String = _build_ending_meta_section()
	if meta_section != "":
		sections.append(meta_section)
	if _last_finale_hint != "":
		sections.append("[i]%s[/i]" % _last_finale_hint)
	ending_text.text = "\n\n".join(sections)

func _build_ending_scars_section() -> String:
	if _last_finale_scars.is_empty():
		return ""
	var lines: Array[String] = []
	lines.append(tr("[b]Cicatrici rilevanti:[/b]"))
	for scar_value: Dictionary in _last_finale_scars:
		var scar: Dictionary = scar_value as Dictionary
		var scar_name: String = tr("Cicatrice")
		if scar.has("name"):
			scar_name = str(scar["name"])
		lines.append("- %s" % scar_name)
	return "\n".join(lines)

func _build_ending_meta_section() -> String:
	var lines: Array[String] = []
	if _last_register_ending_key != "":
		lines.append(tr("FINAL: %s") % _get_register_ending_title(_last_register_ending_key))
	var max_pressure: int = _resolve_final_pressure_max()
	lines.append(tr("Pressione massima: %d/%d") % [max_pressure, _get_pressure_max(_escalation_max)])
	if max_pressure >= 6:
		lines.append(tr("La folla ha spinto il percorso oltre il margine."))
	elif max_pressure <= 2:
		lines.append(tr("La pressione è rimasta sotto controllo."))
	if _last_finale_ending_id != "":
		lines.append(tr("ENDING ID: %s") % _last_finale_ending_id)
	if _last_ending_icon_path != "":
		lines.append(tr("ICONA: %s") % _last_ending_icon_path)
	if lines.is_empty():
		return ""
	lines.insert(0, tr("[b]Registro Finale[/b]"))
	return "\n".join(lines)

func _resolve_final_pressure_max() -> int:
	var safe_max: int = _get_pressure_max(_escalation_max)
	var raw_value: Variant = _last_finale_stats.get("max_escalation", _escalation_level)
	return clampi(int(raw_value), 0, safe_max)

func _get_register_ending_title(ending_key: String) -> String:
	match ending_key:
		"ending_corruption":
			return tr("Corruzione")
		"ending_glory":
			return tr("Gloria")
		"ending_scars":
			return tr("Cicatrici")
		"ending_pattern":
			return tr("Pattern")
		_:
			return tr("Fascicolo chiuso")

func _on_push_luck_opened(payload: Dictionary) -> void:
	_reset_sign_feedback()
	var ui_payload: RunUiPayload = RunUiPayloadScript.new()
	ui_payload.phase = RunPhaseContract.PUSH_YOUR_LUCK
	ui_payload.show_push_your_luck = true
	ui_payload.meta = payload
	ui_payload.title = tr("SPINGI LA SORTE")
	ui_payload.subtitle = str(payload.get("subtitle", tr("Il registro è aperto.")))
	ui_payload.body = str(payload.get("body", tr("Incassa la posta o rischiala nel prossimo rilancio.")))
	ui_payload.hint = str(payload.get("hint", tr("La condanna chiude il ciclo senza premio.")))
	ui_payload.footer = str(payload.get("footer", tr("Scegli un atto. La firma è irrevocabile.")))
	ui_payload.choices = ["cashout", "condanna", "double"]
	apply_run_ui_payload(ui_payload)

func _format_push_luck_detail_text(lines: Array[String]) -> String:
	if lines.is_empty():
		return tr("Nessun dettaglio.")
	var visible_lines: Array[String] = []
	var visible_count: int = mini(lines.size(), PUSH_LUCK_DETAILS_MAX_LINES)
	for i: int in range(visible_count):
		visible_lines.append(_compact_push_luck_detail_line(lines[i]))
	if lines.size() > PUSH_LUCK_DETAILS_MAX_LINES:
		var hidden_count: int = lines.size() - PUSH_LUCK_DETAILS_MAX_LINES
		visible_lines.append(tr("+ %d dettagli nel registro.") % hidden_count)
	return "- " + "\n- ".join(visible_lines)

func _compact_push_luck_detail_line(line: String) -> String:
	var trimmed: String = line.strip_edges()
	if trimmed.length() <= PUSH_LUCK_DETAIL_MAX_CHARS:
		return trimmed
	return "%s..." % trimmed.substr(0, PUSH_LUCK_DETAIL_MAX_CHARS - 3).strip_edges()

func _format_push_luck_receipt_text(meta: Dictionary) -> String:
	var stake_glory: int = maxi(int(meta.get("stake_glory", 0)), 0)
	# Gloria is banked only by the quietanza, so the live posta is the run's value.
	return tr("%d GLORIA IN POSTA") % stake_glory

func _format_cashout_note(cashout_glory_delta: int, _cashout_corruption_delta: int, preview: Dictionary = {}) -> String:
	var parts: Array[String] = []
	parts.append(tr("Ottieni +%d Gloria") % maxi(cashout_glory_delta, 0))
	# Corruzione stays hidden: it shapes the Registry's closing, not the player's arithmetic.
	if not preview.is_empty() and not preview.ledger_closed:
		parts.append(tr("Conto +%d Denari") % int(preview.denari))
	parts.append(tr("Una sola arena non fa prova.") if preview.get("short_path", false) else tr("chiudi il registro"))
	return "\n".join(parts)

func _format_double_note(double_next_stake_glory: int, double_pressure_delta: int) -> String:
	return tr("La posta di %d Gloria resta in gioco. Pressione +%d.") % [
		maxi(double_next_stake_glory, 0),
		maxi(double_pressure_delta, 1),
	]

func _format_condanna_note(stake_glory: int) -> String:
	return tr("Perdi la posta di +%d Gloria. Il percorso si chiude.") % maxi(stake_glory, 0)

func _apply_push_luck_payload(payload: RunUiPayload) -> void:
	if push_luck_panel == null:
		return
	_reset_pyl_lock_state()
	_clear_audience_context_overlay()
	_set_bet_modal(false)
	var meta: Dictionary = payload.meta
	if push_luck_title != null:
		push_luck_title.text = str(payload.title if payload.title != "" else tr("SPINGI LA SORTE"))
	if push_luck_info != null:
		# The balance row in the rail already carries Gloria, Denari and the rest.
		push_luck_info.text = ""
		push_luck_info.hide()
		push_luck_title.show()
		push_luck_details.show()
	var doom_text: String = str(meta.get("next_doom", ""))
	var condition_text: String = str(meta.get("condition", ""))
	var pact_text: String = str(meta.get("next_pact", ""))
	var cashout_locked: bool = bool(meta.get("cashout_locked", false))
	var cashout_reason: String = str(meta.get("cashout_lock_reason", ""))
	var double_locked: bool = bool(meta.get("double_locked", false))
	var double_reason: String = str(meta.get("double_lock_reason", ""))
	var choice_note: String = str(meta.get("choice_note", ""))
	var audience_label: String = str(meta.get("audience_label", ""))
	var audience_reason: String = str(meta.get("audience_reason", ""))
	var cashout_modifier_text: String = str(meta.get("cashout_modifier_text", ""))
	var stake_glory: int = maxi(int(meta.get("stake_glory", 0)), 0)
	var cashout_glory_delta: int = maxi(int(meta.get("cashout_glory_delta", 0)), 0)
	var cashout_corruption_delta: int = maxi(int(meta.get("cashout_corruption_delta", 0)), 0)
	var double_next_stake_glory: int = maxi(int(meta.get("double_next_stake_glory", 0)), 0)
	var double_pressure_delta: int = maxi(int(meta.get("double_pressure_delta", 1)), 1)
	var lines: Array[String] = []
	if doom_text != "":
		lines.append(tr("CONDANNA: %s") % doom_text)
	if condition_text != "":
		lines.append(tr("CONDIZIONE: %s") % condition_text)
	if pact_text != "":
		lines.append(tr("PATTO: %s") % pact_text)
	if choice_note != "":
		lines.append(tr("NOTA: %s") % choice_note)
	if cashout_locked and cashout_reason != "":
		lines.append(tr("INCASSO BLOCCATO: %s") % cashout_reason)
	if double_locked and double_reason != "":
		lines.append(tr("RILANCIO BLOCCATO: %s") % double_reason)
	if audience_reason != "":
		lines.append(tr("CONTESTO: %s") % audience_reason)
	if cashout_modifier_text != "":
		lines.append(tr("MODIFICA INCASSO: %s") % cashout_modifier_text)
	if push_luck_details != null:
		push_luck_details.text = _format_push_luck_receipt_text(meta)
		push_luck_details.tooltip_text = _format_push_luck_detail_text(lines)
		var details_panel := push_luck_details.get_parent() as CanvasItem
		if details_panel != null:
			details_panel.visible = true
	if push_luck_audience_label != null:
		push_luck_audience_label.text = audience_label
		push_luck_audience_label.visible = audience_label != ""
		var audience_panel := push_luck_audience_label.get_parent() as CanvasItem
		if audience_panel != null:
			audience_panel.visible = audience_label != ""
	if push_luck_audience_reason != null:
		var state_line: String = str(meta.get("state_line", "")).strip_edges()
		push_luck_audience_reason.text = "%s · %s" % [_format_pressure_label(_escalation_level, _escalation_max), _get_pressure_state_text(_escalation_level)]
		if state_line != "":
			push_luck_audience_reason.text += " · " + state_line
		push_luck_audience_reason.visible = true
	if push_luck_cashout_button != null:
		push_luck_cashout_button.disabled = cashout_locked
		if cashout_locked and cashout_reason != "":
			push_luck_cashout_button.tooltip_text = cashout_reason
		else:
			push_luck_cashout_button.tooltip_text = ""
	if push_luck_cashout_note != null:
		if cashout_locked:
			push_luck_cashout_note.text = _format_lock_note(cashout_reason, tr("Disponibile dopo l'arena in corso."))
			push_luck_cashout_note.visible = true
		else:
			push_luck_cashout_note.text = _format_cashout_note(cashout_glory_delta, cashout_corruption_delta, meta.get("receipt_preview", {}))
			push_luck_cashout_note.visible = true
	# The marchio is the way out only when the crowd or a pact blocks the quietanza.
	if push_luck_condanna_button != null:
		push_luck_condanna_button.visible = cashout_locked
		push_luck_condanna_button.get_parent().visible = cashout_locked
	if push_luck_condanna_note != null:
		push_luck_condanna_note.text = _format_condanna_note(stake_glory)
		push_luck_condanna_note.visible = cashout_locked
	if push_luck_double_button != null:
		push_luck_double_button.disabled = double_locked
		if double_locked and double_reason != "":
			push_luck_double_button.tooltip_text = double_reason
		else:
			push_luck_double_button.tooltip_text = ""
	if push_luck_double_note != null:
		if double_locked:
			push_luck_double_note.text = _format_lock_note(double_reason, tr("Disponibile dopo l'arena in corso."))
			push_luck_double_note.visible = true
		else:
			push_luck_double_note.text = _format_double_note(double_next_stake_glory, double_pressure_delta)
			push_luck_double_note.visible = true
	var receipt: Dictionary = meta.get("receipt_preview", {})
	_bando_receipt_preview = {}
	if not cashout_locked and int(receipt.get("bando_gap", -1)) >= 0:
		_bando_receipt_preview = receipt.duplicate()
		_bando_receipt_preview["arena"] = int(meta.get("arena_index", 0))
	_render_bando_panel()
	_set_push_luck_modal(true)
	_refresh_push_luck_button_visuals()
	push_luck_panel.call("present_payload", meta)

func _on_push_luck_closed() -> void:
	_reset_pyl_lock_state()
	_set_push_luck_modal(false)

func _wire_push_luck_buttons() -> void:
	if push_luck_cashout_button != null:
		var cashout_callable: Callable = Callable(self, "_on_push_luck_cashout_pressed")
		if not push_luck_cashout_button.pressed.is_connected(cashout_callable):
			push_luck_cashout_button.pressed.connect(cashout_callable)
		_wire_sign_preview(push_luck_cashout_button)
	if push_luck_condanna_button != null:
		var condanna_callable: Callable = Callable(self, "_on_push_luck_condanna_pressed")
		if not push_luck_condanna_button.pressed.is_connected(condanna_callable):
			push_luck_condanna_button.pressed.connect(condanna_callable)
		_wire_sign_preview(push_luck_condanna_button)
	if push_luck_double_button != null:
		var double_callable: Callable = Callable(self, "_on_push_luck_double_pressed")
		if not push_luck_double_button.pressed.is_connected(double_callable):
			push_luck_double_button.pressed.connect(double_callable)
		_wire_sign_preview(push_luck_double_button)

func _wire_ritual_advance_buttons() -> void:
	if pact_sealed_advance_button != null:
		ManifestoKit.apply_document(pact_sealed_panel, &"paper")
		for label: Label in [pact_sealed_title, pact_sealed_subtitle]:
			label.get_parent().add_theme_stylebox_override("panel", StyleBoxEmpty.new())
			ManifestoKit.apply_label(label, &"caption" if label == pact_sealed_title else &"body", ManifestoKit.Palette.INK)
			label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
			label.add_theme_constant_override("outline_size", 0)
		var pact_callable: Callable = Callable(self, "_on_pact_ritual_next_pressed")
		if not pact_sealed_advance_button.pressed.is_connected(pact_callable):
			pact_sealed_advance_button.pressed.connect(pact_callable)
		_wire_sign_preview(pact_sealed_advance_button)
	if resolve_ritual_advance_button != null:
		ManifestoKit.apply_judgment(resolve_ritual_panel)
		PixelScene.apply_judgment(resolve_ritual_panel, get_node_or_null("UI_RunRoot/Phase_RESOLUTION/ResolveBackdrop") as TextureRect)
		var resolve_callable: Callable = Callable(self, "_on_resolve_ritual_next_pressed")
		if not resolve_ritual_advance_button.pressed.is_connected(resolve_callable):
			resolve_ritual_advance_button.pressed.connect(resolve_callable)
		_wire_sign_preview(resolve_ritual_advance_button)
	if resolve_ritual_strike_button != null:
		var strike_callable: Callable = Callable(self, "_on_resolve_ritual_strike_pressed")
		if not resolve_ritual_strike_button.pressed.is_connected(strike_callable):
			resolve_ritual_strike_button.pressed.connect(strike_callable)

func _wire_intermediate_choice_buttons() -> void:
	for label: Label in [intermediate_choice_label, intermediate_choice_audience_label]:
		ManifestoKit.apply_document(label.get_parent(), &"ink")
		var inset := StyleBoxEmpty.new()
		inset.content_margin_left = 16
		inset.content_margin_right = 16
		inset.content_margin_top = 8
		inset.content_margin_bottom = 8
		label.get_parent().add_theme_stylebox_override("panel", inset)
		ManifestoKit.apply_label(label, &"title" if label == intermediate_choice_label else &"body")
		if label == intermediate_choice_label:
			label.add_theme_font_size_override("font_size", ManifestoKit.ACTION_COMPACT)
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		label.add_theme_constant_override("outline_size", 0)
	if intermediate_choice_placa_button != null:
		var placa_callable: Callable = Callable(self, "_on_intermediate_choice_placa_pressed")
		if not intermediate_choice_placa_button.pressed.is_connected(placa_callable):
			intermediate_choice_placa_button.pressed.connect(placa_callable)
	if intermediate_choice_provoca_button != null:
		var provoca_callable: Callable = Callable(self, "_on_intermediate_choice_provoca_pressed")
		if not intermediate_choice_provoca_button.pressed.is_connected(provoca_callable):
			intermediate_choice_provoca_button.pressed.connect(provoca_callable)

func _on_intermediate_choice_placa_pressed() -> void:
	if _gesture_choice_locked:
		return
	_set_gesture_choice_selected_state(0)
	_gesture_choice_locked = true
	_apply_decision_lock(
		intermediate_choice_panel,
		[intermediate_choice_placa_button, intermediate_choice_provoca_button],
		null,
		intermediate_choice_placa_button,
		false,
		false
	)
	_play_sfx(&"arena_gesture_placa")
	_impact_at_control(intermediate_choice_placa_button, IMPACT_SAND, 10, 3.0)
	if not _emit_game_event_signal_if_available(&"request_mid_choice_select", [0]):
		_recover_gesture_choice_request_lock()
		return
	_start_gesture_choice_request_watchdog()

func _on_intermediate_choice_provoca_pressed() -> void:
	if _gesture_choice_locked:
		return
	_set_gesture_choice_selected_state(1)
	_gesture_choice_locked = true
	_apply_decision_lock(
		intermediate_choice_panel,
		[intermediate_choice_placa_button, intermediate_choice_provoca_button],
		null,
		intermediate_choice_provoca_button,
		false,
		false
	)
	_play_sfx(&"arena_gesture_provoca")
	_impact_at_control(intermediate_choice_provoca_button, IMPACT_WAX, 26, 10.0)
	if not _emit_game_event_signal_if_available(&"request_mid_choice_select", [1]):
		_recover_gesture_choice_request_lock()
		return
	_start_gesture_choice_request_watchdog()

func _start_gesture_choice_request_watchdog() -> void:
	_gesture_choice_request_sequence_id += 1
	var request_id: int = _gesture_choice_request_sequence_id
	var timer: SceneTreeTimer = get_tree().create_timer(GESTURE_CHOICE_WATCHDOG_SECONDS)
	timer.timeout.connect(Callable(self, "_recover_gesture_choice_request_if_still_open").bind(request_id), CONNECT_ONE_SHOT)

func _recover_gesture_choice_request_if_still_open(request_id: int) -> void:
	if request_id != _gesture_choice_request_sequence_id:
		return
	if not _gesture_choice_locked:
		return
	if intermediate_choice_modal == null or not intermediate_choice_modal.visible:
		return
	_recover_gesture_choice_request_lock()

func _recover_gesture_choice_request_lock() -> void:
	_reset_gesture_choice_state()

func _reset_gesture_choice_state() -> void:
	_gesture_choice_request_sequence_id += 1
	_gesture_choice_locked = false
	_set_gesture_choice_selected_state(-1)
	_reset_decision_surface(
		intermediate_choice_panel,
		[intermediate_choice_placa_button, intermediate_choice_provoca_button],
		null
	)

func _set_gesture_choice_selected_state(selected_index: int) -> void:
	var buttons: Array[Button] = [intermediate_choice_placa_button, intermediate_choice_provoca_button]
	for index: int in range(buttons.size()):
		var button: Button = buttons[index]
		if button == null:
			continue
		var selected: bool = index == selected_index
		button.set_meta(GESTURE_CHOICE_STATE_META, &"selected" if selected else &"normal")
		ManifestoKit.apply_response(button, &"paper" if index == 0 else &"wax", selected)

func _on_push_luck_cashout_pressed() -> void:
	if _pyl_locked:
		return
	_play_sfx(&"registry_receipt_take")
	_pyl_locked = true
	_set_receipt_taken_state(true)
	_apply_decision_lock(push_luck_panel, _collect_pyl_buttons(), push_luck_audience_reason, push_luck_cashout_button)
	_pulse_pyl_panel(Color(0.55, 0.46, 0.28, 1.0))
	if not _emit_game_event_signal_if_available(&"request_pyl_cashout"):
		_recover_pyl_request_lock(tr("Stato: richiesta incasso non disponibile."))
		return
	_start_pyl_request_watchdog()

func _on_push_luck_condanna_pressed() -> void:
	if _pyl_locked:
		return
	_play_sfx(&"registry_condemnation_mark")
	_pyl_locked = true
	_set_condemnation_mark_registered_state(true)
	_apply_decision_lock(push_luck_panel, _collect_pyl_buttons(), push_luck_audience_reason, push_luck_condanna_button)
	_pulse_pyl_panel(Color(0.43, 0.13, 0.11, 1.0))
	if not _emit_game_event_signal_if_available(&"request_pyl_condanna"):
		_recover_pyl_request_lock(tr("Stato: richiesta condanna non disponibile."))
		return
	_start_pyl_request_watchdog()

func _on_push_luck_double_pressed() -> void:
	if _pyl_locked:
		return
	_play_sfx(&"registry_second_incision")
	_pyl_locked = true
	_set_second_incision_sealed_state(true)
	_apply_decision_lock(push_luck_panel, _collect_pyl_buttons(), push_luck_audience_reason, push_luck_double_button)
	_pulse_pyl_panel(Color(0.66, 0.25, 0.12, 1.0))
	if not _emit_game_event_signal_if_available(&"request_pyl_double"):
		_recover_pyl_request_lock(tr("Stato: richiesta rilancio non disponibile."))
		return
	_start_pyl_request_watchdog()

func _start_pyl_request_watchdog() -> void:
	_pyl_request_sequence_id += 1
	var request_id: int = _pyl_request_sequence_id
	var timer: SceneTreeTimer = get_tree().create_timer(1.25)
	timer.timeout.connect(Callable(self, "_recover_pyl_request_if_still_open").bind(request_id), CONNECT_ONE_SHOT)

func _recover_pyl_request_if_still_open(request_id: int) -> void:
	if request_id != _pyl_request_sequence_id:
		return
	if not _pyl_locked:
		return
	if push_luck_modal == null or not push_luck_modal.visible:
		return
	_recover_pyl_request_lock(tr("Stato: richiesta non accettata. Scegli di nuovo."))

func _recover_pyl_request_lock(message: String) -> void:
	_reset_pyl_lock_state()
	if push_luck_audience_reason != null:
		push_luck_audience_reason.text = message
		push_luck_audience_reason.visible = true

func _is_pyl_button(button: Button) -> bool:
	if button == null or push_luck_panel == null:
		return false
	return push_luck_panel == button or push_luck_panel.is_ancestor_of(button)

func _collect_pyl_buttons() -> Array[Button]:
	var buttons: Array[Button] = []
	if push_luck_panel == null:
		return buttons
	var descendants: Array[Node] = push_luck_panel.find_children("*", "Button", true, false)
	for node: Node in descendants:
		var button: Button = node as Button
		if button == null:
			continue
		buttons.append(button)
	return buttons

func _set_pyl_buttons_enabled(enabled: bool) -> void:
	if enabled:
		for button: Button in _pyl_locked_buttons:
			if button == null:
				continue
			button.disabled = false
		_pyl_locked_buttons.clear()
		return
	_pyl_locked_buttons.clear()
	for button: Button in _collect_pyl_buttons():
		if button == null or not button.visible or button.disabled:
			continue
		button.disabled = true
		_pyl_locked_buttons.append(button)

func _pulse_pyl_panel(pulse_color: Color = Color(SIGN_LOCK_DARKEN_RGB, SIGN_LOCK_DARKEN_RGB, SIGN_LOCK_DARKEN_RGB, 1.0)) -> void:
	if push_luck_panel == null:
		return
	if _pyl_lock_feedback_tween != null and _pyl_lock_feedback_tween.is_valid():
		_pyl_lock_feedback_tween.kill()
	var panel_color: Color = push_luck_panel.modulate
	push_luck_panel.modulate = Color(pulse_color.r, pulse_color.g, pulse_color.b, panel_color.a)
	_pyl_lock_feedback_tween = create_tween()
	_pyl_lock_feedback_tween.set_trans(Tween.TRANS_QUAD)
	_pyl_lock_feedback_tween.set_ease(Tween.EASE_OUT)
	_pyl_lock_feedback_tween.tween_property(push_luck_panel, "modulate:r", 1.0, SIGN_LOCK_FEEDBACK_SECONDS)
	_pyl_lock_feedback_tween.parallel().tween_property(push_luck_panel, "modulate:g", 1.0, SIGN_LOCK_FEEDBACK_SECONDS)
	_pyl_lock_feedback_tween.parallel().tween_property(push_luck_panel, "modulate:b", 1.0, SIGN_LOCK_FEEDBACK_SECONDS)

func _reset_pyl_lock_state() -> void:
	if _pyl_lock_feedback_tween != null and _pyl_lock_feedback_tween.is_valid():
		_pyl_lock_feedback_tween.kill()
	if push_luck_panel != null:
		var panel_color: Color = push_luck_panel.modulate
		push_luck_panel.modulate = Color(1.0, 1.0, 1.0, panel_color.a)
	_pyl_locked = false
	_set_receipt_taken_state(false)
	_set_condemnation_mark_registered_state(false)
	_set_second_incision_sealed_state(false)
	_set_pyl_buttons_enabled(true)

func _set_receipt_taken_state(taken: bool) -> void:
	if push_luck_cashout_button == null:
		return
	push_luck_cashout_button.set_meta(RECEIPT_TAKEN_META, taken)
	var trace := push_luck_cashout_button.get_node_or_null("WaxTrace") as TextureRect
	if trace != null:
		trace.visible = taken
	push_luck_cashout_button.add_theme_stylebox_override(
		"disabled",
		RECEIPT_STYLE_PRESSED if taken else RECEIPT_STYLE_DISABLED
	)
	push_luck_cashout_button.add_theme_color_override(
		"font_disabled_color",
		Palette.IVORY if taken else Palette.MUTED
	)
	push_luck_panel.call("refresh_buttons")


func _set_condemnation_mark_registered_state(registered: bool) -> void:
	if push_luck_condanna_button == null:
		return
	push_luck_condanna_button.set_meta(CONDEMNATION_MARK_REGISTERED_META, registered)
	push_luck_condanna_button.add_theme_stylebox_override(
		"disabled",
		CONDEMNATION_MARK_STYLE_REGISTERED if registered else CONDEMNATION_MARK_STYLE_DISABLED
	)
	push_luck_condanna_button.add_theme_color_override(
		"font_disabled_color",
		Palette.IVORY if registered else Palette.MUTED
	)
	push_luck_panel.call("refresh_buttons")


func _set_second_incision_sealed_state(sealed: bool) -> void:
	if push_luck_double_button == null:
		return
	push_luck_double_button.set_meta(SECOND_INCISION_SEALED_META, sealed)
	var trace := push_luck_double_button.get_node_or_null("WaxTrace") as TextureRect
	if trace != null:
		trace.visible = sealed
	push_luck_double_button.add_theme_stylebox_override(
		"disabled",
		SECOND_INCISION_STYLE_SEALED if sealed else SECOND_INCISION_STYLE_DISABLED
	)
	push_luck_double_button.add_theme_color_override(
		"font_disabled_color",
		Palette.IVORY if sealed else Palette.MUTED
	)
	push_luck_panel.call("refresh_buttons")


func _on_bet_win_pressed() -> void:
	_play_sfx(&"cursor_select")
	_emit_intro_bet_request(0)

func _on_bet_fast_pressed() -> void:
	_play_sfx(&"cursor_select")
	_emit_intro_bet_request(1)

func _emit_intro_bet_request(slot_index: int) -> void:
	if not _has_game_event_signal(&"request_place_bet"):
		return
	var bet_ids: PackedStringArray = BetCatalog.level3_bet_ids()
	if slot_index < 0 or slot_index >= bet_ids.size():
		push_error("UIRoot: intro bet slot out of range (%d/%d)" % [slot_index, bet_ids.size()])
		return
	var bet_id: String = bet_ids[slot_index]
	if bet_id == "":
		push_error("UIRoot: intro bet id empty at slot %d" % slot_index)
		return
	_emit_game_event_signal_if_available(&"request_place_bet", [bet_id, 0])

func _on_restart_pressed() -> void:
	_activate_final_dossier_route(restart_button, &"request_end_run_restart")

func _on_retry_pressed() -> void:
	_activate_final_dossier_route(next_bet_button, &"request_end_run_next_bet")

func _request_reset() -> void:
	_set_game_over_modal(false)

	_emit_game_event_signal_if_available(&"request_new_run")
	_hide_scars_detail()
	_refresh_modal_dimmer()

func _request_next_bet() -> void:
	# Legacy next-bet request removed; current flow advances via RunManager level-3 events.
	pass

func _request_retry() -> void:
	_set_game_over_modal(false)
	_emit_game_event_signal_if_available(&"request_retry_run")
	_hide_scars_detail()
	_refresh_modal_dimmer()

func _on_quit_pressed() -> void:
	_activate_final_dossier_route(quit_button, &"request_end_run_quit")

func _handle_fast_countdown(seconds: int) -> void:
	if fast_countdown_label == null:
		return
	if not _fast_countdown_active:
		_stop_fast_blink()
		fast_countdown_label.visible = false
		if fast_countdown_panel != null:
			fast_countdown_panel.visible = false
		return
	if seconds <= 0:
		_reset_fast_countdown()
		return
	fast_countdown_label.visible = true
	if fast_countdown_panel != null:
		fast_countdown_panel.visible = true
	fast_countdown_label.text = "FAST: %ds" % seconds
	if seconds <= 5:
		_start_fast_blink()
	else:
		_stop_fast_blink()
		fast_countdown_label.modulate.a = 1.0

func _start_fast_blink() -> void:
	if fast_blink_timer == null:
		return
	if not fast_blink_timer.is_stopped():
		return
	fast_blink_timer.start()

func _stop_fast_blink() -> void:
	if fast_blink_timer != null and not fast_blink_timer.is_stopped():
		fast_blink_timer.stop()
	if fast_countdown_label != null:
		fast_countdown_label.modulate.a = 1.0

func _on_fast_blink_tick() -> void:
	if fast_countdown_label == null:
		return
	var next_alpha: float = 1.0
	if fast_countdown_label.modulate.a > 0.6:
		next_alpha = 0.2
	fast_countdown_label.modulate.a = next_alpha

func _refresh_runtime_group_cache(log_missing: bool) -> void:
	if _run_manager_port != null:
		_run_manager_port.has_manager()
	if log_missing and (_run_manager_port == null or not _run_manager_port.has_manager()):
		push_error("UI: missing run_manager group node")
	if _run_manager_port != null:
		_arena = _run_manager_port.get_arena()
	if _arena == null:
		_arena = get_tree().get_first_node_in_group("arena")

func _build_bet_buttons(bets: Array[Dictionary]) -> void:
	if bet_buttons_container == null:
		return
	_clear_bet_buttons()
	var add_intro_note: bool = _get_arena_index() <= 1
	var intro_note: String = fmt_system_state("cicatrici registrate; raddoppio continuato")
	var note_used: bool = false
	var first_bet_id: String = ""
	for bet_value: Dictionary in bets:
		var bet: Dictionary = bet_value as Dictionary
		var bet_id: String = str(bet.get("id", ""))
		if bet_id == "":
			continue
		if first_bet_id == "":
			first_bet_id = bet_id
		var extra_note: String = ""
		if add_intro_note and not note_used:
			extra_note = intro_note
			note_used = true
		var option_node: VBoxContainer = _create_bet_option(bet_id, bet, extra_note)
		bet_buttons_container.add_child(option_node)
	if first_bet_id != "":
		_selected_bet_id = first_bet_id
	_refresh_bet_selection_visuals()
	_update_bet_focus_telegraph()

func _safe_load_stylebox(path: String) -> StyleBox:
	if not ResourceLoader.exists(path, "StyleBox"):
		return null
	return load(path) as StyleBox

func _create_bet_option(bet_id: String, bet: Dictionary, extra_note: String) -> VBoxContainer:
	var option_box: VBoxContainer = VBoxContainer.new()
	option_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	option_box.size_flags_vertical = Control.SIZE_EXPAND_FILL
	option_box.custom_minimum_size = Vector2(0, 280)
	option_box.add_theme_constant_override("separation", 10)

	var select_button: Button = _create_bet_button(bet_id, bet, extra_note)
	option_box.add_child(select_button)
	_bet_select_buttons_by_id[bet_id] = select_button
	_bet_buttons.append(select_button)

	var signature_button: Button = _create_signature_button(bet_id)
	option_box.add_child(signature_button)
	_bet_signature_buttons_by_id[bet_id] = signature_button
	_bet_buttons.append(signature_button)

	return option_box

func _create_bet_button(bet_id: String, bet: Dictionary, extra_note: String) -> Button:
	var button: Button = Button.new()
	button.flat = false
	button.focus_mode = Control.FOCUS_ALL
	button.custom_minimum_size = Vector2(0, 230)
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.size_flags_vertical = Control.SIZE_EXPAND_FILL
	button.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	button.add_theme_font_size_override("font_size", 20)
	button.text = _format_bet_button_text(bet_id, bet, extra_note)
	button.alignment = HorizontalAlignment.HORIZONTAL_ALIGNMENT_LEFT
	button.vertical_icon_alignment = VerticalAlignment.VERTICAL_ALIGNMENT_TOP
	button.disabled = false
	button.mouse_filter = Control.MOUSE_FILTER_STOP
	var normal_style: StyleBox = _safe_load_stylebox(BUTTON_STYLE_PRIMARY_NORMAL_PATH)
	var hover_style: StyleBox = _safe_load_stylebox(BUTTON_STYLE_PRIMARY_HOVER_PATH)
	var pressed_style: StyleBox = _safe_load_stylebox(BUTTON_STYLE_PRIMARY_PRESSED_PATH)
	var disabled_style: StyleBox = _safe_load_stylebox(BUTTON_STYLE_PRIMARY_DISABLED_PATH)
	if normal_style != null:
		button.add_theme_stylebox_override("normal", normal_style)
	if hover_style != null:
		button.add_theme_stylebox_override("hover", hover_style)
		button.add_theme_stylebox_override("focus", hover_style)
	if pressed_style != null:
		button.add_theme_stylebox_override("pressed", pressed_style)
	if disabled_style != null:
		button.add_theme_stylebox_override("disabled", disabled_style)
	var pressed_callable: Callable = Callable(self, "_on_bet_choice_pressed").bind(bet_id)
	if not button.pressed.is_connected(pressed_callable):
		button.pressed.connect(pressed_callable)
	_wire_sign_preview(button)
	return button

func _create_signature_button(bet_id: String) -> Button:
	var button: Button = Button.new()
	button.text = tr("FIRMA")
	button.flat = false
	button.focus_mode = Control.FOCUS_ALL
	button.custom_minimum_size = Vector2(0, 48)
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.add_theme_font_size_override("font_size", 18)
	var normal_style: StyleBox = _safe_load_stylebox(BUTTON_STYLE_PRIMARY_NORMAL_PATH)
	var hover_style: StyleBox = _safe_load_stylebox(BUTTON_STYLE_PRIMARY_HOVER_PATH)
	var pressed_style: StyleBox = _safe_load_stylebox(BUTTON_STYLE_PRIMARY_PRESSED_PATH)
	var disabled_style: StyleBox = _safe_load_stylebox(BUTTON_STYLE_PRIMARY_DISABLED_PATH)
	if normal_style != null:
		button.add_theme_stylebox_override("normal", normal_style)
	if hover_style != null:
		button.add_theme_stylebox_override("hover", hover_style)
		button.add_theme_stylebox_override("focus", hover_style)
	if pressed_style != null:
		button.add_theme_stylebox_override("pressed", pressed_style)
	if disabled_style != null:
		button.add_theme_stylebox_override("disabled", disabled_style)
	button.disabled = true
	var pressed_callable: Callable = Callable(self, "_on_bet_signature_pressed").bind(bet_id)
	if not button.pressed.is_connected(pressed_callable):
		button.pressed.connect(pressed_callable)
	_wire_sign_preview(button)
	return button
func _format_bet_button_text(bet_id: String, bet: Dictionary, extra_note: String) -> String:
	var name_text: String = str(bet.get("display_title", bet.get("name", bet_id)))
	var subtitle_text: String = str(bet.get("display_subtitle", ""))
	var condition_text: String = str(bet.get("condition", ""))
	var pact_text: String = str(bet.get("pact", ""))
	var doom_text: String = str(bet.get("doom", ""))
	var archetype_label: String = str(bet.get("archetype_label", ""))
	var lines: Array[String] = []
	if doom_text != "":
		lines.append(tr("CONDANNA: %s") % name_text)
		lines.append(doom_text)
	else:
		lines.append(tr("CONDANNA: %s") % name_text)
	if archetype_label != "":
		lines.append(archetype_label)
	if subtitle_text != "":
		lines.append(subtitle_text)
	if condition_text != "":
		lines.append(tr("CONDIZIONE: %s") % condition_text)
	if pact_text != "":
		lines.append(tr("PATTO: %s") % pact_text)
	if extra_note != "":
		lines.append(tr("NOTA: %s") % extra_note)
	return "\n".join(lines)

func _refresh_bet_selection_visuals() -> void:
	for bet_id_variant: Variant in _bet_select_buttons_by_id.keys():
		var bet_id: String = str(bet_id_variant)
		_set_bet_option_selected(bet_id, bet_id == _selected_bet_id)

func _set_bet_option_selected(bet_id: String, selected: bool) -> void:
	var select_button: Button = _bet_select_buttons_by_id.get(bet_id, null) as Button
	if select_button != null:
		select_button.add_theme_color_override("font_color", Color(0.98, 0.95, 0.9, 1.0) if selected else Color(0.93, 0.91, 0.87, 1.0))
		select_button.add_theme_color_override("font_hover_color", Color(1.0, 0.97, 0.92, 1.0))
		select_button.add_theme_color_override("font_focus_color", Color(1.0, 0.97, 0.92, 1.0))
		select_button.add_theme_color_override("font_pressed_color", Color(0.98, 0.95, 0.9, 1.0))
		select_button.add_theme_constant_override("line_spacing", 6)
	var signature_button: Button = _bet_signature_buttons_by_id.get(bet_id, null) as Button
	if signature_button != null:
		signature_button.disabled = false
		signature_button.modulate = Color(1.0, 1.0, 1.0, 1.0) if selected else Color(1.0, 1.0, 1.0, 0.92)

func _format_lock_note(reason: String, fallback: String) -> String:
	var text: String = reason.strip_edges()
	if text == "":
		text = fallback
	return fmt_system_state(text)

func _extract_ritual_outcome_snapshot(payload: Dictionary) -> Dictionary:
	return {
		"risk_profile": str(payload.get("risk_profile", "")),
		"pressure_mod": float(payload.get("pressure_mod", 0.0)),
		"failure_chance": float(payload.get("failure_chance", 0.0)),
		"outcome_tier": str(payload.get("outcome_tier", "")),
		"condemnation_flag": bool(payload.get("condemnation_flag", false)),
	}

func fmt_register_line(action: String, consequence: String) -> String:
	var action_text: String = action.strip_edges().to_lower()
	if action_text == "":
		action_text = tr("registrato")
	var consequence_text: String = consequence.strip_edges().to_lower()
	if consequence_text == "":
		consequence_text = tr("continuato")
	return tr("Atto registrato: %s. Stato: %s.") % [action_text, consequence_text]

func fmt_system_state(label: String) -> String:
	var text: String = label.strip_edges()
	if text == "":
		return ""
	if not text.ends_with("."):
		text += "."
	return text

func _clear_bet_buttons() -> void:
	_bet_buttons.clear()
	_bet_select_buttons_by_id.clear()
	_bet_signature_buttons_by_id.clear()
	_selected_bet_id = ""
	if bet_buttons_container == null:
		return
	for child in bet_buttons_container.get_children():
		if child is Node:
			child.queue_free()

func _on_bet_failed(can_retry: bool) -> void:
	_set_bet_modal(false)
	_reset_bet_confirmation()
	_reset_fast_countdown()
	_set_game_over_modal(true)
	_set_verdict_mode(false)
	_last_finale_title = tr("PERCORSO FALLITO")
	if can_retry:
		_last_finale_title = tr("PATTO FALLITO")
	_last_finale_text = ""
	_last_finale_scars = []
	_last_finale_ending_id = ""
	_last_finale_seed = 0
	_last_finale_stats = {}
	_last_finale_hint = fmt_system_state(tr("seleziona un'azione"))
	if can_retry:
		_last_finale_hint = fmt_system_state(tr("scommessa rinunciata"))
	_refresh_game_over_scars()
	_refresh_game_over_meta()
	if next_bet_button != null:
		next_bet_button.visible = can_retry
		next_bet_button.text = tr("RIPROVA SCOMMESSA")
	if restart_button != null:
		restart_button.text = tr("NUOVO PERCORSO")
	_reset_fast_countdown()
	var bet_failed_read_buttons: Array[Button] = []
	if restart_button != null:
		bet_failed_read_buttons.append(restart_button)
	if next_bet_button != null and next_bet_button.visible:
		bet_failed_read_buttons.append(next_bet_button)
	if quit_button != null:
		bet_failed_read_buttons.append(quit_button)
	_apply_modal_read_delay(bet_failed_read_buttons)

func _on_bet_choice_pressed(bet_id: String) -> void:
	if bet_id == "":
		return
	_play_sfx(&"cursor_move")
	_selected_bet_id = bet_id
	_refresh_bet_selection_visuals()
	_update_bet_focus_telegraph()
	get_viewport().gui_release_focus()

func _on_bet_signature_pressed(bet_id: String) -> void:
	if bet_id == "":
		return
	_play_sfx(&"cursor_select")
	_selected_bet_id = bet_id
	_refresh_bet_selection_visuals()
	_place_bet(bet_id)

func _on_bet_confirm_pressed() -> void:
	_play_sfx(&"cursor_select")
	_emit_game_event_signal_if_available(&"request_intro_confirm")

func _place_bet(bet_id: String) -> void:
	_selected_bet_id = bet_id
	_reset_fast_countdown()
	_reset_bet_confirmation()
	var sign_buttons: Array[Button] = []
	sign_buttons.append_array(_bet_buttons)
	_apply_decision_lock(_resolve_bet_sign_panel() as Control, sign_buttons, condanna_focus_label)
	_emit_game_event_signal_if_available(&"request_place_bet", [bet_id, 0])

func _apply_decision_lock(panel: Control, buttons: Array[Button], hint_label: Label, selected_button: Button = null, play_feedback_sfx: bool = true, scale_selected: bool = true) -> void:
	for button: Button in buttons:
		if button == null or not button.visible or button.disabled:
			continue
		button.disabled = true
		if selected_button != null:
			button.modulate = Color(1.0, 1.0, 1.0, 1.0) if button == selected_button else Color(1.0, 1.0, 1.0, 0.45)
			button.scale = Vector2(1.025, 1.025) if button == selected_button and scale_selected and not _is_reduced_motion() and not _is_pyl_button(button) else Vector2.ONE
		else:
			button.scale = Vector2.ONE
	if hint_label != null:
		hint_label.text = tr("Stato: scelta acquisita.")
		hint_label.visible = true
	if panel == null:
		return
	if _sign_feedback_tween != null and _sign_feedback_tween.is_valid():
		_sign_feedback_tween.kill()
	var panel_color: Color = panel.modulate
	panel.modulate = Color(SIGN_LOCK_DARKEN_RGB, SIGN_LOCK_DARKEN_RGB, SIGN_LOCK_DARKEN_RGB, panel_color.a)
	if _is_reduced_motion():
		panel.modulate = Color(1.0, 1.0, 1.0, panel_color.a)
		if play_feedback_sfx:
			_play_sign_feedback_sfx_if_available()
		return
	_sign_feedback_tween = create_tween()
	_sign_feedback_tween.set_trans(Tween.TRANS_QUAD)
	_sign_feedback_tween.set_ease(Tween.EASE_OUT)
	_sign_feedback_tween.tween_property(panel, "modulate:r", 1.0, SIGN_LOCK_FEEDBACK_SECONDS)
	_sign_feedback_tween.parallel().tween_property(panel, "modulate:g", 1.0, SIGN_LOCK_FEEDBACK_SECONDS)
	_sign_feedback_tween.parallel().tween_property(panel, "modulate:b", 1.0, SIGN_LOCK_FEEDBACK_SECONDS)
	if play_feedback_sfx:
		_play_sign_feedback_sfx_if_available()

func _reset_decision_surface(panel: Control, buttons: Array[Button], hint_label: Label) -> void:
	for button: Button in buttons:
		if button == null:
			continue
		button.disabled = false
		button.scale = Vector2.ONE
		button.modulate = Color(1.0, 1.0, 1.0, 1.0)
	if hint_label != null:
		hint_label.text = tr("Stato: in attesa di scelta.")
		hint_label.visible = true
	if panel != null:
		var panel_color: Color = panel.modulate
		panel.modulate = Color(1.0, 1.0, 1.0, panel_color.a)
	if not _bet_signature_buttons_by_id.is_empty():
		_refresh_bet_selection_visuals()

func _pre_resolve_tension_boost() -> void:
	if modals_root == null:
		return
	if _is_reduced_motion():
		modals_root.modulate.a = 1.0
		return
	var tween: Tween = create_tween()
	tween.tween_property(modals_root, "modulate:a", 0.85, 0.08)
	tween.tween_property(modals_root, "modulate:a", 1.0, 0.12)

func _resolve_bet_sign_panel() -> CanvasItem:
	if betting_circle != null and betting_circle.visible:
		return betting_circle
	return bet_panel
func _wire_sign_preview(button: Button) -> void:
	if button == null:
		return
	var hover_entered_callable: Callable = Callable(self, "_on_sign_preview_entered").bind(button)
	if not button.mouse_entered.is_connected(hover_entered_callable):
		button.mouse_entered.connect(hover_entered_callable)
	var focus_entered_callable: Callable = Callable(self, "_on_sign_preview_entered").bind(button)
	if not button.focus_entered.is_connected(focus_entered_callable):
		button.focus_entered.connect(focus_entered_callable)
	var hover_exited_callable: Callable = Callable(self, "_on_sign_preview_exited").bind(button)
	if not button.mouse_exited.is_connected(hover_exited_callable):
		button.mouse_exited.connect(hover_exited_callable)
	var focus_exited_callable: Callable = Callable(self, "_on_sign_preview_exited").bind(button)
	if not button.focus_exited.is_connected(focus_exited_callable):
		button.focus_exited.connect(focus_exited_callable)

func _on_sign_preview_entered(button: Button) -> void:
	if button == null or button.disabled or _is_signing:
		return
	_play_sfx(&"button_hover")
	if _is_pyl_button(button) or button == pact_sealed_advance_button or button == resolve_ritual_advance_button:
		button.scale = Vector2.ONE
		return
	if _is_reduced_motion():
		button.scale = Vector2.ONE
		return
	button.pivot_offset = button.size * 0.5
	button.scale = Vector2(SIGN_PREVIEW_SCALE, SIGN_PREVIEW_SCALE)

func _on_sign_preview_exited(button: Button) -> void:
	if button == null:
		return
	button.scale = Vector2.ONE

func begin_sign_feedback(buttons: Array[Button], panel: CanvasItem) -> void:
	if _is_signing:
		return
	_is_signing = true
	_sign_feedback_buttons.clear()
	for button: Button in buttons:
		if button == null:
			continue
		button.disabled = true
		button.scale = Vector2.ONE
		_sign_feedback_buttons.append(button)
	_sign_feedback_panel = panel
	if _sign_feedback_panel != null:
		if _sign_feedback_tween != null and _sign_feedback_tween.is_valid():
			_sign_feedback_tween.kill()
		var panel_color: Color = _sign_feedback_panel.modulate
		_sign_feedback_panel.modulate = Color(SIGN_LOCK_DARKEN_RGB, SIGN_LOCK_DARKEN_RGB, SIGN_LOCK_DARKEN_RGB, panel_color.a)
		if _is_reduced_motion():
			_sign_feedback_panel.modulate = Color(1.0, 1.0, 1.0, panel_color.a)
			_play_sign_feedback_sfx_if_available()
			return
		_sign_feedback_tween = create_tween()
		_sign_feedback_tween.set_trans(Tween.TRANS_QUAD)
		_sign_feedback_tween.set_ease(Tween.EASE_OUT)
		_sign_feedback_tween.tween_property(_sign_feedback_panel, "modulate:r", 1.0, SIGN_LOCK_FEEDBACK_SECONDS)
		_sign_feedback_tween.parallel().tween_property(_sign_feedback_panel, "modulate:g", 1.0, SIGN_LOCK_FEEDBACK_SECONDS)
		_sign_feedback_tween.parallel().tween_property(_sign_feedback_panel, "modulate:b", 1.0, SIGN_LOCK_FEEDBACK_SECONDS)
	_play_sign_feedback_sfx_if_available()

func _play_sign_feedback_sfx_if_available() -> void:
	_play_sfx(&"cursor_select")

func _play_sfx(cue: StringName) -> void:
	var feedback: Node = get_tree().get_first_node_in_group("ritual_feedback")
	if feedback != null:
		feedback.call("play_cue", cue, get_viewport().gui_get_focus_owner())
	var sfx_bus: Node = get_node_or_null("/root/SfxBus")
	if sfx_bus == null or not sfx_bus.has_method("play_cue"):
		return
	sfx_bus.call("play_cue", cue)

func _reset_sign_feedback() -> void:
	if _sign_feedback_tween != null and _sign_feedback_tween.is_valid():
		_sign_feedback_tween.kill()
	if _sign_feedback_panel != null:
		var panel_color: Color = _sign_feedback_panel.modulate
		_sign_feedback_panel.modulate = Color(1.0, 1.0, 1.0, panel_color.a)
	for button: Button in _sign_feedback_buttons:
		if button == null:
			continue
		button.disabled = false
		button.scale = Vector2.ONE
		button.modulate = Color(1.0, 1.0, 1.0, 1.0)
	_sign_feedback_buttons.clear()
	_sign_feedback_panel = null
	_is_signing = false

func _get_bet_name(bet_id: String) -> String:
	if not _bets_by_id.has(bet_id):
		return bet_id
	var bet: Dictionary = _bets_by_id.get(bet_id, {}) as Dictionary
	if bet.is_empty():
		return bet_id
	return str(bet.get("display_title", bet.get("name", bet_id)))

func _apply_modal_read_delay(buttons: Array[Button]) -> void:
	if buttons.is_empty():
		return
	var initial_states: Array[bool] = []
	initial_states.resize(buttons.size())
	for index: int in range(buttons.size()):
		var button: Button = buttons[index]
		initial_states[index] = button.disabled
		button.disabled = true
		button.modulate = Color(1.0, 1.0, 1.0, 0.72)
	await get_tree().create_timer(MIN_MODAL_READ_TIME_SEC).timeout
	for index: int in range(buttons.size()):
		var button: Button = buttons[index]
		var should_disable: bool = initial_states[index]
		if _pyl_locked and _is_pyl_button(button):
			should_disable = true
		button.disabled = should_disable
		button.modulate = Color.WHITE if not should_disable else Color(1.0, 1.0, 1.0, 0.62)
		button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND if not should_disable else Control.CURSOR_ARROW
		if _is_pyl_button(button):
			_apply_push_luck_button_visual(button)
	_focus_first_available(buttons)

func _refresh_push_luck_button_visuals() -> void:
	for button: Button in [push_luck_cashout_button, push_luck_condanna_button, push_luck_double_button]:
		_apply_push_luck_button_visual(button)
	if push_luck_panel != null:
		push_luck_panel.call("refresh_buttons")

func _apply_push_luck_button_visual(button: Button) -> void:
	if button == null:
		return
	var active: bool = button.visible and not button.disabled
	button.modulate = Color.WHITE if active else Color(1.0, 1.0, 1.0, 0.85)
	button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND if active else Control.CURSOR_ARROW
	if button == push_luck_cashout_button:
		var taken: bool = bool(button.get_meta(RECEIPT_TAKEN_META, false))
		button.add_theme_color_override("font_color", Palette.INK)
		button.add_theme_color_override("font_hover_color", Palette.INK)
		button.add_theme_color_override("font_focus_color", Palette.INK)
		button.add_theme_color_override("font_pressed_color", Palette.IVORY)
		button.add_theme_color_override(
			"font_disabled_color",
			Palette.IVORY if taken else Palette.MUTED
		)
		return
	if button == push_luck_condanna_button:
		var registered: bool = bool(button.get_meta(CONDEMNATION_MARK_REGISTERED_META, false))
		button.add_theme_color_override("font_color", Palette.IVORY if active else Palette.MUTED)
		button.add_theme_color_override("font_hover_color", Palette.IVORY)
		button.add_theme_color_override("font_focus_color", Palette.IVORY)
		button.add_theme_color_override("font_pressed_color", Palette.IVORY)
		button.add_theme_color_override(
			"font_disabled_color",
			Palette.IVORY if registered else Palette.MUTED
		)
		return
	if button == push_luck_double_button:
		var sealed: bool = bool(button.get_meta(SECOND_INCISION_SEALED_META, false))
		button.add_theme_color_override("font_color", Palette.IVORY if active else Palette.MUTED)
		button.add_theme_color_override("font_hover_color", Palette.IVORY)
		button.add_theme_color_override("font_focus_color", Palette.IVORY)
		button.add_theme_color_override("font_pressed_color", Palette.IVORY)
		button.add_theme_color_override(
			"font_disabled_color",
			Palette.IVORY if sealed else Palette.MUTED
		)

func _fade_modal(panel: CanvasItem, modal: Control, active: bool, tween: Tween, kind: String = MOTION_KIND_STANDARD) -> Tween:
	if panel == null or modal == null:
		if modal != null:
			modal.visible = active
		if panel != null:
			panel.visible = active
		return tween
	if tween != null and tween.is_valid():
		tween.kill()
	if _is_reduced_motion():
		_restore_panel_motion_base(panel)
		panel.modulate.a = 1.0
		panel.visible = active
		modal.visible = active
		if not active and modal == _current_modal:
			_current_modal = null
		_refresh_modal_dimmer()
		return null
	if active:
		modal.visible = true
		panel.visible = true
		panel.modulate.a = 0.0
		tween = create_tween()
		tween.set_trans(Tween.TRANS_QUAD)
		tween.set_ease(Tween.EASE_OUT)
		var fade_in_seconds: float = ENDING_FADE_IN_SEC if kind == MOTION_KIND_ENDING else FADE_IN_SEC
		if kind == MOTION_KIND_RITUAL:
			fade_in_seconds = 0.32
		tween.tween_property(panel, "modulate:a", 1.0, fade_in_seconds)
	else:
		if not panel.visible:
			modal.visible = false
			return tween
		tween = create_tween()
		tween.set_trans(Tween.TRANS_QUAD)
		tween.set_ease(Tween.EASE_IN)
		var fade_out_seconds: float = ENDING_FADE_OUT_SEC if kind == MOTION_KIND_ENDING else FADE_OUT_SEC
		if kind == MOTION_KIND_RITUAL:
			fade_out_seconds = 0.24
		tween.tween_property(panel, "modulate:a", 0.0, fade_out_seconds)
		tween.tween_callback(Callable(self, "_on_modal_fade_out_complete").bind(panel, modal))
	return tween

func hide_all_modals() -> void:
	if _bet_modal_fade_tween != null and _bet_modal_fade_tween.is_valid():
		_bet_modal_fade_tween.kill()
	if _pact_sealed_modal_fade_tween != null and _pact_sealed_modal_fade_tween.is_valid():
		_pact_sealed_modal_fade_tween.kill()
	if _resolve_ritual_modal_fade_tween != null and _resolve_ritual_modal_fade_tween.is_valid():
		_resolve_ritual_modal_fade_tween.kill()
	if _intermediate_choice_modal_fade_tween != null and _intermediate_choice_modal_fade_tween.is_valid():
		_intermediate_choice_modal_fade_tween.kill()
	if _push_luck_modal_fade_tween != null and _push_luck_modal_fade_tween.is_valid():
		_push_luck_modal_fade_tween.kill()
	if _game_over_modal_fade_tween != null and _game_over_modal_fade_tween.is_valid():
		_game_over_modal_fade_tween.kill()
	if bet_panel != null:
		bet_panel.visible = false
	if bet_modal != null:
		bet_modal.visible = false
	if pact_sealed_panel != null:
		pact_sealed_panel.visible = false
	if pact_sealed_modal != null:
		pact_sealed_modal.visible = false
	if resolve_ritual_panel != null:
		resolve_ritual_panel.visible = false
	if resolve_ritual_modal != null:
		resolve_ritual_modal.visible = false
	_stop_resolution_ritual_interaction()
	if intermediate_choice_panel != null:
		intermediate_choice_panel.visible = false
	if intermediate_choice_modal != null:
		intermediate_choice_modal.visible = false
	if push_luck_panel != null:
		push_luck_panel.visible = false
	if push_luck_modal != null:
		push_luck_modal.visible = false
	if game_over_panel != null:
		game_over_panel.visible = false
	if game_over_modal != null:
		game_over_modal.visible = false
	if scars_detail_panel != null:
		scars_detail_panel.visible = false
	if betting_circle != null:
		betting_circle.visible = false
	_restore_betting_overlay_visual_suppression()
	exit_ending_mode()
	_current_modal = null
	_refresh_modal_dimmer()

func show_modal(modal: Control) -> void:
	hide_all_modals()
	if modal == null:
		return
	modal.visible = true
	modal.move_to_front()
	_current_modal = modal
	_refresh_modal_dimmer()

func _on_modal_fade_out_complete(panel: CanvasItem, modal: Control) -> void:
	if panel != null:
		_restore_panel_motion_base(panel)
		panel.visible = false
		panel.modulate.a = 1.0
	if modal != null:
		modal.visible = false
		if modal == _current_modal:
			_current_modal = null
	_refresh_modal_dimmer()

func _get_panel_motion_base_offsets(control: Control) -> Vector4:
	# Panels are anchored to the screen centre: keep their declared offsets, never an
	# absolute position, so a layout pass or window change cannot strand them.
	if control == null:
		return Vector4.ZERO
	if not control.has_meta(MOTION_BASE_OFFSETS_META):
		control.set_meta(
			MOTION_BASE_OFFSETS_META,
			Vector4(control.offset_left, control.offset_top, control.offset_right, control.offset_bottom)
		)
	return control.get_meta(MOTION_BASE_OFFSETS_META) as Vector4

func _set_panel_motion_shift(control: Control, shift_y: float) -> void:
	if not is_instance_valid(control):
		return
	var base: Vector4 = _get_panel_motion_base_offsets(control)
	control.offset_left = base.x
	control.offset_top = base.y + shift_y
	control.offset_right = base.z
	control.offset_bottom = base.w + shift_y

func _restore_panel_motion_base(panel: CanvasItem) -> void:
	var control: Control = panel as Control
	if control == null:
		return
	if control.has_node("PixelRitualStage"):
		control.get_node("PixelRitualStage").layout()
		return
	_set_panel_motion_shift(control, 0.0)
	control.scale = Vector2.ONE

func _track_presentation_tween(item: CanvasItem, tween: Tween, key: StringName) -> void:
	_release_presentation_tween(item, key)
	tween.bind_node(item)
	item.set_meta(key, tween)
	item.add_to_group("active_presentation_motion")
	tween.finished.connect(_release_presentation_tween.bind(item, key))

func _release_presentation_tween(item: CanvasItem, key: StringName) -> void:
	if not is_instance_valid(item) or not item.has_meta(key):
		return
	var tween: Tween = item.get_meta(key) as Tween
	if tween != null and tween.is_valid():
		tween.kill()
	item.remove_meta(key)

func _play_panel_enter(panel: CanvasItem, _kind: String = MOTION_KIND_STANDARD) -> void:
	if panel == null:
		return
	var control: Control = panel as Control
	if control == null:
		return
	# _fade_modal owns entry opacity; geometry is stable from the first frame.
	_restore_panel_motion_base(control)

func _play_backdrop_enter(modal: Control, kind: String = MOTION_KIND_STANDARD) -> void:
	if modal == null:
		return
	var texture_backdrop: TextureRect = _find_modal_texture_backdrop(modal)
	if texture_backdrop != null:
		if not texture_backdrop.has_meta(BACKDROP_BASE_SCALE_META):
			texture_backdrop.set_meta(BACKDROP_BASE_SCALE_META, texture_backdrop.scale)
		var base_scale: Vector2 = texture_backdrop.get_meta(BACKDROP_BASE_SCALE_META) as Vector2
		if _is_reduced_motion():
			texture_backdrop.scale = base_scale
		else:
			texture_backdrop.pivot_offset = texture_backdrop.size * 0.5
			var start_scale: Vector2 = base_scale * (Vector2(1.018, 1.018) if kind == MOTION_KIND_ENDING else Vector2(1.012, 1.012))
			texture_backdrop.scale = start_scale
			var backdrop_tween: Tween = create_tween()
			_track_presentation_tween(texture_backdrop, backdrop_tween, &"backdrop_enter_tween")
			backdrop_tween.set_trans(Tween.TRANS_SINE)
			backdrop_tween.set_ease(Tween.EASE_OUT)
			backdrop_tween.tween_property(texture_backdrop, "scale", base_scale, 1.15 if kind == MOTION_KIND_ENDING else 0.7)
	var shade: ColorRect = _find_modal_shade(modal)
	if shade == null:
		return
	if not shade.has_meta(BACKDROP_SHADE_ALPHA_META):
		shade.set_meta(BACKDROP_SHADE_ALPHA_META, shade.color.a)
	var base_alpha: float = float(shade.get_meta(BACKDROP_SHADE_ALPHA_META))
	if _is_reduced_motion():
		shade.color.a = base_alpha
		return
	var color: Color = shade.color
	color.a = clamp(base_alpha + (0.03 if kind == MOTION_KIND_ENDING else 0.02), 0.0, 0.86)
	shade.color = color
	var shade_tween: Tween = create_tween()
	_track_presentation_tween(shade, shade_tween, &"shade_enter_tween")
	shade_tween.set_trans(Tween.TRANS_SINE)
	shade_tween.set_ease(Tween.EASE_OUT)
	shade_tween.tween_property(shade, "color:a", base_alpha, 0.9 if kind == MOTION_KIND_ENDING else 0.55)

func _find_modal_texture_backdrop(modal: Control) -> TextureRect:
	var backdrops: Array[Node] = modal.find_children("*Backdrop*", "TextureRect", true, false)
	if backdrops.is_empty():
		backdrops = modal.find_children("*Background*", "TextureRect", true, false)
	for node: Node in backdrops:
		var texture_rect: TextureRect = node as TextureRect
		if texture_rect != null and texture_rect.visible:
			return texture_rect
	return null

func _find_modal_shade(modal: Control) -> ColorRect:
	var shades: Array[Node] = modal.find_children("*Shade*", "ColorRect", true, false)
	for node: Node in shades:
		var shade: ColorRect = node as ColorRect
		if shade != null and shade.visible:
			return shade
	return null

func _set_bet_modal(active: bool) -> void:
	if active:
		show_modal(bet_modal)
	_bet_modal_fade_tween = _fade_modal(bet_panel, bet_modal, active, _bet_modal_fade_tween, MOTION_KIND_STANDARD)
	if active:
		_play_panel_enter(bet_panel, MOTION_KIND_STANDARD)
	_emit_modal_telemetry("bet", active)
	_refresh_modal_dimmer()
	get_viewport().gui_release_focus()
	if active:
		call_deferred("_focus_first_available", _bet_buttons)

func _set_pact_sealed_modal(active: bool) -> void:
	if active:
		show_modal(pact_sealed_modal)
	_pact_sealed_modal_fade_tween = _fade_modal(pact_sealed_panel, pact_sealed_modal, active, _pact_sealed_modal_fade_tween, MOTION_KIND_RITUAL)
	if active:
		_play_backdrop_enter(pact_sealed_modal, MOTION_KIND_RITUAL)
		_play_sfx(&"pickup")
		_play_panel_enter(pact_sealed_panel, MOTION_KIND_RITUAL)
	_emit_modal_telemetry("pact_sealed", active)
	_refresh_modal_dimmer()
	get_viewport().gui_release_focus()
	if active:
		call_deferred("_focus_first_available", [pact_sealed_advance_button])

func _set_resolve_ritual_modal(active: bool) -> void:
	if active:
		show_modal(resolve_ritual_modal)
		_reset_resolution_ritual_interaction()
	else:
		_stop_resolution_ritual_interaction()
	_resolve_ritual_modal_fade_tween = _fade_modal(resolve_ritual_panel, resolve_ritual_modal, active, _resolve_ritual_modal_fade_tween, MOTION_KIND_RITUAL)
	if active:
		_play_backdrop_enter(resolve_ritual_modal, MOTION_KIND_RITUAL)
		_play_sfx(&"cursor_move")
		_play_panel_enter(resolve_ritual_panel, MOTION_KIND_RITUAL)
	_emit_modal_telemetry("resolve_ritual", active)
	_refresh_modal_dimmer()
	get_viewport().gui_release_focus()
	if active:
		call_deferred("_focus_first_available", [resolve_ritual_strike_button, resolve_ritual_advance_button])

func _set_intermediate_choice_modal(active: bool) -> void:
	if not active:
		_reset_gesture_choice_state()
	if active:
		show_modal(intermediate_choice_modal)
	_intermediate_choice_modal_fade_tween = _fade_modal(
		intermediate_choice_panel,
		intermediate_choice_modal,
		active,
		_intermediate_choice_modal_fade_tween,
		MOTION_KIND_RITUAL
	)
	if active:
		_play_backdrop_enter(intermediate_choice_modal, MOTION_KIND_RITUAL)
		_play_sfx(&"cursor_move")
		_play_panel_enter(intermediate_choice_panel, MOTION_KIND_RITUAL)
	_emit_modal_telemetry("intermediate_choice", active)
	_refresh_modal_dimmer()
	get_viewport().gui_release_focus()
	if active:
		call_deferred("_focus_first_available", [intermediate_choice_placa_button, intermediate_choice_provoca_button])

func _set_push_luck_modal(active: bool) -> void:
	if not active:
		_bando_receipt_preview.clear()
		_render_bando_panel()
	if push_luck_panel != null:
		push_luck_panel.call("set_manifesto_active", active)
	if active:
		show_modal(push_luck_modal)
	_push_luck_modal_fade_tween = _fade_modal(push_luck_panel, push_luck_modal, active, _push_luck_modal_fade_tween, MOTION_KIND_RITUAL)
	if active:
		_play_backdrop_enter(push_luck_modal, MOTION_KIND_RITUAL)
		_play_sfx(&"level_up")
		_play_panel_enter(push_luck_panel, MOTION_KIND_RITUAL)
	_emit_modal_telemetry("push_luck", active)
	_refresh_modal_dimmer()
	get_viewport().gui_release_focus()
	if active:
		call_deferred("_focus_first_available", [push_luck_cashout_button, push_luck_condanna_button, push_luck_double_button])

func _set_game_over_modal(active: bool) -> void:
	if active:
		show_modal(game_over_modal)
		_reset_final_dossier_route_interaction()
		_set_final_dossier_state(FINAL_DOSSIER_STATE_OPEN)
	_game_over_modal_fade_tween = _fade_modal(game_over_panel, game_over_modal, active, _game_over_modal_fade_tween, MOTION_KIND_ENDING)
	if active:
		_play_backdrop_enter(game_over_modal, MOTION_KIND_ENDING)
		_play_panel_enter(game_over_panel, MOTION_KIND_ENDING)
		call_deferred("_apply_final_dossier_meta_state", _final_dossier_request_sequence_id)
		enter_ending_mode()
		_emit_modal_telemetry("ending", true)
	else:
		_reset_final_dossier_route_interaction(false)
		_set_final_dossier_state(FINAL_DOSSIER_STATE_OPEN)
		exit_ending_mode()
		_emit_modal_telemetry("ending", false)
	_refresh_modal_dimmer()
	get_viewport().gui_release_focus()
	if active:
		call_deferred("_focus_first_available", [next_bet_button, restart_button, quit_button])

func _focus_first_available(controls: Array) -> void:
	for candidate: Variant in controls:
		var control: Control = candidate as Control
		if control == null or not control.is_visible_in_tree() or control.focus_mode == Control.FOCUS_NONE:
			continue
		var button: BaseButton = control as BaseButton
		if button != null and button.disabled:
			continue
		control.grab_focus()
		return

func _is_reduced_motion() -> bool:
	return SaveManager != null and SaveManager.has_method("get_reduced_motion") and SaveManager.get_reduced_motion()

func _notification(what: int) -> void:
	if what == NOTIFICATION_TRANSLATION_CHANGED and is_node_ready():
		_update_escalation_bar()
		if intermediate_choice_modal != null and intermediate_choice_modal.visible:
			_refresh_gesture_choice_copy()
		# The dossier (and Lauro's strophe) is composed text: rebuild it in the new language.
		if game_over_modal != null and game_over_modal.visible:
			_refresh_verdict_panel()

func _on_run_checkpoint_save_status_changed(failed: bool) -> void:
	_checkpoint_save_failed = failed

func _on_settings_changed(payload: Dictionary) -> void:
	_update_escalation_bar()
	if pact_sealed_modal != null and pact_sealed_modal.visible:
		_apply_character_pact_text()
	if intermediate_choice_panel != null and intermediate_choice_panel.visible:
		_apply_character_gesture_text()
	var reduced_motion: bool = bool(payload.get("reduced_motion", _is_reduced_motion()))
	if not reduced_motion:
		return
	for item: Node in get_tree().get_nodes_in_group("active_presentation_motion"):
		var canvas: CanvasItem = item as CanvasItem
		for key: StringName in [&"panel_enter_tween", &"backdrop_enter_tween", &"shade_enter_tween", &"wax_pip_tween"]:
			_release_presentation_tween(canvas, key)
		if canvas is Control and canvas.has_meta("wax_pip"):
			(canvas as Control).scale = Vector2.ONE
		if canvas.has_meta(MOTION_BASE_OFFSETS_META):
			_restore_panel_motion_base(canvas)
		if canvas is Control and canvas.has_meta(BACKDROP_BASE_SCALE_META):
			(canvas as Control).scale = canvas.get_meta(BACKDROP_BASE_SCALE_META) as Vector2
		if canvas is ColorRect and canvas.has_meta(BACKDROP_SHADE_ALPHA_META):
			(canvas as ColorRect).color.a = float(canvas.get_meta(BACKDROP_SHADE_ALPHA_META))
	if _pressure_pulse_tween != null and _pressure_pulse_tween.is_valid():
		_pressure_pulse_tween.kill()
	if _resolve_ritual_pulse_tween != null and _resolve_ritual_pulse_tween.is_valid():
		_resolve_ritual_pulse_tween.kill()
	if _resolve_ritual_hit_tween != null and _resolve_ritual_hit_tween.is_valid():
		_resolve_ritual_hit_tween.kill()
	if _sign_feedback_tween != null and _sign_feedback_tween.is_valid():
		_sign_feedback_tween.kill()
	if escalation_row != null:
		escalation_row.scale = Vector2.ONE
	if resolve_ritual_strike_button != null:
		resolve_ritual_strike_button.scale = Vector2.ONE
		resolve_ritual_strike_button.modulate = Color.WHITE
	if torch_flicker_player != null:
		torch_flicker_player.stop()

func enter_ending_mode() -> void:
	_ending_mode_active = true
	if hud_root != null:
		hud_root.visible = false
	if scars_panel != null:
		scars_panel.visible = false
	if ending_background != null:
		ending_background.visible = true
	if torch_flicker_overlay != null:
		torch_flicker_overlay.visible = true
	if not _is_reduced_motion() and torch_flicker_player != null and torch_flicker_player.has_animation("flicker"):
		torch_flicker_player.play("flicker")
	if modal_dimmer != null:
		modal_dimmer.visible = false
		modal_dimmer.mouse_filter = Control.MOUSE_FILTER_IGNORE

func exit_ending_mode() -> void:
	_ending_mode_active = false
	if torch_flicker_player != null:
		torch_flicker_player.stop()
	if torch_flicker_overlay != null:
		torch_flicker_overlay.visible = false
	if ending_background != null:
		ending_background.visible = false
	if hud_root != null:
		hud_root.visible = true
	if scars_panel != null:
		scars_panel.visible = true

func _reset_bet_confirmation() -> void:
	_pending_confirm_bet_id = ""
	_reset_sign_feedback()
	if bet_confirm_label != null:
		bet_confirm_label.text = tr("Selezione: -")
	if bet_confirm_row != null:
		bet_confirm_row.visible = false
	if bet_confirm_button != null:
		if _bet_confirm_default_text == "":
			_bet_confirm_default_text = bet_confirm_button.text
		bet_confirm_button.text = _bet_confirm_default_text
		bet_confirm_button.disabled = true
	for button: Button in _bet_buttons:
		button.disabled = false
	if _selected_bet_id == "":
		for bet_id_variant: Variant in _bet_select_buttons_by_id.keys():
			_selected_bet_id = str(bet_id_variant)
			break
	_refresh_bet_selection_visuals()

func _pixel_ritual_visible() -> bool:
	for panel: Control in [pact_sealed_panel, intermediate_choice_panel, resolve_ritual_panel]:
		if panel != null and panel.is_visible_in_tree(): return true
	return false

func _refresh_modal_dimmer() -> void:
	if _pixel_ritual_visible():
		arena_theme_title_panel.hide()
		arena_theme_subtitle_panel.hide()
	if modal_dimmer == null:
		return
	if _ending_mode_active:
		modal_dimmer.visible = false
		modal_dimmer.mouse_filter = Control.MOUSE_FILTER_IGNORE
		return
	var active: bool = false
	if _current_modal != null and is_instance_valid(_current_modal) and _current_modal.visible:
		active = true
	if bet_modal != null and bet_modal.visible:
		active = true
	if betting_circle != null and betting_circle.visible:
		active = true
	if pact_sealed_modal != null and pact_sealed_modal.visible:
		active = true
	if resolve_ritual_modal != null and resolve_ritual_modal.visible:
		active = true
	if intermediate_choice_modal != null and intermediate_choice_modal.visible:
		active = true
	if push_luck_modal != null and push_luck_modal.visible:
		active = true
	if game_over_modal != null and game_over_modal.visible:
		active = true
	if scars_detail_panel != null and scars_detail_panel.visible:
		active = true
	modal_dimmer.visible = active
	modal_dimmer.mouse_filter = Control.MOUSE_FILTER_STOP if active else Control.MOUSE_FILTER_IGNORE
	if hud_top_left_stats_box != null:
		var hide_left_hud: bool = false
		if pact_sealed_modal != null and pact_sealed_modal.visible:
			hide_left_hud = true
		if resolve_ritual_modal != null and resolve_ritual_modal.visible:
			hide_left_hud = true
		if intermediate_choice_modal != null and intermediate_choice_modal.visible:
			hide_left_hud = true
		if push_luck_modal != null and push_luck_modal.visible:
			hide_left_hud = true
		if game_over_modal != null and game_over_modal.visible:
			hide_left_hud = true
		hud_top_left_stats_box.visible = not hide_left_hud

func _apply_betting_overlay_visual_suppression() -> void:
	_clear_betting_transient_overlays()
	if hud_top_left_stats_box != null:
		_betting_overlay_hud_visible_before = hud_top_left_stats_box.visible
		_betting_overlay_hud_visibility_cached = true
		hud_top_left_stats_box.visible = true
		var bet_badge_panel := hud_top_left_stats_box.get_node_or_null("BetBadge") as CanvasItem
		var glory_panel := hud_top_left_stats_box.get_node_or_null("GloryPanel") as CanvasItem
		if bet_badge_panel != null:
			_betting_overlay_bet_badge_visible_before = bet_badge_panel.visible
			bet_badge_panel.visible = false
		if glory_panel != null:
			_betting_overlay_glory_visible_before = glory_panel.visible
			glory_panel.visible = false
		if escalation_row != null:
			escalation_row.visible = true
	if scars_panel != null:
		_betting_overlay_scars_visible_before = scars_panel.visible
		_betting_overlay_scars_visibility_cached = true
	if scars_detail_panel != null:
		scars_detail_panel.visible = false
	if arena_theme_title_panel != null:
		_betting_overlay_theme_title_visible_before = arena_theme_title_panel.visible
	if arena_theme_subtitle_panel != null:
		_betting_overlay_theme_subtitle_visible_before = arena_theme_subtitle_panel.visible
	if arena_theme_title_panel != null or arena_theme_subtitle_panel != null:
		_betting_overlay_theme_visibility_cached = true
	if arena_theme_title_panel != null:
		arena_theme_title_panel.visible = false
	if arena_theme_subtitle_panel != null:
		arena_theme_subtitle_panel.visible = false

func _restore_betting_overlay_visual_suppression() -> void:
	if hud_top_left_stats_box != null and _betting_overlay_hud_visibility_cached:
		var bet_badge_panel := hud_top_left_stats_box.get_node_or_null("BetBadge") as CanvasItem
		var glory_panel := hud_top_left_stats_box.get_node_or_null("GloryPanel") as CanvasItem
		if bet_badge_panel != null:
			bet_badge_panel.visible = _betting_overlay_bet_badge_visible_before
		if glory_panel != null:
			glory_panel.visible = _betting_overlay_glory_visible_before
		hud_top_left_stats_box.visible = _betting_overlay_hud_visible_before
	_betting_overlay_hud_visibility_cached = false
	if scars_panel != null and _betting_overlay_scars_visibility_cached:
		scars_panel.visible = _betting_overlay_scars_visible_before and not _ending_mode_active
	_betting_overlay_scars_visibility_cached = false
	if _betting_overlay_theme_visibility_cached:
		if arena_theme_title_panel != null:
			arena_theme_title_panel.visible = _betting_overlay_theme_title_visible_before
		if arena_theme_subtitle_panel != null:
			arena_theme_subtitle_panel.visible = _betting_overlay_theme_subtitle_visible_before
	_betting_overlay_theme_visibility_cached = false

func _clear_betting_transient_overlays() -> void:
	_sentence_banner_sequence_id += 1
	if sentence_banner != null:
		sentence_banner.visible = false
	_clear_audience_context_overlay()
	if _register_annotation_tween != null and _register_annotation_tween.is_valid():
		_register_annotation_tween.kill()
	if register_blocker != null:
		register_blocker.visible = false
	if _quick_cut_tween != null and _quick_cut_tween.is_valid():
		_quick_cut_tween.kill()
	if quick_cut_blocker != null:
		quick_cut_blocker.visible = false
		quick_cut_blocker.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if _scar_popup_tween != null and _scar_popup_tween.is_valid():
		_scar_popup_tween.kill()
	if scar_popup_panel != null:
		scar_popup_panel.visible = false

func open_bet_circle(bets: Array[Dictionary]) -> void:
	_current_bet_offer = []
	_current_bet_offer.append_array(bets)
	var circle: BettingCircleUI = betting_circle
	if circle == null:
		push_error("SANITY FAIL UI: BetCircle missing")
		return
	circle.set_offers(bets)
	show_modal(circle)
	circle.modulate.a = 1.0
	circle.process_mode = Node.PROCESS_MODE_INHERIT
	circle.mouse_filter = Control.MOUSE_FILTER_STOP
	_apply_betting_overlay_visual_suppression()
	circle.open()
	_set_bet_modal(false)
	_refresh_modal_dimmer()

func _reset_fast_countdown() -> void:
	_selected_bet_id = ""
	_fast_countdown_active = false
	_stop_fast_blink()
	if fast_countdown_label != null:
		fast_countdown_label.visible = false
		if fast_countdown_panel != null:
			fast_countdown_panel.visible = false

func _unhandled_input(event: InputEvent) -> void:
	if scars_detail_panel != null and scars_detail_panel.visible:
		get_viewport().set_input_as_handled()
		return
	if _controls_first_run_active and (not _has_seen_controls) and controls_hint_panel != null and controls_hint_panel.visible:
		var should_dismiss: bool = false
		if event is InputEventKey and event.pressed and not event.echo:
			should_dismiss = true
		elif event is InputEventMouseButton and event.pressed:
			should_dismiss = true
		elif event is InputEventJoypadButton and event.pressed:
			should_dismiss = true
		if should_dismiss:
			_has_seen_controls = true
			_controls_first_run_active = false
			controls_hint_panel.visible = false
	if _handle_resolution_ritual_input(event):
		get_viewport().set_input_as_handled()

func _handle_resolution_ritual_input(event: InputEvent) -> bool:
	if resolve_ritual_modal == null or not resolve_ritual_modal.visible:
		return false
	if _resolve_ritual_strike_count >= RESOLUTION_RITUAL_STRIKES_REQUIRED:
		return false
	var should_strike: bool = false
	if event is InputEventKey:
		if (resolve_ritual_strike_button != null and resolve_ritual_strike_button.has_focus()) or (resolve_ritual_advance_button != null and resolve_ritual_advance_button.has_focus()):
			# The focused Button owns ui_accept. Handling the same key again here
			# would count one physical press as two ritual strikes.
			return false
		var key_event: InputEventKey = event as InputEventKey
		should_strike = key_event.pressed and not key_event.echo and (
			key_event.keycode == KEY_SPACE or key_event.keycode == KEY_ENTER or key_event.keycode == KEY_KP_ENTER
		)
	elif event is InputEventMouseButton:
		var mouse_event: InputEventMouseButton = event as InputEventMouseButton
		should_strike = mouse_event.pressed and mouse_event.button_index == MOUSE_BUTTON_LEFT
	elif event is InputEventJoypadButton:
		var joy_event: InputEventJoypadButton = event as InputEventJoypadButton
		should_strike = joy_event.pressed
	if not should_strike:
		return false
	_on_resolve_ritual_strike_pressed()
	return true
func _req(path: String) -> Node:
	var n: Node = get_node_or_null(path)
	if n == null:
		push_error("UI missing node at path: %s" % path)
	return n

func _get_arena() -> Node:
	if _arena != null and is_instance_valid(_arena):
		return _arena
	_refresh_runtime_group_cache(false)
	if _arena != null and is_instance_valid(_arena):
		return _arena
	return null

func _get_arena_index() -> int:
	if _run_manager_port != null:
		return _run_manager_port.get_arena_index()
	return 0























































func _sync_scars_detail_blocker() -> void:
	get_node("UI_RunRoot/ScarsDetailBlocker").visible = scars_detail_panel.visible

func _input(event: InputEvent) -> void:
	if scars_detail_panel == null or not scars_detail_panel.is_visible_in_tree():
		return
	if event.is_action_pressed("ui_cancel"):
		_hide_scars_detail()
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("ui_focus_next") or event.is_action_pressed("ui_focus_prev"):
		if scars_detail_close.has_focus():
			scars_detail_text.grab_focus()
		else:
			scars_detail_close.grab_focus()
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("ui_up") or event.is_action_pressed("ui_down") or event.is_action_pressed("ui_left") or event.is_action_pressed("ui_right"):
		scars_detail_text.grab_focus()
		var scroll: VScrollBar = scars_detail_text.get_v_scroll_bar()
		if event.is_action_pressed("ui_up"):
			scroll.value -= 32.0
		elif event.is_action_pressed("ui_down"):
			scroll.value += 32.0
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("ui_accept"):
		if scars_detail_close.has_focus():
			_on_scars_detail_closed()
		get_viewport().set_input_as_handled()

func _apply_manifesto_print() -> void:
	# Atto a stampa, package 4: dossier type, HUD counters and Scars detail.
	# Object skins (seal, threshold, dossier paper) and node paths stay put.
	for path: String in ["HUD/CrowdFavorPanel", "HUD/BandoPanel"]:
		var counter := get_node_or_null(path) as Control
		if counter == null:
			continue
		var stem: String = path.get_file().trim_suffix("Panel")
		var vbox: Node = counter.get_node("%sVBox" % stem)
		ManifestoKit.apply_title(vbox.get_node("%sTitle" % stem) as Label)
		vbox.get_node("%sTitle" % stem).add_theme_font_size_override("font_size", ManifestoKit.ACTION_COMPACT)
		ManifestoKit.apply_meter(vbox.get_node("%sBar" % stem) as ProgressBar)
		ManifestoKit.apply_body(vbox.get_node("%sBody" % stem) as Label)
		vbox.get_node("%sBody" % stem).add_theme_font_size_override("font_size", ManifestoKit.SERVICE_SIZE)
		ManifestoKit.apply_muted(vbox.get_node("%sNote" % stem) as Label)
	for label: Label in [escalation_label, pressure_state_label]:
		if label != null:
			ManifestoKit.apply_body(label)
			label.add_theme_font_size_override("font_size", 16)
	_build_balance_row()
	if scars_label != null:
		ManifestoKit.apply_body(scars_label)
	var scars_scroll := get_node_or_null("HUD/ScarsPanel/ScarsVBox/ScarsScroll") as ScrollContainer
	if scars_scroll != null:
		ManifestoKit.apply_scroll(scars_scroll)
	if scar_popup != null:
		ManifestoKit.apply_rich_text(scar_popup, Palette.IVORY)
	if scars_detail_panel != null:
		ManifestoKit.apply_panel(scars_detail_panel, &"ink")
		var title := scars_detail_panel.get_node_or_null("ScarsDetailVBox/ScarsDetailTitlePanel/ScarsDetailTitle") as Label
		if title != null:
			ManifestoKit.apply_title(title)
		var sheet := scars_detail_panel.get_node_or_null("ScarsDetailVBox/ScarsDetailTextPanel") as Control
		if sheet != null:
			ManifestoKit.apply_inset(sheet)
		if scars_detail_text != null:
			ManifestoKit.apply_rich_text(scars_detail_text, Palette.INK)
			ManifestoKit.apply_scrollbar(scars_detail_text.get_v_scroll_bar())
		if scars_detail_close != null:
			ManifestoKit.apply_secondary_button(scars_detail_close)
	# Dossier body: same reading type as the Registry; pigments by state.
	# All reading heads now share the regular, non-condensed face of the arena.
	for label: Label in [verdict_header, verdict_outcome, verdict_charge_label]:
		if label != null:
			label.add_theme_font_override("font", ManifestoKit.DISPLAY_FONT)
			label.add_theme_constant_override("outline_size", 0)
	# The title takes the kit display face like every Manifesto surface
	# (size before face). The outcome keeps its scene face: overriding it
	# still makes Godot 4.7.2 fail shaping (fd null) on the posta commands.
	if verdict_header != null:
		verdict_header.add_theme_font_size_override("font_size", ManifestoKit.TITLE_LARGE)
		verdict_header.add_theme_font_override("font", ManifestoKit.DISPLAY_FONT)
	if verdict_sentence_label != null:
		verdict_sentence_label.add_theme_font_override("font", ManifestoKit.BODY_FONT)
		verdict_sentence_label.add_theme_constant_override("outline_size", 0)
	for rich_label: RichTextLabel in [verdict_pacts_text, verdict_condanne_text, ending_text]:
		if rich_label != null:
			for font_role: String in ["normal_font", "bold_font", "italics_font", "bold_italics_font"]:
				rich_label.add_theme_font_override(font_role, ManifestoKit.BODY_FONT)
			rich_label.add_theme_constant_override("outline_size", 0)
			ManifestoKit.apply_scrollbar(rich_label.get_v_scroll_bar())
	if verdict_crowd_text != null:
		verdict_crowd_text.add_theme_font_override("font", ManifestoKit.BODY_FONT)
		verdict_crowd_text.add_theme_constant_override("outline_size", 0)
	_apply_final_dossier_palette()
