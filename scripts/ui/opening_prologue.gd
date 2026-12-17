extends CanvasLayer

# Legacy node name retained. RunManager supplies the eligible, persisted beat.
const Catalog = preload("res://scripts/content/campaign_dialogues.gd")
const Kit = preload("res://scripts/ui/manifesto_kit.gd")
const Palette = preload("res://scripts/ui/manifesto_palette.gd")
const CHAMBER: Texture2D = preload("res://assets/ui/generated/portico_unified.png")
const READ_GUARD: float = 0.5
const ENTRY_COMPANION_LINE: String = "Due promesse. Ho posto per una firma."

var _port: RunManagerUiPort
var _surface: Control
var _stage: Control
var _image: TextureRect
var _caption: Label
var _speaker: Label
var _role: Label
var _chapter: Label
var _counter: Label
var _skip: Button
var _next: Button
var _active: bool = false
var _elapsed: float = 0.0
var _beat: int = 0
var _payload: Dictionary = {}
var _seat_case: Control

# Non-blocking bench-edge companion for the first entry sequence.
var _companion: Control
var _companion_portrait: TextureRect
var _companion_speaker: Label
var _companion_line: Label
var _companion_listen: Button
var _companion_active: bool = false
var _companion_payload: Dictionary = {}

func _ready() -> void:
	layer = 90
	_port = RunManagerUiPort.new(get_tree())
	_seat_case = preload("res://scripts/ui/seat_case.gd").new()
	add_child(_seat_case)
	_build_full_conversation_surface()
	_build_entry_companion()
	_cancel()
	GameEvents.run_started.connect(_on_run_started)
	GameEvents.request_continue_run.connect(_on_continue_requested)
	GameEvents.request_show_main_menu.connect(_cancel)
	GameEvents.run_ended.connect(_on_run_ended)
	GameEvents.bet_placed.connect(_on_bet_placed)
	GameEvents.settings_changed.connect(_on_settings_changed)

func _build_full_conversation_surface() -> void:
	_surface = Control.new()
	_surface.name = "CampaignDialogueSurface"
	_surface.theme = preload("res://assets/ui/theme/official_theme.tres")
	add_child(_surface)
	_surface.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var backdrop := TextureRect.new()
	backdrop.texture = CHAMBER
	backdrop.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	backdrop.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	backdrop.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_surface.add_child(backdrop)
	backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var shade := ColorRect.new()
	shade.color = Color(Palette.PORTICO, 0.76)
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_surface.add_child(shade)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_stage = Control.new()
	_stage.name = "ConversationStage"
	_surface.add_child(_stage)
	_stage.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	_stage.offset_left = -580
	_stage.offset_right = 580
	_stage.offset_top = -310
	_stage.offset_bottom = 310
	_stage.pivot_offset = Vector2(580, 310)
	_surface.resized.connect(_layout_stage)
	call_deferred("_layout_stage")
	_image = TextureRect.new()
	_image.name = "SpeakerPortrait"
	_image.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_image.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_image.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_place(_image, Rect2(20, 20, 400, 600))
	var panel := Panel.new()
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_place(panel, Rect2(392, 134, 768, 430))
	var slab := StyleBoxFlat.new()
	slab.bg_color = Color(Palette.PORTICO, 0.94)
	slab.border_color = Color(Palette.BRASS, 0.52)
	slab.border_width_left = 2
	slab.border_width_top = 2
	slab.border_width_right = 2
	slab.border_width_bottom = 3
	slab.corner_radius_top_left = 4
	slab.corner_radius_top_right = 4
	slab.corner_radius_bottom_left = 4
	slab.corner_radius_bottom_right = 4
	panel.add_theme_stylebox_override("panel", slab)
	_stage.move_child(_image, panel.get_index())
	_chapter = _label("ConversationTitle", Rect2(432, 46, 688, 54), 22)
	Kit.apply_muted(_chapter)
	_chapter.add_theme_font_override("font", Kit.DISPLAY_FONT)
	_chapter.add_theme_color_override("font_color", Palette.BRASS)
	_speaker = _label("SpeakerName", Rect2(432, 163, 630, 54), 34)
	_speaker.add_theme_font_override("font", Kit.DISPLAY_FONT)
	_speaker.add_theme_color_override("font_color", Palette.IVORY)
	_role = _label("SpeakerRole", Rect2(432, 220, 688, 32), 18)
	Kit.apply_muted(_role)
	_role.add_theme_font_size_override("font_size", 18)
	var rule := ColorRect.new()
	rule.color = Color(Palette.BRASS, 0.45)
	rule.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_place(rule, Rect2(432, 269, 688, 1))
	_caption = _label("DialogueText", Rect2(432, 294, 688, 156), 24)
	_caption.add_theme_font_override("font", Kit.BODY_FONT)
	_caption.add_theme_color_override("font_color", Palette.IVORY)
	_counter = _label("DialoguePosition", Rect2(432, 484, 80, 42), 18)
	Kit.apply_muted(_counter)
	_counter.add_theme_font_size_override("font_size", 18)
	_next = Button.new()
	_next.name = "AdvanceDialogue"
	_place(_next, Rect2(784, 474, 336, 64))
	Kit.apply_primary_button(_next)
	_next.pressed.connect(_advance)
	_skip = Button.new()
	_skip.name = "SkipPrologue"
	_place(_skip, Rect2(432, 576, 336, 44))
	Kit.apply_secondary_button(_skip)
	_skip.pressed.connect(_finish)
	_skip.focus_neighbor_right = _next.get_path()
	_skip.focus_next = _next.get_path()
	_skip.focus_previous = _next.get_path()
	_next.focus_neighbor_left = _skip.get_path()
	_next.focus_next = _skip.get_path()
	_next.focus_previous = _skip.get_path()

