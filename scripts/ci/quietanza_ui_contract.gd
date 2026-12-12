extends SceneTree

var failures := 0

func _initialize() -> void:
	call_deferred("_run")

func check(ok: bool, note: String) -> void:
	if not ok:
		failures += 1
		push_error("DOT_QUIETANZA: " + note)

func _run() -> void:
	var scene: Node = load("res://scenes/Main.tscn").instantiate()
	root.add_child(scene)
	current_scene = scene
	await create_timer(0.3).timeout
	var save: Node = root.get_node("SaveManager")
	var manager: Node = scene.get_node("RunManager")
	var ui: Node = scene.get_node("UI")
	var menu: Node = scene.get_node("MenuLayer/MainMenu")
	save.set_reduced_motion(true)
	save.set_ledger_denari(0)
	manager.request_new_game()
	await create_timer(0.15).timeout
	var state: RunState = manager.get("_run_state")
	state.run_seed = 1782373819
	state.arena_index = 2
	state.arenas_cleared = 2
	state.glory = 0
	state.stake_glory = 24
	state.audience_score = 0
	state.escalation_level = 0
	state.bando_status = "open"
	state.bando_quota = 30
	state.bando_deadline = 4
	state.current_bet_id = "BET_P3_WAX_SEAL"
	manager.call("_emit_bando", "")
	manager.call("_open_push_luck_choice", &"BET_P3_WAX_SEAL")
	manager.call("_autosave_run_checkpoint", &"PUSH_LUCK", &"BET_P3_WAX_SEAL")
	await create_timer(0.1).timeout
	var label: Label = ui.get("bando_body")
	var note: Label = ui.get("push_luck_cashout_note")
	var button: Button = ui.get("push_luck_cashout_button")
	var before := label.text
	print("DOT BEFORE bando=", before, " cashout=", note.text)
	check(before.contains("19/30") and note.text.contains("19") and note.text.contains("6"), "bad starting preview")
	manager.call("_emit_bando", "")
	await process_frame
	print("DOT AFTER BANDO EVENT ", label.text)
	check(label.text == before, "bando refresh replaced the active net preview with gross")
	state.bando_status = "lapsed"
	manager.call("_emit_bando", "")
	check(not label.text.contains("19/30"), "expired Bando retained the active quote")
	state.bando_status = "open"
	state.cashout_lock_remaining = 1
	manager.call("_emit_bando", "")
	manager.call("_refresh_push_luck_choice", &"BET_P3_WAX_SEAL")
	check(button.disabled and not label.text.contains("19/30"), "locked Quietanza retained the active quote")
	state.cashout_lock_remaining = 0
	manager.call("_refresh_push_luck_choice", &"BET_P3_WAX_SEAL")
	check(not button.disabled and label.text == before, "unlocked offer did not restore the net quote")
	manager.request_quit_to_menu()
	await process_frame
	var resume: Button = menu.get("continue_button")
	resume.pressed.emit()
	await create_timer(0.15).timeout
	print("DOT RESUMED bando=", label.text, " cashout=", note.text)
	check(not menu.visible and label.text == before and not button.disabled, "Continue did not preserve the offer")
	button.pressed.emit()
	await create_timer(1.0).timeout
	state = manager.get("_run_state")
	print("DOT PAID glory=", state.glory, " denari=", save.get_ledger_denari(), " bando=", state.bando_status, " checkpoint=", manager.get("_save_system").has_run_save())
	check(state.glory == 19 and save.get_ledger_denari() == 6 and state.bando_status == "missed", "cashout did not settle the displayed offer")
	check(not manager.get("_save_system").has_run_save(), "cashout should remove the finished checkpoint")
	scene.queue_free()
	await preload("res://scripts/ci/audio_test_teardown.gd").finish(self)
	if failures == 0:
		print("QUIETANZA_UI_CONTRACT_OK")
	quit(0 if failures == 0 else 1)
