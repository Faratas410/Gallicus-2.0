extends SceneTree

var failures := 0

func _initialize() -> void:
	call_deferred("_run")

func check(ok: bool, note: String) -> void:
	if not ok:
		failures += 1
		push_error("DOT_ECHO: " + note)

func _run() -> void:
	var scene: Node = load("res://scenes/Main.tscn").instantiate()
	root.add_child(scene)
	current_scene = scene
	await create_timer(0.3).timeout
	var save: Node = root.get_node("SaveManager")
	var manager: Node = scene.get_node("RunManager")
	var menu: Node = scene.get_node("MenuLayer/MainMenu")
	save.set_reduced_motion(true)
	save.commit_registry_evolution(0.0, 0, {"era_runs": 4, "samples": 4})
	save.mark_campaign_dialogue_seen("first_strophe")
	var echo: Array = preload("res://scripts/content/arena_characters.gd").EARLY_ECHOES.strophe[4]
	for c: int in [0, 1]:
		manager.request_new_game()
		await create_timer(0.15).timeout
		var state: RunState = manager.get("_run_state")
		state.run_seed = 1782373819 + c
		state.arena_index = 1
		state.arenas_cleared = 1
		state.current_bet_id = "BET_P3_WAX_SEAL"
		manager.call("_open_intermediate_choice", &"BET_P3_WAX_SEAL")
		await process_frame
		var first: Array = manager.get_character_dialogue("gesture")
		print("DOT ECHO RUN=", c + 1, " seed=", state.run_seed, " evidence=", save.get_registry_evolution().era_runs, " echo=", first == echo)
		if c == 0:
			check(first == echo, "milestone recall did not show")
			check(not save.has_answered_campaign_gesture_echo(0), "presentation consumed an unconfirmed reply")
			manager.request_quit_to_menu()
			await process_frame
			menu.get("continue_button").pressed.emit()
			await create_timer(0.15).timeout
			check(manager.get_character_dialogue("gesture") == first, "reopen same checkpoint changed dialogue")
			check(int(manager.get("_run_state").campaign_gesture_echo_slot) == 0, "Continue did not restore the echo marker")
			print("DOT SAME CHECKPOINT=", manager.get_character_dialogue("gesture") == first)
		else:
			check(first != echo, "a distinct short percorso repeated the same milestone echo")
		manager.request_choose_mid(0)
		await create_timer(0.2).timeout
		if c == 0:
			var reloaded: Node = load("res://scripts/systems/save_manager.gd").new()
			reloaded.load_profile()
			check(reloaded.has_answered_campaign_gesture_echo(0), "answered echo did not survive reloading the profile")
			check(not reloaded.has_answered_campaign_gesture_echo(1), "four proofs consumed the eight-proof echo")
			reloaded.free()
		# The fixture is a one-arena percorso: leave via the real Quietanza.
		state = manager.get("_run_state")
		state.audience_score = 1
		state.cashout_lock_remaining = 0
		state.special_arena_cashout_lock_reason = ""
		manager.call("_open_push_luck_choice", &"BET_P3_WAX_SEAL")
		manager.request_take_payout()
		await create_timer(0.2).timeout
		check(save.get_registry_evolution().era_runs == 4, "short run advanced the evidence threshold")
		manager.request_quit_to_menu()
		await process_frame
	scene.queue_free()
	await preload("res://scripts/ci/audio_test_teardown.gd").finish(self)
	if failures == 0:
		print("CAMPAIGN_GESTURE_ECHO_ONCE_OK")
	quit(0 if failures == 0 else 1)
