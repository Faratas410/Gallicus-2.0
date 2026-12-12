class_name RunState
extends RefCounted

const CampaignDialogues = preload("res://scripts/content/campaign_dialogues.gd")

var run_seed: int = 0
var arena_index: int = 0
var escalation_level: int = 0
var active_bet_id: StringName = &""
var risk_profile: StringName = &""
var risk_profiles: Array[StringName] = []
var scars: Array = []
var scars_history: Array[StringName] = []
var bets_history: Array[StringName] = []
var pacts_log: Array = []
var cashouts: int = 0
var doubles: int = 0
var max_escalation: int = 0
var arenas_cleared: int = 0
var audience_score: int = 0
var audience_pressure: int = 0
var audience_pressure_peak: int = 0
var refuse_cashout_count_this_run: int = 0
var last_action_was_rilancio: bool = false
var run_is_over: bool = false
var is_hunted_by_crowd: bool = false
var last_signed_pact_id: StringName = &""
var risky_choice_made_recently: bool = false
var irreversible_bet_scar_registered: bool = false
var refused_closure_scar_registered: bool = false
var risk_threshold_scar_registered: bool = false
var last_scar_arena_index: int = -1000

var bet_chain_level: int = 1
var current_bet_id: String = ""
var scars_payload: Array[Dictionary] = []
var level3_reward_tier: int = 1
var level3_next_loss_adverse_cost: int = 0
var level3_target_arenas: int = 0
var level3_min_cashout_arenas: int = 5
var cashout_lock_remaining: int = 0
var last_selected_bet_id: StringName = &""
var last_bet_offers: Array[StringName] = []
var last_risk_profile: StringName = &""
var level3_current_offer: Array[Dictionary] = []
var special_arena_index: int = 0
var special_arena_id: StringName = &""
var special_arena_active: bool = false
var special_arena_effect_applied: bool = false
var arena_theme_id: StringName = &"ARENA_WAX_SEAL"
var level3_cashouts: int = 0
var level3_doubles: int = 0
var level3_bets_used: Array[StringName] = []
var level3_max_escalation: int = 0
var level3_cashout_streak: int = 0
var level3_cashout_streak_max: int = 0
var level3_cashed_after_high_escalation: bool = false
var scar_heal_multiplier: float = 1.0
var scar_avoidance_cooldown_multiplier: float = 1.0
var scar_avoidance_speed_multiplier: float = 1.0
var push_luck_cashouts: int = 0
var push_luck_doubles: int = 0
var max_push_luck_chain: int = 1
var post_bet_pending_bet_id: StringName = &""
var post_bet_sequence_id: int = 0
var intermediate_pending_bet_id: StringName = &""
var intermediate_double_disabled_once: bool = false
var intermediate_bonus_tier: int = 0
var intermediate_choice_note: String = ""
var intermediate_loss_penalty_pending: bool = false
var signature_echo_bonus_pending: int = 0
var signature_echo_note: String = ""
var provoke_armed: bool = false
var failed_high_risk_bets: int = 0
var run_end_reason: String = ""
var run_end_public_reason: String = ""
var run_finale_emitted: bool = false
var registry_silence_evaluated: bool = false
var registry_silence_active: bool = false
var condanne_this_run: Array[StringName] = []
var last_audience_context_line: String = ""
var forced_ending_id: StringName = &""
var forced_next_pact_archetype: StringName = &""
var special_arena_cashout_lock_reason: String = ""
var seen_by_crowd_before_run: bool = false
var run_start_time_msec: int = 0
# Playtime inside this percorso (focused window, outside menu and dossier),
# kept across resumes for the local session log.
var active_msec: int = 0
var _fractional_msec := 0.0
var run_save_flow_step: StringName = &""
var run_save_flow_bet_id: StringName = &""
var glory: int = 0
# Gloria in posta: grows with each held seal, banked only by the quietanza.
var stake_glory: int = 0
# Pact and gesture decisions read as exposure or restraint for the campaign signature.
var risky_decisions: int = 0
var safe_decisions: int = 0
# Scambi con la gradinata: the crowd's shown intent and the exchange reached in
# this arena ("" and 0 outside the gesture), plus the percorso's tallies.
var crowd_intent: String = ""
var crowd_exchange_index: int = 0
var crowd_arena_challenges: int = 0
var crowd_exchange_challenges: int = 0
var crowd_exchange_bows: int = 0
var crowd_triumphs: int = 0
var crowd_riots: int = 0
# Vessa's banco: an insured posta for the next broken seal, and the Denari
# this percorso paid into or took from the persistent ledger.
var banco_insured: bool = false
var ledger_earned: int = 0
var ledger_lost: int = 0
var seat_case_deferred: bool = false
var seat_inquiry_deferred: bool = false
var seat_copy_deferred: bool = false
# This percorso's first arena recalls where the seat annotation went (once per campaign).
var seat_copy_echo: bool = false
var campaign_gesture_echo_slot: int = -1
# Campaign scenes dismissed at this percorso's entry: a seat step recall opens
# only an entry that has not told another scene yet.
var campaign_scenes_heard: Array[String] = []
# Orvo's bando for this percorso: bank at least `bando_quota` Gloria by arena
# `bando_deadline`. Status: open, closed, lapsed (deadline passed), missed.
var bando_quota: int = 0
var bando_deadline: int = 0
var bando_status: String = ""
# Set when the percorso closes in a loss while the bando was still open (Non abbastanza).
var bando_reachable_at_close: bool = false
# The chain: seals held in a row this percorso; a broken seal resets it.
var seal_chain: int = 0
# The longest chain of the percorso: Lauro sings it in the gesta.
var seal_chain_peak: int = 0
# A Segno can be shown to the stands once per percorso to save a cracking seal.
var scar_shown_this_run: bool = false
var corruption: int = 0
var scar_double_count: int = 0
var scar_pact_count: int = 0
var volatility: int = 0
var scar_rng_state: int = 0
var scar_roll_index: int = 0
var last_pact_corruption_arena_index: int = -1
var last_pact_corruption_bet_id: StringName = &""
var escalation_threshold_3_fired: bool = false
var escalation_threshold_5_fired: bool = false
var escalation_threshold_7_fired: bool = false

