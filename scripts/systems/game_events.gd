extends Node

@warning_ignore_start("unused_signal")
signal run_started
signal arena_started(arena_index: int)
signal arena_completed(arena_index: int)
signal run_failed
signal run_ended(reason: String, summary: Dictionary)
signal run_finale_selected(payload: Dictionary)
signal meta_progress_unlocked(ending_key: String)
signal achievement_unlocked(achievement_id: String)
signal archive_entry_unlocked(entry_id: String)
signal special_arena_started(payload: Dictionary)
signal arena_theme_changed(payload: Dictionary)
signal sentence_banner_requested(payload: Dictionary)
signal audience_context_line_emitted(text: String)
signal register_annotation(payload: Dictionary)
signal condanna_registered(id: StringName)
signal bet_failed(can_retry: bool)
signal escalation_changed(level: int, max_value: int)
signal bet_placed(bet_id: String, stake: int, odds: float)
signal bet_selected(bet_id: String)
signal bet_ui_opened(bets: Array)
signal bet_ui_closed
signal betting_opened
signal betting_closed
signal bet_opened
signal bet_closed
signal pact_sealed_opened
signal pact_sealed_closed
signal resolve_ritual_opened(payload: Dictionary)
signal resolve_ritual_closed
signal seal_strike_resolved(payload: Dictionary)
signal crowd_favor_changed(payload: Dictionary)
signal ledger_changed(payload: Dictionary)
signal request_banco_purchase(item_id: String)
signal bando_changed(payload: Dictionary)
signal request_ritual_advance(kind: String)
signal request_dismiss_campaign_dialogue(id: String)
signal request_seat_case_choice(choice: String)
signal seat_case_resolved(payload: Dictionary)
signal request_seat_inquiry_action(action: String)
signal seat_inquiry_changed(payload: Dictionary)
signal request_seat_copy_choice(choice: String)
signal seat_copy_resolved(payload: Dictionary)
signal request_final_ledger_choice(choice: String)
signal final_ledger_resolved(payload: Dictionary)
signal request_final_copy_choice(choice: String)
signal final_copy_resolved(payload: Dictionary)
signal micro_interpretive_quick_cut_requested(payload: Dictionary)
signal intermediate_choice_opened
signal push_luck_opened(payload: Dictionary)
signal push_luck_closed
signal run_phase_changed(phase: int)
signal countdown_requested(seconds: int)
signal gameplay_enabled_changed(enabled: bool)
signal modal_opened(kind: String)
signal modal_closed(kind: String)
signal scars_updated(scars: Array)
signal scar_applied(scar: Dictionary)
signal settings_opened
signal settings_closed
signal settings_changed(payload: Dictionary)
signal difficulty_tier_changed(tier: int, multiplier: float)
signal request_place_bet(bet_id: String, stake: int)
signal request_new_run
signal request_reset_run
signal request_retry_run
signal request_continue_run
signal request_reset_campaign
signal campaign_reset
signal continue_rejected(reason: String)
signal run_checkpoint_save_status_changed(failed: bool)
signal request_intro_select_bet(bet_id: String)
signal request_intro_confirm
signal request_mid_choice_select(index: int)
signal request_pyl_cashout
signal request_pyl_condanna
signal request_pyl_double
signal request_end_run_restart
signal request_end_run_next_bet
signal request_end_run_quit
signal request_show_main_menu
signal request_fail_run(reason: String)
@warning_ignore_restore("unused_signal")

var gameplay_enabled: bool = true

func set_gameplay_enabled(enabled: bool) -> void:
	if gameplay_enabled == enabled:
		return
	gameplay_enabled = enabled
	gameplay_enabled_changed.emit(enabled)

