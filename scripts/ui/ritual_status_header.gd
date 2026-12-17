extends Control
## Unified architectural status bar; passive view over UI_Root's reactive state.
const Kit = preload("res://scripts/ui/manifesto_kit.gd")
const Palette = preload("res://scripts/ui/manifesto_palette.gd")
const CONTENT_TOP := 92.0
const IVORY := Palette.IVORY
const INK := Palette.INK
const PORTICO := Palette.PORTICO
const WOOD := Palette.WOOD
const WAX := Palette.WAX
const BRASS := Palette.BRASS
const MUTED := Palette.MUTED

var ui: CanvasLayer
var context: Label
var pressure: Label
var chain: Label
var account: Label
var favor: Label
var bando: Label
var crowd: Label
var scars: Button
var scar_count: Label
var checkpoint_warning: Label
var captions: Dictionary[String, Label] = {}
var factor := 1.0
var _pressure_level := 0
var _favor_value := 0
var _scar_total := 0
var _chain_active := false
var _menu: Control
var _locale := ""
var _fitted := ""

func _ready() -> void:
	ui = get_parent().get_parent() as CanvasLayer
	z_index = 120
	mouse_filter = MOUSE_FILTER_IGNORE
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	context = _label(IVORY, true)
	pressure = _label(MUTED, false)
	chain = _label(MUTED, true)
	account = _label(IVORY, true)
	favor = _label(MUTED, true)
	bando = _label(IVORY, false)
	crowd = _label(MUTED, false)
	scar_count = _label(MUTED, true)
	checkpoint_warning = _label(Color("ffe7bd"), false)
	checkpoint_warning.name = "CheckpointSaveWarning"
	checkpoint_warning.add_theme_color_override("font_outline_color", INK)
	checkpoint_warning.add_theme_constant_override("outline_size", 5)
	checkpoint_warning.hide()
	for key: String in ["ARENA", "CATENA", "DENARI", "FAVORE", "SEGNI"]:
		captions[key] = _label(MUTED, false)
	bando.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	crowd.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	bando.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	crowd.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	bando.mouse_filter = MOUSE_FILTER_PASS
	account.mouse_filter = MOUSE_FILTER_PASS
	favor.mouse_filter = MOUSE_FILTER_PASS
	crowd.mouse_filter = MOUSE_FILTER_PASS
	scars = Button.new()
	scars.name = "StatusScars"
	add_child(scars)
	for state: String in ["normal", "hover", "pressed", "disabled", "focus"]:
		scars.add_theme_stylebox_override(state, StyleBoxEmpty.new())
	for state: String in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color", "font_disabled_color", "font_outline_color", "font_hover_pressed_color"]:
		scars.add_theme_color_override(state, Color.TRANSPARENT)
	scars.add_theme_font_size_override("font_size", 1)
	scars.pressed.connect(func() -> void: ui.call("_show_scars_detail"))
	resized.connect(_layout)
	for item: Node in [ui.get("bando_panel"), ui.get("crowd_favor_panel"), ui.get("scars_panel"), ui.get_node("HUD/PressureRail"), ui.get("hud_top_left_stats_box")]:
		if item != null:
			item.hide()
			item.visibility_changed.connect(func() -> void:
				if item.visible: item.hide())
	_layout()

func _label(pigment: Color = IVORY, display: bool = false) -> Label:
	var item := Label.new()
	item.mouse_filter = MOUSE_FILTER_IGNORE
	item.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	item.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	item.add_theme_font_override("font", Kit.DISPLAY_FONT if display else Kit.BODY_FONT)
	item.add_theme_color_override("font_color", pigment)
	item.add_theme_constant_override("outline_size", 0)
	add_child(item)
	item.minimum_size_changed.connect(func() -> void: _restore_slot.call_deferred(item))
	return item

func _restore_slot(item: Control) -> void:
	if not item.has_meta("hud_slot"): return
	var rect: Rect2 = item.get_meta("hud_slot")
	item.position = rect.position * factor
	item.size = rect.size * factor