# Retain the fraction between frames. Only complete milliseconds cross a save.
func count_active_time(delta: float) -> void:
	var elapsed := _fractional_msec + maxf(delta, 0.0) * 1000.0
	var whole := floori(elapsed)
	active_msec += whole
	_fractional_msec = elapsed - whole

func reset() -> void:
	run_seed = 0
	arena_index = 0
	escalation_level = 0
	active_bet_id = &""
	risk_profile = &""
	risk_profiles = []
	scars = []
	scars_history = []
	bets_history = []
	pacts_log = []
	cashouts = 0
	doubles = 0
	max_escalation = 0
	arenas_cleared = 0
	audience_score = 0
	audience_pressure = 0
	audience_pressure_peak = 0
	refuse_cashout_count_this_run = 0
	last_action_was_rilancio = false
	run_is_over = false
	is_hunted_by_crowd = false
	last_signed_pact_id = &""
	risky_choice_made_recently = false
	irreversible_bet_scar_registered = false
	refused_closure_scar_registered = false
	risk_threshold_scar_registered = false
	last_scar_arena_index = -1000

	bet_chain_level = 1
	current_bet_id = ""
	scars_payload = []
	level3_reward_tier = 1
	level3_next_loss_adverse_cost = 0
	level3_target_arenas = 0
	level3_min_cashout_arenas = 5
	cashout_lock_remaining = 0
	last_selected_bet_id = &""
	last_bet_offers = []
	last_risk_profile = &""
	level3_current_offer = []
	special_arena_index = 0
	special_arena_id = &""
	special_arena_active = false
	special_arena_effect_applied = false
	arena_theme_id = &"ARENA_WAX_SEAL"
	level3_cashouts = 0
	level3_doubles = 0
	level3_bets_used = []
	level3_max_escalation = 0
	level3_cashout_streak = 0
	level3_cashout_streak_max = 0
	level3_cashed_after_high_escalation = false
	scar_heal_multiplier = 1.0
	scar_avoidance_cooldown_multiplier = 1.0
	scar_avoidance_speed_multiplier = 1.0
	push_luck_cashouts = 0
	push_luck_doubles = 0
	max_push_luck_chain = 1
	post_bet_pending_bet_id = &""
	post_bet_sequence_id = 0
	intermediate_pending_bet_id = &""
	intermediate_double_disabled_once = false
	intermediate_bonus_tier = 0
	intermediate_choice_note = ""
	intermediate_loss_penalty_pending = false
	signature_echo_bonus_pending = 0
	signature_echo_note = ""
	provoke_armed = false
	failed_high_risk_bets = 0
	run_end_reason = ""
	run_end_public_reason = ""
	run_finale_emitted = false
	registry_silence_evaluated = false
	registry_silence_active = false
	condanne_this_run = []
	last_audience_context_line = ""
	forced_ending_id = &""
	forced_next_pact_archetype = &""
	special_arena_cashout_lock_reason = ""
	seen_by_crowd_before_run = false
	run_start_time_msec = 0
	active_msec = 0
	_fractional_msec = 0.0
	run_save_flow_step = &""
	run_save_flow_bet_id = &""
	glory = 0
	stake_glory = 0
	risky_decisions = 0
	safe_decisions = 0
	crowd_intent = ""
	crowd_exchange_index = 0
	crowd_arena_challenges = 0
	crowd_exchange_challenges = 0
	crowd_exchange_bows = 0
	crowd_triumphs = 0
	crowd_riots = 0
	banco_insured = false
	ledger_earned = 0
	ledger_lost = 0
	seat_case_deferred = false
	seat_inquiry_deferred = false
	seat_copy_deferred = false
	seat_copy_echo = false
	campaign_gesture_echo_slot = -1
	campaign_scenes_heard = []
	bando_quota = 0
	bando_deadline = 0
	bando_status = ""
	bando_reachable_at_close = false
	seal_chain = 0
	seal_chain_peak = 0
	scar_shown_this_run = false
	corruption = 0
	scar_double_count = 0
	scar_pact_count = 0
	volatility = 0
	scar_rng_state = 0
	scar_roll_index = 0
	last_pact_corruption_arena_index = -1
	last_pact_corruption_bet_id = &""
	escalation_threshold_3_fired = false
	escalation_threshold_5_fired = false
	escalation_threshold_7_fired = false