func _build_entry_companion() -> void:
	_companion = PanelContainer.new()
	_companion.name = "EntryCompanion"
	_companion.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var style := StyleBoxFlat.new()
	style.bg_color = Color(Palette.PORTICO, 0.92)
	style.border_color = Color(Palette.BRASS, 0.55)
	style.border_width_left = 3
	style.border_width_top = 1
	style.border_width_right = 1
	style.border_width_bottom = 2
	style.content_margin_left = 12
	style.content_margin_right = 16
	style.content_margin_top = 8
	style.content_margin_bottom = 8
	_companion.add_theme_stylebox_override("panel", style)
	add_child(_companion)
	_companion.anchor_left = 0.0
	_companion.anchor_right = 0.0
	_companion.anchor_top = 1.0
	_companion.anchor_bottom = 1.0
	_companion.offset_left = 20.0
	_companion.offset_right = 540.0
	_companion.offset_top = -92.0
	_companion.offset_bottom = -14.0
	var row := HBoxContainer.new()
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_theme_constant_override("separation", 12)
	_companion.add_child(row)
	_companion_portrait = TextureRect.new()
	_companion_portrait.name = "CompanionPortrait"
	_companion_portrait.custom_minimum_size = Vector2(52, 60)
	_companion_portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_companion_portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_companion_portrait.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_companion_portrait.texture = load(str(Catalog.SPEAKERS["nerio"].portrait)) as Texture2D
	row.add_child(_companion_portrait)
	var text_col := VBoxContainer.new()
	text_col.mouse_filter = Control.MOUSE_FILTER_IGNORE
	text_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	text_col.alignment = BoxContainer.ALIGNMENT_CENTER
	text_col.add_theme_constant_override("separation", 2)
	row.add_child(text_col)
	_companion_speaker = Label.new()
	_companion_speaker.name = "CompanionSpeaker"
	_companion_speaker.mouse_filter = Control.MOUSE_FILTER_IGNORE
	Kit.apply_title(_companion_speaker, Palette.BRASS)
	_companion_speaker.add_theme_font_size_override("font_size", 14)
	text_col.add_child(_companion_speaker)
	_companion_line = Label.new()
	_companion_line.name = "CompanionLine"
	_companion_line.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_companion_line.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	Kit.apply_body(_companion_line, Palette.IVORY)
	_companion_line.add_theme_font_size_override("font_size", 16)
	text_col.add_child(_companion_line)
	_companion_listen = Button.new()
	_companion_listen.name = "CompanionListen"
	_companion_listen.custom_minimum_size = Vector2(128, 38)
	_companion_listen.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	Kit.apply_secondary_button(_companion_listen, true)
	_companion_listen.add_theme_font_size_override("font_size", 15)
	_companion_listen.autowrap_mode = TextServer.AUTOWRAP_OFF
	_companion_listen.pressed.connect(open_extended_conversation)
	row.add_child(_companion_listen)
	_companion.hide()