func _place(item: Control, rect: Rect2, font_size: int = 16) -> void:
	item.set_meta("hud_slot", rect)
	item.add_theme_font_size_override("font_size", roundi(font_size * factor))
	item.position = rect.position * factor
	item.size = rect.size * factor

func _layout() -> void:
	factor = minf(size.x / 1280.0, size.y / 720.0)
	if context == null: return
	# Left orientation block: Arena + Pressure
	_place(captions["ARENA"], Rect2(24, 12, 92, 18), 12)
	_place(context, Rect2(24, 30, 92, 34), 24)
	_place(pressure, Rect2(132, 12, 188, 20), 13)
	# Center objective block: Bando (single crisp line)
	_place(bando, Rect2(336, 18, 464, 52), 16)
	# Right metrics block: Catena, Favore, Denari, Segni
	_place(captions["CATENA"], Rect2(816, 12, 86, 18), 12)
	_place(chain, Rect2(816, 30, 86, 30), 22)
	_place(captions["FAVORE"], Rect2(912, 12, 90, 18), 12)
	_place(favor, Rect2(912, 30, 90, 30), 22)
	_place(captions["DENARI"], Rect2(1012, 12, 114, 18), 12)
	_place(account, Rect2(1012, 30, 114, 30), 22)
	_place(captions["SEGNI"], Rect2(1140, 12, 112, 18), 12)
	_place(scar_count, Rect2(1140, 30, 112, 30), 22)
	_place(scars, Rect2(1136, 8, 122, 68), 1)
	_place(crowd, Rect2(816, 62, 310, 22), 13)
	_place(checkpoint_warning, Rect2(220, 94, 840, 28), 16)
	_fitted = ""
	queue_redraw()

func _fit_number(label: Label, available_width: float) -> void:
	var point_size := 22
	while point_size > 14 and Kit.DISPLAY_FONT.get_string_size(label.text, HORIZONTAL_ALIGNMENT_LEFT, -1, point_size).x > available_width:
		point_size -= 1
	label.add_theme_font_size_override("font_size", roundi(point_size * factor))
	label.size.x = available_width * factor