func to_dict() -> Dictionary:
	return {
		"run_seed": run_seed,
		"arena_index": arena_index,
		"escalation_level": escalation_level,
		"active_bet_id": String(active_bet_id),
		"risk_profile": String(risk_profile),
		"risk_profiles": _serialize_stringname_array(risk_profiles),
		"scars_history": _serialize_stringname_array(scars_history),
		"bets_history": _serialize_stringname_array(bets_history),
		"cashouts": cashouts,
		"doubles": doubles,
		"max_escalation": max_escalation,
		"arenas_cleared": arenas_cleared,
		"audience_score": audience_score,
		"audience_pressure": audience_pressure,
		"audience_pressure_peak": audience_pressure_peak,
		"refuse_cashout_count_this_run": refuse_cashout_count_this_run,
		"last_action_was_rilancio": last_action_was_rilancio,
		"run_is_over": run_is_over,
		"is_hunted_by_crowd": is_hunted_by_crowd,
		"last_signed_pact_id": String(last_signed_pact_id),
		"risky_choice_made_recently": risky_choice_made_recently,
		"irreversible_bet_scar_registered": irreversible_bet_scar_registered,
		"refused_closure_scar_registered": refused_closure_scar_registered,
		"risk_threshold_scar_registered": risk_threshold_scar_registered,
		"last_scar_arena_index": last_scar_arena_index,
		"bet_chain_level": bet_chain_level,
		"current_bet_id": current_bet_id,
		"level3_reward_tier": level3_reward_tier,
		"level3_next_loss_adverse_cost": level3_next_loss_adverse_cost,
		"level3_target_arenas": level3_target_arenas,
		"level3_min_cashout_arenas": level3_min_cashout_arenas,
		"cashout_lock_remaining": cashout_lock_remaining,
		"last_selected_bet_id": String(last_selected_bet_id),
		"last_bet_offers": _serialize_stringname_array(last_bet_offers),
		"last_risk_profile": String(last_risk_profile),
		"special_arena_index": special_arena_index,
		"special_arena_id": String(special_arena_id),
		"special_arena_active": special_arena_active,
		"special_arena_effect_applied": special_arena_effect_applied,
		"arena_theme_id": String(arena_theme_id),
		"level3_cashouts": level3_cashouts,
		"level3_doubles": level3_doubles,
		"level3_bets_used": _serialize_stringname_array(level3_bets_used),
		"level3_max_escalation": level3_max_escalation,
		"level3_cashout_streak": level3_cashout_streak,
		"level3_cashout_streak_max": level3_cashout_streak_max,
		"level3_cashed_after_high_escalation": level3_cashed_after_high_escalation,
		"scar_heal_multiplier": scar_heal_multiplier,
		"scar_avoidance_cooldown_multiplier": scar_avoidance_cooldown_multiplier,
		"scar_avoidance_speed_multiplier": scar_avoidance_speed_multiplier,
		"push_luck_cashouts": push_luck_cashouts,
		"push_luck_doubles": push_luck_doubles,
		"max_push_luck_chain": max_push_luck_chain,
		"post_bet_pending_bet_id": String(post_bet_pending_bet_id),
		"post_bet_sequence_id": post_bet_sequence_id,
		"intermediate_pending_bet_id": String(intermediate_pending_bet_id),
		"intermediate_double_disabled_once": intermediate_double_disabled_once,
		"intermediate_bonus_tier": intermediate_bonus_tier,
		"intermediate_choice_note": intermediate_choice_note,
		"intermediate_loss_penalty_pending": intermediate_loss_penalty_pending,
		"signature_echo_bonus_pending": signature_echo_bonus_pending,
		"signature_echo_note": signature_echo_note,
		"provoke_armed": provoke_armed,
		"failed_high_risk_bets": failed_high_risk_bets,
		"run_end_reason": run_end_reason,
		"run_end_public_reason": run_end_public_reason,
		"run_finale_emitted": run_finale_emitted,
		"registry_silence_evaluated": registry_silence_evaluated,
		"registry_silence_active": registry_silence_active,
		"condanne_this_run": _serialize_stringname_array(condanne_this_run),
		"last_audience_context_line": last_audience_context_line,
		"forced_ending_id": String(forced_ending_id),
		"forced_next_pact_archetype": String(forced_next_pact_archetype),
		"special_arena_cashout_lock_reason": special_arena_cashout_lock_reason,
		"seen_by_crowd_before_run": seen_by_crowd_before_run,
		"run_start_time_msec": run_start_time_msec,
		"active_msec": active_msec,
		"run_save_flow_step": String(run_save_flow_step),
		"run_save_flow_bet_id": String(run_save_flow_bet_id),
		"glory": glory,
		"stake_glory": stake_glory,
		"risky_decisions": risky_decisions,
		"safe_decisions": safe_decisions,
		"crowd_intent": crowd_intent,
		"crowd_exchange_index": crowd_exchange_index,
		"crowd_arena_challenges": crowd_arena_challenges,
		"crowd_exchange_challenges": crowd_exchange_challenges,
		"crowd_exchange_bows": crowd_exchange_bows,
		"crowd_triumphs": crowd_triumphs,
		"crowd_riots": crowd_riots,
		"banco_insured": banco_insured,
		"ledger_earned": ledger_earned,
		"ledger_lost": ledger_lost,
		"seat_case_deferred": seat_case_deferred,
		"seat_inquiry_deferred": seat_inquiry_deferred,
		"seat_copy_deferred": seat_copy_deferred,
		"seat_copy_echo": seat_copy_echo,
		"campaign_gesture_echo_slot": campaign_gesture_echo_slot,
		"campaign_scenes_heard": campaign_scenes_heard.duplicate(),
		"bando_quota": bando_quota,
		"bando_deadline": bando_deadline,
		"bando_status": bando_status,
		"seal_chain": seal_chain,
		"seal_chain_peak": seal_chain_peak,
		"scar_shown_this_run": scar_shown_this_run,
		"corruption": corruption,
		"scar_double_count": scar_double_count,
		"scar_pact_count": scar_pact_count,
		"volatility": volatility,
		# Godot JSON numbers round through float64; preserve all 64 RNG bits.
		"scar_rng_state": str(scar_rng_state),
		"scar_roll_index": scar_roll_index,
		"last_pact_corruption_arena_index": last_pact_corruption_arena_index,
		"last_pact_corruption_bet_id": String(last_pact_corruption_bet_id),
		"escalation_threshold_3_fired": escalation_threshold_3_fired,
		"escalation_threshold_5_fired": escalation_threshold_5_fired,
		"escalation_threshold_7_fired": escalation_threshold_7_fired,
	}