func _layout_stage() -> void:
	if _stage == null or not _stage.is_inside_tree():
		return
	var viewport := _stage.get_viewport_rect().size
	var factor := minf(viewport.x / 1280.0, viewport.y / 720.0)
	_stage.scale = Vector2.ONE * factor
	if _companion != null:
		_companion.offset_left = 20.0 * factor
		_companion.offset_right = 560.0 * factor
		_companion.offset_top = -92.0 * factor
		_companion.offset_bottom = -14.0 * factor

func _place(control: Control, rect: Rect2) -> void:
	_stage.add_child(control)
	control.position = rect.position
	control.size = rect.size

func _label(node_name: String, rect: Rect2, font_size: int) -> Label:
	var label := Label.new()
	label.name = node_name
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.add_theme_font_size_override("font_size", font_size)
	_place(label, rect)
	return label

func _on_run_started() -> void:
	call_deferred("_try_open")

func _on_continue_requested() -> void:
	_cancel()
	call_deferred("_try_open")

func _try_open() -> void:
	if _active:
		return
	var payload: Dictionary = _port.get_campaign_dialogue()
	if payload.is_empty():
		_hide_companion()
		_seat_case.call("try_open")
		return
	# On first entry, Nerio stays at the edge of the bench so both offers are
	# immediately readable; the extended conversation opens on request.
	if str(payload.get("id", "")) == "entry":
		_show_entry_companion(payload)
		return
	_open_conversation(payload)

func _show_entry_companion(payload: Dictionary) -> void:
	_companion_payload = payload
	_companion_active = true
	_refresh_companion()
	_companion.show()
	_sync_registry_focus_ring()

func _refresh_companion() -> void:
	if _companion == null:
		return
	_companion_speaker.text = str(Catalog.SPEAKERS["nerio"].name)
	_companion_line.text = tr(ENTRY_COMPANION_LINE)
	_companion_listen.text = tr("ASCOLTA")

func _hide_companion() -> void:
	_companion_active = false
	_companion_payload = {}
	if _companion != null:
		_companion.hide()
	_sync_registry_focus_ring()

func _sync_registry_focus_ring() -> void:
	var circle := get_node_or_null("../UI/UI_RunRoot/BettingCircle")
	if circle != null and circle.has_method("_configure_open_focus_ring"):
		circle.call_deferred("_configure_open_focus_ring")

func open_extended_conversation() -> void:
	if _active:
		return
	var payload: Dictionary = _companion_payload if not _companion_payload.is_empty() else _port.get_campaign_dialogue()
	if payload.is_empty():
		return
	_hide_companion()
	_open_conversation(payload)

func _open_conversation(payload: Dictionary) -> void:
	_payload = payload
	_beat = 0
	_elapsed = 0.0
	_active = true
	_surface.show()
	_hold_story(true)
	_skip.disabled = true
	_next.disabled = true
	get_viewport().gui_release_focus()
	_refresh_line()
	set_process(true)
	set_process_input(true)