func _process(_delta: float) -> void:
	if _menu == null:
		_menu = ui.get_parent().get_node("MenuLayer/MainMenu")
	visible = not _menu.is_visible_in_tree() and not bool(ui.get("_ending_mode_active")) and not ui.get("game_over_panel").is_visible_in_tree()
	if not visible: return
	checkpoint_warning.visible = bool(ui.get("_checkpoint_save_failed"))
	if checkpoint_warning.visible:
		checkpoint_warning.text = tr("Salvataggio non riuscito. I progressi recenti non sono registrati.")
	if TranslationServer.get_locale() != _locale:
		_locale = TranslationServer.get_locale()
		for key: String in captions:
			captions[key].text = tr(key)
	var port: RefCounted = ui.get("_run_manager_port")
	if port != null and port.has_manager():
		context.text = "%d / %d" % [port.get_arena_index(), port.get_arena_limit()]
		var mult: float = port.get_seal_chain_multiplier()
		_chain_active = mult > 1.01
		chain.text = ui.call("_chain_multiplier_text", mult)
		chain.add_theme_color_override("font_color", BRASS if _chain_active else MUTED)
	_pressure_level = int(ui.get("_escalation_level"))
	pressure.text = tr("PRESSIONE %d/%d") % [_pressure_level, 10]
	pressure.add_theme_color_override("font_color", IVORY if _pressure_level > 0 else MUTED)
	var denari: int = int(ui.get("_ledger_denari"))
	account.text = str(denari)
	account.add_theme_color_override("font_color", WAX if denari < 0 else (IVORY if denari > 0 else MUTED))
	_favor_value = roundi(float(ui.get("crowd_favor_bar").value))
	favor.text = "%+d" % _favor_value
	favor.add_theme_color_override("font_color", WAX if _favor_value < 0 else (BRASS if _favor_value > 0 else MUTED))
	favor.tooltip_text = ui.get("crowd_favor_body").text + "\n" + ui.get("crowd_favor_note").text
	account.tooltip_text = tr("Conto %d Denari") % denari
	var band: String = ui.call("_crowd_favor_band_text", _favor_value)
	crowd.visible = _favor_value != 0
	crowd.text = tr("Ben disposta: aiuta un po' il sigillo.") if band == "Ben disposta: il sigillo regge un po' di più." else tr(band)
	crowd.tooltip_text = favor.tooltip_text
	var call_view: Dictionary = ui.get("_bando_view")
	bando.visible = str(call_view.get("status", "")) != ""
	if bando.visible:
		var heading := tr("ULTIMO BANDO") if call_view.get("last", false) else tr("BANDO")
		bando.text = "%s · %s" % [heading, ui.get("bando_body").text]
	bando.tooltip_text = ui.get("bando_note").text
	var source_title: Label = ui.get_node("HUD/ScarsPanel/ScarsVBox/ScarsTitlePanel/ScarsTitle")
	_scar_total = int(source_title.get_meta("scar_count", 0))
	scar_count.text = str(_scar_total)
	scar_count.add_theme_color_override("font_color", WAX if _scar_total > 0 else MUTED)
	scars.text = source_title.text
	scars.tooltip_text = ui.get("scars_label").text
	scars.disabled = str(ui.get("_scars_detail_text")).is_empty()
	var fit_key := "%s|%s|%d|%d|%f|%s|%s|%s" % [account.text, scar_count.text, _pressure_level, _favor_value, factor, scars.has_focus(), scars.is_hovered(), scars.button_pressed]
	if fit_key != _fitted:
		_fitted = fit_key
		_fit_number(account, 114)
		_fit_number(scar_count, 112)
		queue_redraw()

func _draw() -> void:
	var bar_h := CONTENT_TOP * factor
	var bar_w := size.x
	# Architectural portico-shadow top band with warm wood base and brass hairline.
	draw_rect(Rect2(0, 0, bar_w, bar_h), Color(PORTICO, 0.94))
	draw_rect(Rect2(0, bar_h - 4.0 * factor, bar_w, 4.0 * factor), WOOD)
	draw_line(Vector2(0, bar_h - 4.0 * factor), Vector2(bar_w, bar_h - 4.0 * factor), Color(BRASS, 0.55), maxf(1.0, factor))
	# Subtle vertical dividers between orientation, objective, and metrics.
	for x_pos: float in [122.0, 326.0, 808.0, 1134.0]:
		draw_line(Vector2(x_pos * factor, 14.0 * factor), Vector2(x_pos * factor, bar_h - 16.0 * factor), Color(BRASS, 0.22), maxf(1.0, factor))
	# Clean 10-pip pressure rail beneath the pressure caption.
	for index: int in range(10):
		var cell := Rect2(Vector2(134.0 + index * 18.2, 42.0) * factor, Vector2(13.0, 16.0) * factor)
		var filled: bool = index < clampi(_pressure_level, 0, 10)
		draw_rect(cell, WAX if filled else Color(WOOD, 0.55))
		if filled:
			draw_line(cell.position, cell.position + Vector2(cell.size.x, 0), Color(BRASS, 0.8), maxf(1.0, factor))
		else:
			draw_rect(cell, Color(BRASS, 0.22), false, maxf(1.0, factor))
	# Focus / hover underline for the clickable Scars badge.
	if scars != null and not scars.disabled and (scars.has_focus() or scars.is_hovered() or scars.button_pressed):
		var pigment := WAX if scars.button_pressed else BRASS
		draw_line(Vector2(1148, 72) * factor, Vector2(1244, 72) * factor, pigment, 3.0 * factor)
		if scars.has_focus():
			draw_line(Vector2(1148, 76) * factor, Vector2(1244, 76) * factor, IVORY, 2.0 * factor)