func from_dict(d: Dictionary) -> void:
	run_seed = int(d.get("run_seed", 0))
	arena_index = int(d.get("arena_index", 0))
	escalation_level = int(d.get("escalation_level", 0))
	active_bet_id = StringName(str(d.get("active_bet_id", "")))
	risk_profile = _normalize_risk_profile_id(StringName(str(d.get("risk_profile", d.get("enemy_profile", "")))))
	risk_profiles = _parse_risk_profile_array(d.get("risk_profiles", d.get("enemy_profiles", [])) as Array)
	scars_history = _parse_stringname_array(d.get("scars_history", []) as Array)
	bets_history = _parse_stringname_array(d.get("bets_history", []) as Array)
	cashouts = int(d.get("cashouts", 0))
	doubles = int(d.get("doubles", 0))
	max_escalation = int(d.get("max_escalation", 0))
	arenas_cleared = int(d.get("arenas_cleared", 0))
	audience_score = int(d.get("audience_score", 0))
	audience_pressure = int(d.get("audience_pressure", 0))
	audience_pressure_peak = int(d.get("audience_pressure_peak", 0))
	refuse_cashout_count_this_run = int(d.get("refuse_cashout_count_this_run", 0))
	last_action_was_rilancio = bool(d.get("last_action_was_rilancio", false))
	run_is_over = bool(d.get("run_is_over", false))
	is_hunted_by_crowd = bool(d.get("is_hunted_by_crowd", false))
	last_signed_pact_id = StringName(str(d.get("last_signed_pact_id", "")))
	risky_choice_made_recently = bool(d.get("risky_choice_made_recently", false))
	irreversible_bet_scar_registered = bool(d.get("irreversible_bet_scar_registered", false))
	refused_closure_scar_registered = bool(d.get("refused_closure_scar_registered", false))
	risk_threshold_scar_registered = bool(d.get("risk_threshold_scar_registered", false))
	last_scar_arena_index = int(d.get("last_scar_arena_index", -1000))
	bet_chain_level = int(d.get("bet_chain_level", 1))
	current_bet_id = str(d.get("current_bet_id", ""))
	level3_reward_tier = int(d.get("level3_reward_tier", 1))
	level3_next_loss_adverse_cost = int(d.get("level3_next_loss_adverse_cost", d.get("level3_next_loss_hp_penalty", 0)))
	level3_target_arenas = int(d.get("level3_target_arenas", 0))
	level3_min_cashout_arenas = int(d.get("level3_min_cashout_arenas", 5))
	cashout_lock_remaining = int(d.get("cashout_lock_remaining", 0))
	last_selected_bet_id = StringName(str(d.get("last_selected_bet_id", "")))
	last_bet_offers = _parse_stringname_array(d.get("last_bet_offers", []) as Array)
	last_risk_profile = _normalize_risk_profile_id(StringName(str(d.get("last_risk_profile", d.get("last_enemy_profile", "")))))
	special_arena_index = int(d.get("special_arena_index", 0))
	special_arena_id = StringName(str(d.get("special_arena_id", "")))
	special_arena_active = bool(d.get("special_arena_active", false))
	special_arena_effect_applied = bool(d.get("special_arena_effect_applied", false))
	arena_theme_id = StringName(str(d.get("arena_theme_id", "ARENA_WAX_SEAL")))
	level3_cashouts = int(d.get("level3_cashouts", 0))
	level3_doubles = int(d.get("level3_doubles", 0))
	level3_bets_used = _parse_stringname_array(d.get("level3_bets_used", []) as Array)
	level3_max_escalation = int(d.get("level3_max_escalation", 0))
	level3_cashout_streak = int(d.get("level3_cashout_streak", 0))
	level3_cashout_streak_max = int(d.get("level3_cashout_streak_max", 0))
	level3_cashed_after_high_escalation = bool(d.get("level3_cashed_after_high_escalation", false))
	scar_heal_multiplier = float(d.get("scar_heal_multiplier", 1.0))
	scar_avoidance_cooldown_multiplier = float(d.get("scar_avoidance_cooldown_multiplier", d.get("scar_dodge_cooldown_multiplier", 1.0)))
	scar_avoidance_speed_multiplier = float(d.get("scar_avoidance_speed_multiplier", d.get("scar_dodge_speed_multiplier", 1.0)))
	push_luck_cashouts = int(d.get("push_luck_cashouts", 0))
	push_luck_doubles = int(d.get("push_luck_doubles", 0))
	max_push_luck_chain = int(d.get("max_push_luck_chain", 1))
	post_bet_pending_bet_id = StringName(str(d.get("post_bet_pending_bet_id", "")))
	post_bet_sequence_id = int(d.get("post_bet_sequence_id", 0))
	intermediate_pending_bet_id = StringName(str(d.get("intermediate_pending_bet_id", "")))
	intermediate_double_disabled_once = bool(d.get("intermediate_double_disabled_once", false))
	intermediate_bonus_tier = int(d.get("intermediate_bonus_tier", 0))
	intermediate_choice_note = str(d.get("intermediate_choice_note", ""))
	intermediate_loss_penalty_pending = bool(d.get("intermediate_loss_penalty_pending", false))
	signature_echo_bonus_pending = int(d.get("signature_echo_bonus_pending", 0))
	signature_echo_note = str(d.get("signature_echo_note", ""))
	provoke_armed = bool(d.get("provoke_armed", false))
	failed_high_risk_bets = int(d.get("failed_high_risk_bets", 0))
	run_end_reason = str(d.get("run_end_reason", ""))
	run_end_public_reason = str(d.get("run_end_public_reason", ""))
	run_finale_emitted = bool(d.get("run_finale_emitted", false))
	registry_silence_evaluated = bool(d.get("registry_silence_evaluated", false))
	registry_silence_active = bool(d.get("registry_silence_active", false))
	condanne_this_run = _parse_stringname_array(d.get("condanne_this_run", []) as Array)
	last_audience_context_line = str(d.get("last_audience_context_line", ""))
	forced_ending_id = StringName(str(d.get("forced_ending_id", "")))
	forced_next_pact_archetype = StringName(str(d.get("forced_next_pact_archetype", "")))
	special_arena_cashout_lock_reason = str(d.get("special_arena_cashout_lock_reason", ""))
	seen_by_crowd_before_run = bool(d.get("seen_by_crowd_before_run", false))
	run_start_time_msec = int(d.get("run_start_time_msec", 0))
	active_msec = maxi(int(d.get("active_msec", 0)), 0)
	_fractional_msec = 0.0
	run_save_flow_step = StringName(str(d.get("run_save_flow_step", "")))
	run_save_flow_bet_id = StringName(str(d.get("run_save_flow_bet_id", "")))
	glory = int(d.get("glory", 0))
	stake_glory = maxi(int(d.get("stake_glory", 0)), 0)
	risky_decisions = maxi(int(d.get("risky_decisions", 0)), 0)
	safe_decisions = maxi(int(d.get("safe_decisions", 0)), 0)
	crowd_intent = str(d.get("crowd_intent", "")).left(16)
	crowd_exchange_index = maxi(int(d.get("crowd_exchange_index", 0)), 0)
	crowd_arena_challenges = maxi(int(d.get("crowd_arena_challenges", 0)), 0)
	crowd_exchange_challenges = maxi(int(d.get("crowd_exchange_challenges", 0)), 0)
	crowd_exchange_bows = maxi(int(d.get("crowd_exchange_bows", 0)), 0)
	crowd_triumphs = maxi(int(d.get("crowd_triumphs", 0)), 0)
	crowd_riots = maxi(int(d.get("crowd_riots", 0)), 0)
	banco_insured = bool(d.get("banco_insured", false))
	ledger_earned = maxi(int(d.get("ledger_earned", 0)), 0)
	ledger_lost = maxi(int(d.get("ledger_lost", 0)), 0)
	seat_case_deferred = d.get("seat_case_deferred", false) is bool and bool(d.get("seat_case_deferred", false))
	seat_inquiry_deferred = d.get("seat_inquiry_deferred", false) is bool and bool(d.get("seat_inquiry_deferred", false))
	seat_copy_deferred = d.get("seat_copy_deferred", false) is bool and bool(d.get("seat_copy_deferred", false))
	seat_copy_echo = d.get("seat_copy_echo", false) is bool and bool(d.get("seat_copy_echo", false))
	var echo_slot: Variant = d.get("campaign_gesture_echo_slot", -1)
	campaign_gesture_echo_slot = -1
	if (echo_slot is int or echo_slot is float) and echo_slot in [0, 1, 2, 3, 4, 5]:
		campaign_gesture_echo_slot = int(echo_slot)
	campaign_scenes_heard = []
	var heard: Variant = d.get("campaign_scenes_heard", [])
	if heard is Array:
		for scene_id: Variant in heard:
			if scene_id is String and CampaignDialogues.SEQUENCES.has(scene_id) and not campaign_scenes_heard.has(scene_id):
				campaign_scenes_heard.append(scene_id)
	bando_quota = maxi(int(d.get("bando_quota", 0)), 0)
	bando_deadline = maxi(int(d.get("bando_deadline", 0)), 0)
	bando_status = str(d.get("bando_status", ""))
	if bando_status not in ["", "open", "closed", "lapsed", "missed"]:
		bando_status = ""
	seal_chain = maxi(int(d.get("seal_chain", 0)), 0)
	seal_chain_peak = maxi(int(d.get("seal_chain_peak", seal_chain)), seal_chain)
	scar_shown_this_run = bool(d.get("scar_shown_this_run", false))
	corruption = int(d.get("corruption", 0))
	scar_double_count = int(d.get("scar_double_count", 0))
	scar_pact_count = int(d.get("scar_pact_count", 0))
	volatility = int(d.get("volatility", 0))
	scar_rng_state = int(d.get("scar_rng_state", 0))
	scar_roll_index = int(d.get("scar_roll_index", 0))
	last_pact_corruption_arena_index = int(d.get("last_pact_corruption_arena_index", -1))
	last_pact_corruption_bet_id = StringName(str(d.get("last_pact_corruption_bet_id", "")))
	escalation_threshold_3_fired = bool(d.get("escalation_threshold_3_fired", false))
	escalation_threshold_5_fired = bool(d.get("escalation_threshold_5_fired", false))
	escalation_threshold_7_fired = bool(d.get("escalation_threshold_7_fired", false))

func _serialize_stringname_array(items: Array) -> Array[String]:
	var values: Array[String] = []
	for item: Variant in items:
		values.append(str(item))
	return values

func _parse_stringname_array(items: Array) -> Array[StringName]:
	var values: Array[StringName] = []
	for item: Variant in items:
		var text: String = str(item)
		if text == "":
			continue
		values.append(StringName(text))
	return values

func _parse_risk_profile_array(items: Array) -> Array[StringName]:
	var values: Array[StringName] = []
	for item: Variant in items:
		var profile_id: StringName = _normalize_risk_profile_id(StringName(str(item)))
		if profile_id == &"":
			continue
		values.append(profile_id)
	return values

func _normalize_risk_profile_id(profile_id: StringName) -> StringName:
	match profile_id:
		&"BRUISER":
			return &"HEAVY_PRESSURE"
		&"DUELIST":
			return &"EDGE_BALANCE"
		&"SWARM":
			return &"CROWD_PRESSURE"
		&"EXECUTIONER":
			return &"SEVERE_JUDGMENT"
		&"TRICKSTER":
			return &"VOLATILE_RECORD"
		_:
			return profile_id