func _refresh_line() -> void:
	if _companion_active:
		_refresh_companion()
	if not _active:
		return
	var line: Dictionary = _payload.lines[_beat]
	var identity: Dictionary = Catalog.SPEAKERS[line.speaker]
	_image.texture = load(str(identity.portrait)) as Texture2D
	_image.material = preload("res://assets/ui/official/portrait_grounding.tres") if str(identity.portrait).ends_with("_cutout.png") else null
	_speaker.text = tr(str(identity.name))
	_role.text = tr(str(identity.role))
	_caption.text = tr(str(line.text))
	_chapter.text = tr(str(_payload.title))
	_counter.text = "%d / %d" % [_beat + 1, _payload.lines.size()]
	_next.text = tr("TORNA AL RITO" if _beat == _payload.lines.size() - 1 else "ASCOLTA") + "  [Enter]"
	_skip.text = tr("SALTA DIALOGO") + "  [Esc]"

func _process(delta: float) -> void:
	_elapsed += delta
	if _elapsed >= READ_GUARD and _next.disabled:
		_next.disabled = false
		_skip.disabled = false
		_next.grab_focus()

func _advance() -> void:
	if not _active or _next.disabled:
		return
	if _beat == _payload.lines.size() - 1:
		_finish()
		return
	_beat += 1
	_elapsed = READ_GUARD - 0.18
	_next.disabled = true
	_skip.disabled = true
	_play_sfx(&"story_page")
	_refresh_line()

func _finish() -> void:
	if not _active or _skip.disabled:
		return
	GameEvents.request_dismiss_campaign_dialogue.emit(str(_payload.id))
	# The seat sheet opens before the dialogue lets go: the racconto carries on.
	var followed: bool = bool(_seat_case.call("try_open"))
	_cancel()
	if followed:
		return
	_play_sfx(&"story_close")
	_restore_registry_focus()

func _restore_registry_focus() -> void:
	var circle := get_node_or_null("../UI/UI_RunRoot/BettingCircle")
	if circle != null and circle.has_method("restore_focus_preserving_selection"):
		circle.call("restore_focus_preserving_selection")
		return
	var registry: Control = get_node_or_null("../UI/UI_RunRoot/BettingCircle/CenterContainer/BookFrame/ClosedIntro/Btn_Open_Book") as Control
	if registry != null and registry.is_visible_in_tree():
		registry.grab_focus()

func _on_bet_placed(_bet_id: String, _stake: int, _odds: float) -> void:
	# Explicit skip when the player signs without opening the optional intro talk.
	if _companion_active and str(_companion_payload.get("id", "")) == "entry":
		var id: String = str(_companion_payload.get("id", ""))
		_hide_companion()
		GameEvents.request_dismiss_campaign_dialogue.emit(id)

func _cancel() -> void:
	_active = false
	_payload = {}
	_surface.hide()
	_hide_companion()
	set_process(false)
	set_process_input(false)
	_hold_story(false)

func _hold_story(open: bool) -> void:
	var score: Node = get_tree().get_first_node_in_group("music_director") if is_inside_tree() else null
	if score != null:
		score.call("set_story_overlay", &"dialogue", open)

func _play_sfx(cue: StringName) -> void:
	var sfx_bus: Node = get_node_or_null("/root/SfxBus")
	if sfx_bus != null and sfx_bus.has_method("play_cue"):
		sfx_bus.call("play_cue", cue)

func _on_settings_changed(_settings: Dictionary) -> void:
	_refresh_line()

func _on_run_ended(_reason: String, _summary: Dictionary) -> void:
	_cancel()

func _input(event: InputEvent) -> void:
	if not _active:
		return
	if event is InputEventKey and event.echo:
		get_viewport().set_input_as_handled()
		return
	if not _next.disabled:
		if event.is_action_pressed("ui_cancel"):
			_finish()
		elif event.is_action_pressed("ui_accept"):
			if _skip.has_focus(): _finish()
			else: _advance()
		elif event.is_action_pressed("ui_focus_next") or event.is_action_pressed("ui_focus_prev") or event.is_action_pressed("ui_left") or event.is_action_pressed("ui_right"):
			if _next.has_focus(): _skip.grab_focus()
			else: _next.grab_focus()
		elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
			if _next.get_global_rect().has_point(event.position): _advance()
			elif _skip.get_global_rect().has_point(event.position): _finish()
	# No key, click or wheel reaches the ritual underneath the conversation.
	get_viewport().set_input_as_handled()
