extends Control
class_name BettingCircleUI

const EMPTY_PAGE_TITLE: String = "---"
const EMPTY_PAGE_BODY: String = "[i]Nessuna proposta disponibile.[/i]"
const Kit = preload("res://scripts/ui/manifesto_kit.gd")
const Handwriting = preload("res://scripts/ui/registry_handwriting.gd")
const CONTRACT_TITLE_SIZE: int = Handwriting.TITLE_SIZE
const CONTRACT_HEADING_SIZE: int = Handwriting.HEADING_SIZE
const CONTRACT_TITLE_COLOR: Color = Handwriting.INK
const CONTRACT_HOLDS_COLOR: Color = Handwriting.INK
const CONTRACT_BREAKS_COLOR: Color = Handwriting.INK
const CONTRACT_NOTE_COLOR: Color = Handwriting.INK
const SCREEN_TITLE: String = "Quale promessa firmi?"
const SCREEN_SUBTITLE: String = "Confronta premio, perdita e Segno. Poi firma."
const CLOSED_SCREEN_TITLE: String = "BANCO E REGISTRO"
const CLOSED_SCREEN_SUBTITLE: String = "Apertura del verbale"
const Palette = preload("res://scripts/ui/manifesto_palette.gd")
const REGISTRY_RITUAL_BACKGROUND: Texture2D = preload("res://assets/ui/generated/registry_counter_unified.png")
const Volume = preload("res://scripts/ui/registry_volume.gd")
const InkAction = preload("res://scripts/ui/registry_ink_action.gd")
const SignatureOverlay = preload("res://scripts/ui/registry_signature_overlay.gd")
var _volume: Control
const REGISTRY_TABLE_STATE_NORMAL: StringName = &"normal"
const REGISTRY_TABLE_STATE_FOCUS: StringName = &"focus"
const REGISTRY_TABLE_STATE_PRESSED: StringName = &"pressed"
const REGISTRY_TABLE_STATE_DISABLED: StringName = &"disabled"
const REGISTRY_TABLE_STATE_META: StringName = &"registry_table_state"
const PROMISE_SIGNATURE_STATE_NORMAL: StringName = &"normal"
const PROMISE_SIGNATURE_STATE_SELECTED: StringName = &"selected"
const PROMISE_SIGNATURE_STATE_SIGNED: StringName = &"signed"
const PROMISE_SIGNATURE_STATE_DISABLED: StringName = &"disabled"
const PROMISE_SIGNATURE_STATE_META: StringName = &"registry_promise_signature_state"
const BOOK_TITLE_PULSE_SPEED: float = 1.15
const BOOK_DROP_OFFSET: Vector2 = Vector2(0.0, -34.0)
const BOOK_DROP_SECONDS: float = 0.22
const BOOK_OPEN_SECONDS: float = 0.24
const BOOK_SETTLE_SECONDS: float = 0.12
const BOOK_CONTENT_REVEAL_SECONDS: float = 0.18
const CONTRACT_WRITE_SECONDS: float = 0.35
const PAGE_IDLE_DRIFT_PIXELS: float = 1.4

@onready var left_select_button: Button = $CenterContainer/BookFrame/LeftPage/Btn_Select_Left as Button
@onready var right_select_button: Button = $CenterContainer/BookFrame/RightPage/Btn_Select_Right as Button
@onready var left_sign_button: Button = $CenterContainer/BookFrame/LeftPage/Btn_Sign_Left as Button
@onready var right_sign_button: Button = $CenterContainer/BookFrame/RightPage/Btn_Sign_Right as Button
@onready var left_sign_label: Label = $CenterContainer/BookFrame/LeftPage/Btn_Sign_Left/Lbl_Sign_Left as Label
@onready var right_sign_label: Label = $CenterContainer/BookFrame/RightPage/Btn_Sign_Right/Lbl_Sign_Right as Label
@onready var arena_background: TextureRect = $BettingArenaBackground as TextureRect
@onready var left_page: Control = $CenterContainer/BookFrame/LeftPage as Control
@onready var right_page: Control = $CenterContainer/BookFrame/RightPage as Control
@onready var left_contract_label: RichTextLabel = $CenterContainer/BookFrame/LeftPage/Content/Rtl_Left_Contract as RichTextLabel
@onready var right_contract_label: RichTextLabel = $CenterContainer/BookFrame/RightPage/Content/Rtl_Right_Contract as RichTextLabel
@onready var left_selection_outline: Control = $CenterContainer/BookFrame/LeftPage/LeftSelectionOutline as Control
@onready var right_selection_outline: Control = $CenterContainer/BookFrame/RightPage/RightSelectionOutline as Control
@onready var header_label: Label = get_node_or_null("CenterContainer/BookFrame/Title") as Label
@onready var book_frame: Control = $CenterContainer/BookFrame as Control
@onready var open_book_bg: Control = $CenterContainer/BookFrame/SpellbookBg as Control
@onready var closed_book_bg: PanelContainer = $CenterContainer/BookFrame/ClosedBookBg as PanelContainer
@onready var closed_intro: Control = $CenterContainer/BookFrame/ClosedIntro as Control
@onready var intro_text: Label = $CenterContainer/BookFrame/ClosedIntro/IntroText as Label
@onready var intro_body: Label = $CenterContainer/BookFrame/ClosedIntro/IntroBodyPanel/IntroBody as Label
@onready var intro_seal: Label = $CenterContainer/BookFrame/ClosedIntro/IntroSealPanel/IntroSeal as Label
@onready var open_book_button: Button = $CenterContainer/BookFrame/ClosedIntro/Btn_Open_Book as Button
@onready var open_book_label: Label = $CenterContainer/BookFrame/ClosedIntro/Btn_Open_Book/Lbl_Open_Book as Label
@onready var banco_title: Label = $CenterContainer/BookFrame/ClosedIntro/BancoPanel/BancoTitle as Label
@onready var banco_note: Label = $CenterContainer/BookFrame/ClosedIntro/BancoPanel/BancoNote as Label
@onready var banco_row: BoxContainer = $CenterContainer/BookFrame/ClosedIntro/BancoPanel/BancoRow as BoxContainer

var selected_bet_id: StringName = &""
var _betting_circle_options: Array[Dictionary] = []
var _has_authoritative_offer: bool = false
var _submit_locked: bool = false
var _opening_locked: bool = false
var _idle_time: float = 0.0
var _left_page_base_offsets: Vector4 = Vector4.ZERO
var _right_page_base_offsets: Vector4 = Vector4.ZERO
var _book_base_scale: Vector2 = Vector2.ONE
var _book_base_offsets: Vector4 = Vector4.ZERO
var _nodes_ready: bool = false
var _open_tween: Tween = null
var _contract_write_tween: Tween = null
var _book_content_nodes: Array[CanvasItem] = []
var _book_content_target_modulates: Dictionary = {}
var _awaiting_open_request: bool = false
var _arena_background_default_texture: Texture2D = null
# Vessa's banco renders the last ledger payload; RunManager prices and decides.
var _banco_view: Dictionary = {}
var _bando_view: Dictionary = {}
var _banco_note_text: String = ""
var _banco_toggle_button: Button = null
var _selection_prompt: Label = null
var _closed_bando_nodes: Array[CanvasItem] = []
var _last_select_msec: int = 0
var _pending_sign_button: Button = null
var _signature_accepted: bool = false
var _preserved_selection_for_banco: StringName = &""
var _returning_from_banco: bool = false
var _swallow_double_click_release: bool = false
var _ui_scale_factor: float = 1.0

func _ready() -> void:
	_nodes_ready = true
	visible = false
	_apply_manifesto_surfaces()
	_build_volume_presentation()
	GameEvents.bet_placed.connect(_on_signature_accepted)
	_refresh_localized_text()
	left_select_button.pressed.connect(_on_select_left_pressed)
	right_select_button.pressed.connect(_on_select_right_pressed)
	left_sign_button.pressed.connect(_on_sign_left_pressed)
	right_sign_button.pressed.connect(_on_sign_right_pressed)
	if open_book_button != null:
		open_book_button.pressed.connect(_on_open_book_pressed)
		open_book_button.mouse_entered.connect(_on_open_book_focus_entered)
		open_book_button.mouse_exited.connect(_on_open_book_focus_exited)
		open_book_button.focus_entered.connect(_on_open_book_focus_entered)
		open_book_button.focus_exited.connect(_on_open_book_focus_exited)
		open_book_button.button_down.connect(_on_open_book_button_down)
		open_book_button.button_up.connect(_on_open_book_button_up)
	# Exported builds can drop the instance's anchors (binary scene conversion);
	# the circle must always cover the run root so the book sits centred.
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_wire_banco()
	_wire_button_feedback_sfx()
	# Legacy CI contract token: bet_option_3.visible = false
	_refresh_from_catalog_if_empty()
	_render_pages()
	_reset_button_state()
	if left_page != null:
		_left_page_base_offsets = _layout_offsets(left_page)
	if right_page != null:
		_right_page_base_offsets = _layout_offsets(right_page)
	if book_frame != null:
		_book_base_scale = book_frame.scale
		_book_base_offsets = _layout_offsets(book_frame)
	if arena_background != null:
		_arena_background_default_texture = arena_background.texture
	_build_book_content_node_list()
	if GameEvents != null and GameEvents.has_signal("settings_changed"):
		var settings_callable: Callable = Callable(self, "_on_settings_changed")
		if not GameEvents.settings_changed.is_connected(settings_callable):
			GameEvents.settings_changed.connect(settings_callable)
	if GameEvents != null and GameEvents.has_signal("request_show_main_menu"):
		GameEvents.request_show_main_menu.connect(_clear_banco_preserved_selection)
	if GameEvents != null and GameEvents.has_signal("run_started"):
		GameEvents.run_started.connect(_clear_banco_preserved_selection)
	if GameEvents != null and GameEvents.has_signal("run_ended"):
		GameEvents.run_ended.connect(_clear_banco_preserved_selection.unbind(2))

func _clear_banco_preserved_selection() -> void:
	_preserved_selection_for_banco = &""
	_returning_from_banco = false

func _apply_manifesto_surfaces() -> void:
	Kit.apply_document(open_book_bg, &"ink")
	Kit.apply_document(closed_book_bg, &"ink")
	for page: Control in [left_page, right_page]:
		Kit.apply_document(page.get_node("LeftPaper" if page == left_page else "RightPaper"))
	for label: RichTextLabel in [left_contract_label, right_contract_label]:
		Kit.apply_rich_text(label)
	for button: Button in [left_select_button, right_select_button]:
		Kit.apply_page_selection(button)
	for label: Label in [header_label, intro_body, intro_seal, banco_note]:
		Kit.apply_label(label)
	banco_note.add_theme_font_size_override("font_size", Kit.SERVICE_SIZE)
	for label: Label in [intro_text, banco_title]:
		Kit.apply_label(label, &"title")
	banco_title.add_theme_font_size_override("font_size", Kit.ACTION_COMPACT)
	Kit.apply_document(intro_body.get_parent() as Control, &"ink")
	(intro_seal.get_parent() as Control).add_theme_stylebox_override("panel", StyleBoxEmpty.new())
	# Native Button text is the single printed CTA; keep legacy labels as bindings.
	open_book_label.hide()
	left_sign_label.hide()
	right_sign_label.hide()
	Kit.apply_action(open_book_button, &"paper", true)

func _build_volume_presentation() -> void:
	# Keep the HUD and all original native inputs. The illustration is passive.
	var stage := book_frame.get_parent() as Control
	stage.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	resized.connect(_layout_volume_stage)
	_layout_volume_stage()
	book_frame.custom_minimum_size = Vector2.ZERO
	book_frame.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	arena_background.texture = REGISTRY_RITUAL_BACKGROUND
	arena_background.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	arena_background.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	get_node("OverlayDim").hide()
	_volume = Volume.new()
	_volume.name = "RegistryVolume"
	book_frame.add_child(_volume)
	book_frame.move_child(_volume, 0)
	_volume.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for shell: Control in [open_book_bg, closed_book_bg]:
		shell.self_modulate.a = 0.0
		for child: CanvasItem in shell.get_children():
			child.hide()
	_place_on_book(header_label, Rect2(0.24, 0.015, 0.52, 0.065))
	Kit.apply_label(header_label, &"title", Kit.Palette.IVORY)
	preload("res://scripts/ui/registry_lettering.gd").apply(header_label, 25)
	var header_bg := StyleBoxFlat.new()
	header_bg.bg_color = Color(Palette.PORTICO, 0.86)
	header_bg.border_color = Color(Palette.BRASS, 0.45)
	header_bg.border_width_bottom = 2
	header_bg.content_margin_left = 14
	header_bg.content_margin_right = 14
	header_label.add_theme_stylebox_override("normal", header_bg)
	_banco_toggle_button = Button.new()
	_banco_toggle_button.name = "Btn_Banco_Toggle"
	_banco_toggle_button.focus_mode = Control.FOCUS_ALL
	_banco_toggle_button.autowrap_mode = TextServer.AUTOWRAP_OFF
	book_frame.add_child(_banco_toggle_button)
	_place_on_book(_banco_toggle_button, Rect2(0.77, 0.018, 0.20, 0.062))
	Kit.apply_primary_button(_banco_toggle_button, true)
	_banco_toggle_button.add_theme_font_size_override("font_size", 15)
	_banco_toggle_button.pressed.connect(_on_banco_toggle_pressed)
	_selection_prompt = Label.new()
	_selection_prompt.name = "SelectionPrompt"
	_selection_prompt.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_selection_prompt.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_selection_prompt.mouse_filter = Control.MOUSE_FILTER_IGNORE
	book_frame.add_child(_selection_prompt)
	_place_on_book(_selection_prompt, Rect2(0.46, 0.912, 0.52, 0.068))
	Kit.apply_body(_selection_prompt, Palette.IVORY)
	_selection_prompt.add_theme_font_size_override("font_size", 15)
	var prompt_bg := StyleBoxFlat.new()
	prompt_bg.bg_color = Color(Palette.PORTICO, 0.88)
	prompt_bg.border_color = Color(Palette.BRASS, 0.42)
	prompt_bg.border_width_top = 1
	prompt_bg.content_margin_left = 10
	prompt_bg.content_margin_right = 10
	_selection_prompt.add_theme_stylebox_override("normal", prompt_bg)
	for index: int in range(2):
		var page: Control = left_page if index == 0 else right_page
		_place_on_book(page, Rect2(0.155 if index == 0 else 0.545, 0.215, 0.305, 0.585))
		page.get_node("LeftPaper" if index == 0 else "RightPaper").hide()
		var content := page.get_node("Content") as Control
		_place_on_book(content, Rect2(0, 0, 1, 0.78))
		var signature: Button = left_sign_button if index == 0 else right_sign_button
		_place_on_book(signature, Rect2(0.06, 0.79, 0.88, 0.12))
		var ink := InkAction.new()
		ink.name = "InkRule"
		signature.add_child(ink)
		var selector: Button = left_select_button if index == 0 else right_select_button
		selector.focus_mode = Control.FOCUS_NONE
	left_sign_button.focus_neighbor_right = right_sign_button.get_path()
	left_sign_button.focus_next = right_sign_button.get_path()
	right_sign_button.focus_neighbor_left = left_sign_button.get_path()
	right_sign_button.focus_next = left_sign_button.get_path()
	# Closed-book services remain available beside the physical cover.
	for portrait: String in ["OrvoPortrait", "VessaPortrait"]:
		var node := closed_intro.get_node_or_null(portrait) as CanvasItem
		if node != null: node.hide()
	_place_on_book(open_book_button, Rect2(0.60, 0.34, 0.32, 0.13))
	_place_on_book(banco_title.get_parent(), Rect2(0.035, 0.14, 0.46, 0.78))
	var writ := preload("res://scripts/ui/banco_paper.gd").new()
	writ.name = "BandoPaper"
	closed_intro.add_child(writ)
	closed_intro.move_child(writ, 0)
	_place_on_book(writ, Rect2(0.035, 0.10, 0.45, 0.225))
	var mark := TextureRect.new()
	mark.name = "BandoSeal"
	mark.texture = preload("res://assets/ui/generated/bando_single_seal.png")
	mark.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	mark.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	mark.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	mark.mouse_filter = Control.MOUSE_FILTER_IGNORE
	closed_intro.add_child(mark)
	_place_on_book(mark, Rect2(0.052, 0.15, 0.056, 0.12))
	_place_on_book(intro_text, Rect2(0.115, 0.125, 0.335, 0.05))
	_place_on_book(intro_body.get_parent(), Rect2(0.115, 0.17, 0.335, 0.105))
	_place_on_book(intro_seal.get_parent(), Rect2(0.115, 0.27, 0.335, 0.035))
	# Bando is already one clean line in the top bar; hide the duplicate closed-book writ.
	_closed_bando_nodes = [writ, mark, intro_text, intro_body.get_parent() as CanvasItem, intro_seal.get_parent() as CanvasItem]
	for dup: CanvasItem in _closed_bando_nodes:
		if dup != null:
			dup.hide()
	var signboard := preload("res://scripts/ui/banco_paper.gd").new()
	signboard.name = "BancoSignboard"
	closed_intro.add_child(signboard)
	closed_intro.move_child(signboard, 0)
	_place_on_book(signboard, Rect2(0.035, 0.14, 0.46, 0.09))
	for label: Label in [intro_text, intro_body, intro_seal]:
		label.add_theme_font_override("font", Handwriting.FONT)
		label.add_theme_color_override("font_color", Handwriting.INK)
		label.add_theme_color_override("font_shadow_color", Color.TRANSPARENT)
		label.material = Handwriting.material()
		label.add_theme_font_size_override("font_size", 18)
	for panel: Control in [intro_body.get_parent(), intro_seal.get_parent()]:
		panel.add_theme_stylebox_override("panel", StyleBoxEmpty.new())
		var old := panel.get_node_or_null("ManifestoDocument") as CanvasItem
		if old: old.hide()
	banco_title.get_parent().add_theme_constant_override("separation", 3)
	banco_title.get_parent().alignment = BoxContainer.ALIGNMENT_BEGIN
	banco_row.add_theme_constant_override("separation", 3)
	banco_title.add_theme_font_size_override("font_size", 21)
	banco_title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	banco_title.add_theme_font_override("font", Handwriting.FONT)
	banco_title.add_theme_color_override("font_color", Handwriting.INK)
	banco_title.add_theme_color_override("font_shadow_color", Color.TRANSPARENT)
	banco_title.material = Handwriting.material()
	banco_title.custom_minimum_size.y = 50
	banco_note.add_theme_font_size_override("font_size", 14)
	for button: Button in banco_row.get_children():
		var paper := preload("res://scripts/ui/banco_receipt.gd").new()
		paper.name = "PixelRitualObject"
		button.add_child(paper)
	var engraving := preload("res://scripts/ui/registry_cover_action.gd").new()
	engraving.tile = -2
	engraving.name = "PixelRitualObject"
	open_book_button.add_child(engraving)
	open_book_label.hide()
	for label: RichTextLabel in [left_contract_label, right_contract_label]:
		Handwriting.apply(label)

func _layout_volume_stage() -> void:
	var factor: float = minf(size.x / 1280.0, size.y / 720.0)
	var factor_changed: bool = not is_equal_approx(factor, _ui_scale_factor)
	_ui_scale_factor = maxf(factor, 0.5)
	var inset: float = preload("res://scripts/ui/ritual_status_header.gd").CONTENT_TOP * factor
	(book_frame.get_parent() as Control).offset_top = inset
	arena_background.offset_top = inset
	if banco_title != null:
		banco_title.custom_minimum_size.y = 50 * factor
		banco_title.add_theme_font_size_override("font_size", roundi(21 * factor))
	if header_label != null:
		preload("res://scripts/ui/registry_lettering.gd").apply(header_label, roundi(25 * _ui_scale_factor))
	if _banco_toggle_button != null:
		_banco_toggle_button.add_theme_font_size_override("font_size", roundi(15 * _ui_scale_factor))
	if _selection_prompt != null:
		_selection_prompt.add_theme_font_size_override("font_size", roundi(15 * _ui_scale_factor))
	if factor_changed and _nodes_ready:
		for label: RichTextLabel in [left_contract_label, right_contract_label]:
			if label != null:
				var body_px: int = roundi(Handwriting.BODY_SIZE * _ui_scale_factor)
				for role: String in ["normal_font_size", "bold_font_size", "italics_font_size", "bold_italics_font_size", "mono_font_size"]:
					label.add_theme_font_size_override(role, body_px)
		_render_pages()
		_update_sigilla_state()

func _place_on_book(control: Control, rect: Rect2) -> void:
	control.set_anchor(SIDE_LEFT, rect.position.x)
	control.set_anchor(SIDE_TOP, rect.position.y)
	control.set_anchor(SIDE_RIGHT, rect.end.x)
	control.set_anchor(SIDE_BOTTOM, rect.end.y)
	for side: int in [SIDE_LEFT, SIDE_TOP, SIDE_RIGHT, SIDE_BOTTOM]:
		control.set_offset(side, 0)

func _on_signature_accepted(bet_id: String, _stake: int, _odds: float) -> void:
	# Acceptance, not hover or optimistic selection, creates the ink trace, sound, and close.
	if not _submit_locked or bet_id != String(selected_bet_id):
		return
	_signature_accepted = true
	if _pending_sign_button != null:
		_set_promise_signature_state(_pending_sign_button, PROMISE_SIGNATURE_STATE_SIGNED)
	_update_sigilla_state()
	_play_sfx(&"registry_promise_sign")
	var overlay := SignatureOverlay.new()
	get_tree().current_scene.add_child(overlay)
	overlay.present(self, 0 if selected_bet_id == _offer_id_at(0) else 1)
	close()

func _notification(what: int) -> void:
	if what == NOTIFICATION_TRANSLATION_CHANGED:
		if not _nodes_ready:
			return
		_refresh_localized_text()
		_render_pages()

func _refresh_localized_text() -> void:
	if header_label != null:
		header_label.visible = true
		header_label.text = tr(CLOSED_SCREEN_TITLE if _awaiting_open_request else SCREEN_TITLE)
	if left_sign_label != null:
		left_sign_label.text = tr("FIRMA")
	if right_sign_label != null:
		right_sign_label.text = tr("FIRMA")
	_render_bando_intro()
	if open_book_label != null:
		open_book_label.text = tr("APRI IL REGISTRO")
		open_book_button.text = "APRI IL REGISTRO"
	_render_pages()

func _wire_banco() -> void:
	if banco_row != null:
		for button_node: Node in banco_row.get_children():
			var button: Button = button_node as Button
			if button == null:
				continue
			var item_id: String = String(button.name).trim_prefix("Btn_Banco_")
			button.pressed.connect(_on_banco_pressed.bind(item_id))
	if GameEvents != null and GameEvents.has_signal("ledger_changed"):
		var ledger_callable: Callable = Callable(self, "_on_ledger_changed")
		if not GameEvents.ledger_changed.is_connected(ledger_callable):
			GameEvents.ledger_changed.connect(ledger_callable)
	if GameEvents != null and GameEvents.has_signal("bando_changed"):
		var bando_callable: Callable = Callable(self, "_on_bando_changed")
		if not GameEvents.bando_changed.is_connected(bando_callable):
			GameEvents.bando_changed.connect(bando_callable)
	_render_banco()

func _on_bando_changed(payload: Dictionary) -> void:
	_bando_view = payload.duplicate()
	_render_bando_intro()

# The closed Registry is where Orvo announces the percorso's bando.
func _render_bando_intro() -> void:
	var open_bando: bool = str(_bando_view.get("status", "")) == "open"
	if intro_text != null:
		intro_text.text = tr("IL BANDO DI ORVO") if open_bando else tr("IL REGISTRO È CHIUSO")
	if intro_body != null:
		if open_bando:
			intro_body.text = "%s\n%s" % [
				tr("Incassa %d Gloria entro l'arena %d.") % [int(_bando_view.get("quota", 0)), int(_bando_view.get("deadline", 0))],
				tr("Al bando chiuso: Denari +%d e un gradino.") % int(_bando_view.get("denari", 0)),
			]
		else:
			intro_body.text = "%s\n%s" % [
				tr("Il Registro è pronto per la firma."),
				tr("Ogni patto lascia un segno."),
			]
	if open_bando and bool(_bando_view.get("last", false)):
		intro_body.text = "%s\n%s" % [
			tr("Incassa %d Gloria entro l'arena %d.") % [int(_bando_view.quota), int(_bando_view.deadline)],
			tr("Lauro ne farà l'ultima strofa."),
		]
		intro_seal.text = tr("ULTIMO BANDO")
		return
	if intro_seal != null:
		var steps: int = int(_bando_view.get("steps", 0))
		if open_bando and steps > 0:
			intro_seal.text = tr("Gradino %d di %d") % [mini(int(_bando_view.get("step", 0)) + 1, steps), steps]
		else:
			intro_seal.text = tr("I    II    III")

func _on_ledger_changed(payload: Dictionary) -> void:
	_banco_view = payload.get("banco", {}) as Dictionary
	var note: String = str(payload.get("note", ""))
	if note != "":
		# Ledger notes carry the amount as %d: the key stays translatable.
		_banco_note_text = tr(note) % absi(int(payload.get("delta", 0))) if note.contains("%d") else tr(note)
	_render_banco()

func _on_banco_pressed(item_id: String) -> void:
	if not bool(_banco_view.get("open", false)):
		return
	_play_sfx(&"banco_purchase")
	if GameEvents != null and GameEvents.has_signal("request_banco_purchase"):
		GameEvents.request_banco_purchase.emit(item_id)

func _on_banco_toggle_pressed() -> void:
	if _opening_locked or _submit_locked or _awaiting_open_request:
		return
	_preserved_selection_for_banco = selected_bet_id
	_returning_from_banco = false
	_play_sfx(&"button_click")
	_show_closed_intro()
	call_deferred("_focus_open_book")

func _render_banco() -> void:
	if not _nodes_ready:
		return
	var denari: int = int(_banco_view.get("denari", 0))
	var banco_closed: bool = bool(_banco_view.get("closed", false))
	if _banco_toggle_button != null:
		_banco_toggle_button.text = "%s · %d" % [tr("BANCO"), denari]
		_banco_toggle_button.visible = not _awaiting_open_request and not banco_closed
		_banco_toggle_button.disabled = _opening_locked or _submit_locked
	if banco_title != null:
		banco_title.text = "%s  ·  %s" % [tr("BANCO DI VESSA"), tr("Conto %d Denari") % denari]
	var items: Array = _banco_view.get("items", []) as Array
	if banco_row != null:
		for button_node: Node in banco_row.get_children():
			var button: Button = button_node as Button
			if button == null:
				continue
			var item_id: String = String(button.name).trim_prefix("Btn_Banco_")
			var item: Dictionary = {}
			for item_value: Variant in items:
				if item_value is Dictionary and str((item_value as Dictionary).get("id", "")) == item_id:
					item = item_value as Dictionary
			button.visible = not item.is_empty()
			var available: bool = bool(item.get("available", false))
			var price: int = int(item.get("price", 0))
			button.disabled = not available
			var price_line: String = tr("%d Denari") % price
			if not available and not banco_closed and denari < price:
				price_line = "%s · %s" % [price_line, tr("Denari insufficienti")]
			button.text = "%s\n%s\n%s" % [
				tr(str(item.get("title", ""))),
				tr(str(item.get("text", ""))),
				price_line,
			]
			Kit.apply_action(button, &"paper", true, false, Kit.ACTION_COMPACT, false, true)
	if banco_note != null:
		var note: String = _banco_note_text
		if banco_closed:
			note = tr("Vessa ha chiuso il banco. Il conto resta all'ultima cifra.")
		elif bool(_banco_view.get("in_debt", false)):
			note = tr("Conto in debito. La quietanza vale doppio; salda il conto per riaprire il banco.")
		elif bool(_banco_view.get("insured", false)):
			note = tr("La posta di questa arena è assicurata.")
		banco_note.text = note

func set_offers(bets: Array[Dictionary]) -> void:
	_clear_banco_preserved_selection()
	_has_authoritative_offer = true
	var reopen: bool = visible and _nodes_ready
	if _open_tween != null and _open_tween.is_valid():
		_open_tween.kill()
	if _contract_write_tween != null and _contract_write_tween.is_valid():
		_contract_write_tween.kill()
	_betting_circle_options = []
	for bet in bets:
		if _betting_circle_options.size() >= 2:
			break
		var mapped: Dictionary = _map_offer_for_display(bet)
		if mapped.is_empty():
			continue
		if not BetCatalog.level3_active_bet_ids().has(StringName(str(mapped.get("id", "")))):
			continue
		_betting_circle_options.append(mapped)
	if _betting_circle_options.is_empty():
		push_warning("Registry: authoritative offer is empty; signature unavailable")
	_reset_interaction_lock()
	_apply_default_selection()
	_render_pages()
	_reset_button_state()
	if reopen:
		_show_closed_intro()

func open() -> void:
	_clear_banco_preserved_selection()
	reset()
	visible = true
	_show_closed_intro()
	# Open the Registry directly onto the two promises when an authoritative offer is ready.
	# Banco remains accessible before signing via Btn_Banco_Toggle.
	if not _betting_circle_options.is_empty():
		_awaiting_open_request = false
		_play_open_animation()
	else:
		call_deferred("_focus_open_book")
	if GameEvents.has_signal("modal_opened"):
		GameEvents.modal_opened.emit("betting_circle")

func close() -> void:
	_clear_banco_preserved_selection()
	_swallow_double_click_release = false
	if _open_tween != null and _open_tween.is_valid():
		_open_tween.kill()
	if _contract_write_tween != null and _contract_write_tween.is_valid():
		_contract_write_tween.kill()
	_awaiting_open_request = false
	_opening_locked = false
	_hide_closed_intro()
	_set_book_input_enabled(true)
	_show_book_open_state()
	_set_registry_background_active(false)
	_show_book_content_immediate()
	_show_contract_text_immediate()
	visible = false
	if left_page != null:
		_shift_layout(left_page, _left_page_base_offsets, 0.0)
	if right_page != null:
		_shift_layout(right_page, _right_page_base_offsets, 0.0)
	if book_frame != null:
		book_frame.scale = _book_base_scale
		_set_book_drop(0.0)
	_reset_interaction_lock()
	if GameEvents.has_signal("modal_closed"):
		GameEvents.modal_closed.emit("betting_circle")

func reset() -> void:
	if _open_tween != null and _open_tween.is_valid():
		_open_tween.kill()
	if _contract_write_tween != null and _contract_write_tween.is_valid():
		_contract_write_tween.kill()
	_reset_interaction_lock()
	_refresh_from_catalog_if_empty()
	_apply_default_selection()
	_render_pages()
	_reset_button_state()

func _play_open_animation() -> void:
	if book_frame == null:
		return
	if _open_tween != null and _open_tween.is_valid():
		_open_tween.kill()
	_opening_locked = true
	_set_book_input_enabled(false)
	if _book_content_target_modulates.is_empty():
		_hide_book_content_for_opening()
	_hide_closed_intro()
	if _is_reduced_motion():
		_show_book_open_state()
		_show_book_content_immediate()
		_show_contract_text_immediate()
		_finish_open_animation()
		return
	_show_book_closed_state()
	modulate = Color(1.0, 1.0, 1.0, 1.0)
	_open_tween = create_tween()
	_open_tween.set_trans(Tween.TRANS_QUAD)
	_open_tween.set_ease(Tween.EASE_IN_OUT)
	_open_tween.tween_property(_volume, "opening", 1.0, 0.34)
	_open_tween.tween_callback(_finish_open_animation)

func _show_closed_intro() -> void:
	if _open_tween != null and _open_tween.is_valid():
		_open_tween.kill()
	if _contract_write_tween != null and _contract_write_tween.is_valid():
		_contract_write_tween.kill()
	_awaiting_open_request = true
	_opening_locked = true
	_hide_book_content_for_opening()
	_prepare_contract_text_for_writing()
	_show_book_closed_state()
	modulate = Color(1.0, 1.0, 1.0, 1.0)
	if header_label != null:
		header_label.visible = true
		header_label.modulate = Color(1.0, 1.0, 1.0, 1.0)
		header_label.text = tr(CLOSED_SCREEN_TITLE)
	_set_registry_background_active(true)
	if book_frame != null:
		book_frame.pivot_offset = book_frame.size * 0.5
		_set_book_drop(0.0)
		book_frame.scale = _book_base_scale
	if closed_intro != null:
		closed_intro.visible = true
		closed_intro.modulate = Color(1.0, 1.0, 1.0, 1.0)
	if open_book_button != null:
		open_book_button.disabled = false
	if _banco_toggle_button != null:
		_banco_toggle_button.visible = false
	if _selection_prompt != null:
		_selection_prompt.visible = false
	_set_registry_table_closed_state(REGISTRY_TABLE_STATE_NORMAL)
	_set_book_input_enabled(false)

func _hide_closed_intro() -> void:
	if closed_intro != null:
		closed_intro.visible = false
	if open_book_button != null:
		open_book_button.disabled = true
	_set_registry_table_closed_state(REGISTRY_TABLE_STATE_DISABLED)

func _on_open_book_pressed() -> void:
	if not _awaiting_open_request:
		return
	_returning_from_banco = _preserved_selection_for_banco != &""
	_play_sfx(&"registry_table_open")
	_awaiting_open_request = false
	_play_open_animation()

func _on_open_book_focus_entered() -> void:
	if not _awaiting_open_request or open_book_button == null or open_book_button.disabled:
		return
	_set_registry_table_closed_state(REGISTRY_TABLE_STATE_FOCUS)

func _on_open_book_focus_exited() -> void:
	if not _awaiting_open_request or open_book_button == null or open_book_button.disabled:
		return
	if open_book_button.is_hovered():
		return
	_set_registry_table_closed_state(REGISTRY_TABLE_STATE_NORMAL)

func _on_open_book_button_down() -> void:
	if not _awaiting_open_request or open_book_button == null or open_book_button.disabled:
		return
	_set_registry_table_closed_state(REGISTRY_TABLE_STATE_PRESSED)

func _on_open_book_button_up() -> void:
	if not _awaiting_open_request or open_book_button == null or open_book_button.disabled:
		return
	var next_state: StringName = REGISTRY_TABLE_STATE_FOCUS if open_book_button.has_focus() or open_book_button.is_hovered() else REGISTRY_TABLE_STATE_NORMAL
	_set_registry_table_closed_state(next_state)

func _set_registry_table_closed_state(state: StringName) -> void:
	if closed_book_bg == null:
		return
	if open_book_button != null:
		open_book_button.set_meta(REGISTRY_TABLE_STATE_META, state)
		Kit.apply_action(open_book_button, &"paper", true)

func _build_book_content_node_list() -> void:
	_book_content_nodes = [] as Array[CanvasItem]
	for node: CanvasItem in [header_label, left_page, right_page]:
		if node != null:
			_book_content_nodes.append(node)

func _hide_book_content_for_opening() -> void:
	_book_content_target_modulates.clear()
	for node: CanvasItem in _book_content_nodes:
		_book_content_target_modulates[node] = node.modulate
		node.visible = false
		var hidden_modulate: Color = node.modulate
		hidden_modulate.a = 0.0
		node.modulate = hidden_modulate

func _reveal_book_content() -> void:
	if header_label != null:
		header_label.text = "%s\n%s" % [tr(SCREEN_TITLE), tr(SCREEN_SUBTITLE)]
	_set_registry_background_active(false)
	for node: CanvasItem in _book_content_nodes:
		node.visible = true

func _show_book_content_immediate() -> void:
	if header_label != null:
		header_label.text = tr(SCREEN_TITLE)
	_set_registry_background_active(false)
	for node: CanvasItem in _book_content_nodes:
		node.visible = true
		if _book_content_target_modulates.has(node):
			var target_modulate: Color = _book_content_target_modulates[node] as Color
			target_modulate.a = maxf(target_modulate.a, 1.0)
			node.modulate = target_modulate
		else:
			node.modulate.a = 1.0
	_book_content_target_modulates.clear()
	_force_contract_text_readable()

func _prepare_contract_text_for_writing() -> void:
	for contract_label: RichTextLabel in [left_contract_label, right_contract_label]:
		if contract_label != null:
			contract_label.visible_characters = 0

func _show_contract_text_immediate() -> void:
	for contract_label: RichTextLabel in [left_contract_label, right_contract_label]:
		if contract_label != null:
			contract_label.visible = true
			contract_label.modulate.a = 1.0
			contract_label.visible_characters = -1

func _force_contract_text_readable() -> void:
	for page: Control in [left_page, right_page]:
		if page != null:
			page.visible = true
			page.modulate.a = 1.0
	_show_contract_text_immediate()

func _start_contract_write_animation() -> void:
	if _contract_write_tween != null and _contract_write_tween.is_valid():
		_contract_write_tween.kill()
	if _is_reduced_motion():
		_show_contract_text_immediate()
		_finish_open_animation()
		return
	_contract_write_tween = create_tween()
	_contract_write_tween.set_trans(Tween.TRANS_LINEAR)
	_contract_write_tween.set_ease(Tween.EASE_IN_OUT)
	var has_contracts: bool = false
	for contract_label: RichTextLabel in [left_contract_label, right_contract_label]:
		if contract_label == null:
			continue
		contract_label.visible_characters = 0
		var total_characters: int = max(contract_label.get_total_character_count(), 1)
		_contract_write_tween.parallel().tween_property(contract_label, "visible_characters", total_characters, CONTRACT_WRITE_SECONDS)
		has_contracts = true
	if has_contracts:
		_contract_write_tween.tween_callback(Callable(self, "_finish_open_animation"))
	else:
		_finish_open_animation()

func _show_book_closed_state() -> void:
	if _volume != null:
		_volume.opening = 0.0
	if open_book_bg != null:
		open_book_bg.visible = false
		open_book_bg.modulate.a = 0.0
	if closed_book_bg != null:
		closed_book_bg.visible = true
		closed_book_bg.modulate.a = 1.0

func _set_registry_background_active(active: bool) -> void:
	if arena_background == null:
		return
	if active:
		arena_background.texture = REGISTRY_RITUAL_BACKGROUND
	elif _arena_background_default_texture != null:
		arena_background.texture = _arena_background_default_texture

func _begin_book_open_swap() -> void:
	if open_book_bg != null:
		open_book_bg.visible = true
		open_book_bg.modulate.a = 0.0

func _show_book_open_shell() -> void:
	if open_book_bg != null:
		open_book_bg.visible = true
	if closed_book_bg != null:
		closed_book_bg.visible = true

func _show_book_open_state() -> void:
	if _volume != null:
		_volume.opening = 1.0
	if open_book_bg != null:
		open_book_bg.visible = true
		open_book_bg.modulate.a = 1.0
	if closed_book_bg != null:
		closed_book_bg.visible = false
		closed_book_bg.modulate.a = 0.0

func _finish_open_animation() -> void:
	_opening_locked = false
	_show_book_open_state()
	_show_book_content_immediate()
	_show_contract_text_immediate()
	if book_frame != null:
		_set_book_drop(0.0)
		book_frame.scale = _book_base_scale
	if _banco_toggle_button != null:
		_banco_toggle_button.visible = not bool(_banco_view.get("closed", false))
		_banco_toggle_button.disabled = false
	if _selection_prompt != null:
		_selection_prompt.visible = true
		_update_selection_prompt()
	if _returning_from_banco and _preserved_selection_for_banco != &"":
		if _offer_index_of(_preserved_selection_for_banco) >= 0:
			selected_bet_id = _preserved_selection_for_banco
	_clear_banco_preserved_selection()
	_apply_selection_visual()
	_update_sigilla_state()
	_set_book_input_enabled(true)
	_configure_open_focus_ring()
	call_deferred("restore_focus_preserving_selection")

func _update_page_idle_motion() -> void:
	if _is_reduced_motion():
		_restore_page_positions()
		return
	if _opening_locked or _awaiting_open_request or _submit_locked:
		return
	if left_page != null:
		_shift_layout(left_page, _left_page_base_offsets, sin(_idle_time * 0.72) * PAGE_IDLE_DRIFT_PIXELS)
	if right_page != null:
		_shift_layout(right_page, _right_page_base_offsets, sin(_idle_time * 0.68 + 0.8) * PAGE_IDLE_DRIFT_PIXELS)

func _layout_offsets(control: Control) -> Vector4:
	return Vector4(control.offset_left, control.offset_top, control.offset_right, control.offset_bottom)

# Book and pages move through their anchored offsets, never an absolute position,
# so a layout pass or window change cannot strand them off centre.
func _shift_layout(control: Control, base: Vector4, shift_y: float) -> void:
	if control == null:
		return
	control.offset_left = base.x
	control.offset_top = base.y + shift_y
	control.offset_right = base.z
	control.offset_bottom = base.w + shift_y

func _set_book_drop(shift_y: float) -> void:
	_shift_layout(book_frame, _book_base_offsets, shift_y)

func _restore_page_positions() -> void:
	if left_page != null:
		_shift_layout(left_page, _left_page_base_offsets, 0.0)
	if right_page != null:
		_shift_layout(right_page, _right_page_base_offsets, 0.0)

func _is_reduced_motion() -> bool:
	return SaveManager != null and SaveManager.has_method("get_reduced_motion") and SaveManager.get_reduced_motion()

func _on_settings_changed(payload: Dictionary) -> void:
	if not payload.has("reduced_motion") or not bool(payload.get("reduced_motion", false)):
		return
	if _open_tween != null and _open_tween.is_valid():
		_open_tween.kill()
	if _contract_write_tween != null and _contract_write_tween.is_valid():
		_contract_write_tween.kill()
	if visible and not _awaiting_open_request:
		_finish_open_animation()
	_restore_page_positions()

func _is_covered_by_overlay() -> bool:
	var root_scene := get_tree().current_scene if is_inside_tree() else null
	if root_scene == null:
		return false
	var prologue := root_scene.get_node_or_null("OpeningPrologue")
	if prologue != null:
		if bool(prologue.get("_active")):
			return true
		var seat_case := prologue.get_node_or_null("SeatCase") as Control
		if seat_case != null and seat_case.visible:
			return true
	var ui_layer := root_scene.get_node_or_null("UI")
	if ui_layer != null:
		var scars_detail := ui_layer.get("scars_detail_panel") as Control
		if scars_detail != null and scars_detail.visible:
			return true
	return false

func _focus_open_book() -> void:
	if _is_covered_by_overlay():
		return
	if open_book_button != null and open_book_button.visible and not open_book_button.disabled:
		open_book_button.grab_focus()

func _focus_first_signature() -> void:
	if _is_covered_by_overlay():
		return
	for button: Button in [left_sign_button, right_sign_button]:
		if button != null and button.visible and not button.disabled:
			button.grab_focus()
			return

func _offer_index_of(bet_id: StringName) -> int:
	if bet_id == &"":
		return -1
	for i: int in range(_betting_circle_options.size()):
		if _offer_id_at(i) == bet_id:
			return i
	return -1

func _configure_open_focus_ring() -> void:
	var ring: Array[Control] = []
	for btn: Button in [left_sign_button, right_sign_button, _banco_toggle_button]:
		if btn != null and btn.visible and not btn.disabled:
			ring.append(btn)
	var root_scene := get_tree().current_scene if is_inside_tree() else null
	if root_scene != null:
		var listen := root_scene.get_node_or_null("OpeningPrologue/EntryCompanion/HBoxContainer/CompanionListen") as Button
		if listen == null:
			var prologue := root_scene.get_node_or_null("OpeningPrologue")
			if prologue != null:
				listen = prologue.get("_companion_listen") as Button
		if listen != null and listen.is_visible_in_tree() and not listen.disabled:
			ring.append(listen)
	if ring.is_empty():
		return
	for i: int in range(ring.size()):
		var cur: Control = ring[i]
		var nxt: Control = ring[(i + 1) % ring.size()]
		var prv: Control = ring[(i - 1 + ring.size()) % ring.size()]
		cur.focus_next = cur.get_path_to(nxt)
		cur.focus_previous = cur.get_path_to(prv)
	if left_sign_button != null and right_sign_button != null:
		left_sign_button.focus_neighbor_right = left_sign_button.get_path_to(right_sign_button)
		right_sign_button.focus_neighbor_left = right_sign_button.get_path_to(left_sign_button)

func restore_focus_preserving_selection() -> void:
	if not visible or _opening_locked or _is_covered_by_overlay():
		return
	if _awaiting_open_request:
		_focus_open_book()
		return
	var idx: int = _offer_index_of(selected_bet_id)
	if idx < 0 and selected_bet_id != &"":
		selected_bet_id = &""
		_apply_selection_visual()
		_update_sigilla_state()
	_configure_open_focus_ring()
	if idx == 1 and right_sign_button != null and right_sign_button.visible and not right_sign_button.disabled:
		right_sign_button.grab_focus()
		return
	_focus_first_signature()

func _input(event: InputEvent) -> void:
	if not visible or _awaiting_open_request or _opening_locked:
		return
	# Consume system-recognized double-clicks (both press and release) on pages
	# and signature buttons so a double-click never confirms a signature.
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed and event.double_click:
			for target: Button in [left_sign_button, right_sign_button, left_select_button, right_select_button]:
				if target != null and target.is_visible_in_tree() and target.get_global_rect().has_point(event.position):
					_swallow_double_click_release = true
					get_viewport().set_input_as_handled()
					return
		elif not event.pressed and _swallow_double_click_release:
			_swallow_double_click_release = false
			get_viewport().set_input_as_handled()
			return
	# Prevent held Enter/Space auto-repeat from triggering a second confirm act.
	if event is InputEventKey and event.echo and (event.is_action("ui_accept") or event.keycode == KEY_ENTER or event.keycode == KEY_KP_ENTER or event.keycode == KEY_SPACE):
		get_viewport().set_input_as_handled()

func _reset_interaction_lock() -> void:
	selected_bet_id = &""
	_submit_locked = false
	_pending_sign_button = null
	_signature_accepted = false
	_last_select_msec = 0
	_set_promise_signature_state(left_sign_button, PROMISE_SIGNATURE_STATE_NORMAL)
	_set_promise_signature_state(right_sign_button, PROMISE_SIGNATURE_STATE_NORMAL)

func _apply_default_selection() -> void:
	# No promise is preselected on entry; the player examines and chooses first.
	selected_bet_id = &""

func _on_select_left_pressed() -> void:
	if _opening_locked or _submit_locked:
		return
	_select_offer_index(0)
	if left_sign_button != null and not left_sign_button.disabled:
		left_sign_button.grab_focus()

func _on_select_right_pressed() -> void:
	if _opening_locked or _submit_locked:
		return
	_select_offer_index(1)
	if right_sign_button != null and not right_sign_button.disabled:
		right_sign_button.grab_focus()

func _select_offer_index(index: int) -> void:
	if index < 0 or index >= _betting_circle_options.size():
		selected_bet_id = &""
	else:
		selected_bet_id = StringName(str(_betting_circle_options[index].get("id", "")))
	_last_select_msec = Time.get_ticks_msec()
	_play_sfx(&"cursor_move")
	_apply_selection_visual()
	_update_sigilla_state()

func _update_selection_prompt() -> void:
	if _selection_prompt == null:
		return
	var chosen_name: String = ""
	for offer: Dictionary in _betting_circle_options:
		if StringName(str(offer.get("id", ""))) == selected_bet_id:
			chosen_name = tr(str(offer.get("name", "")))
			break
	if chosen_name == "":
		_selection_prompt.text = tr("Scegli una promessa.")
	else:
		_selection_prompt.text = tr("%s — Conferma con FIRMA.") % chosen_name

func _reset_button_state() -> void:
	left_select_button.disabled = _opening_locked or _betting_circle_options.size() < 1
	right_select_button.disabled = _opening_locked or _betting_circle_options.size() < 2
	_apply_selection_visual()
	_update_sigilla_state()

func _apply_selection_visual() -> void:
	var left_id: StringName = _offer_id_at(0)
	var right_id: StringName = _offer_id_at(1)
	var left_selected: bool = left_id != &"" and selected_bet_id == left_id
	var right_selected: bool = right_id != &"" and selected_bet_id == right_id
	# A rule identifies the consulted page without tinting its content or signing it.
	left_selection_outline.visible = false
	right_selection_outline.visible = false
	if left_page != null:
		left_page.modulate = Color.WHITE
	if right_page != null:
		right_page.modulate = Color.WHITE
	left_sign_button.set_meta(&"page_selected", left_selected)
	right_sign_button.set_meta(&"page_selected", right_selected)
	_update_selection_prompt()

func _offer_id_at(index: int) -> StringName:
	if index < 0 or index >= _betting_circle_options.size():
		return &""
	return StringName(str(_betting_circle_options[index].get("id", "")))

func _on_sign_left_pressed() -> void:
	if _opening_locked:
		return
	_submit_offer_index(0, left_sign_button)

func _on_sign_right_pressed() -> void:
	if _opening_locked:
		return
	_submit_offer_index(1, right_sign_button)

func _submit_offer_index(index: int, button: Button) -> void:
	if _opening_locked or _submit_locked:
		return
	var offer_id: StringName = _offer_id_at(index)
	if offer_id == &"":
		return
	# First deliberate act selects the promise; a second deliberate act confirms.
	if selected_bet_id != offer_id:
		_select_offer_index(index)
		return
	# Guard against accidental double-click / held-Enter bleed immediately after selecting.
	if Time.get_ticks_msec() - _last_select_msec < 120:
		return
	_submit_selected_offer(button)

func _submit_selected_offer(button: Button) -> void:
	if _opening_locked or _submit_locked or selected_bet_id == &"":
		return
	_submit_locked = true
	_pending_sign_button = button
	_signature_accepted = false
	_update_sigilla_state()
	if GameEvents.has_signal("request_place_bet"):
		GameEvents.request_place_bet.emit(String(selected_bet_id), 0)
	# If RunManager did not accept the bet synchronously, unlock without sound or ink.
	if not _signature_accepted:
		_submit_locked = false
		_pending_sign_button = null
		_update_sigilla_state()

func _set_promise_signature_state(button: Button, state: StringName) -> void:
	if button == null:
		return
	button.set_meta(PROMISE_SIGNATURE_STATE_META, state)
	var is_ready_to_sign: bool = state == PROMISE_SIGNATURE_STATE_SELECTED or state == PROMISE_SIGNATURE_STATE_SIGNED
	button.text = tr("FIRMA") if is_ready_to_sign else tr("SCEGLI")
	# Native accessible text and hit rectangle, with only an ink rule on paper.
	for style: String in ["normal", "hover", "pressed", "disabled", "focus"]:
		button.add_theme_stylebox_override(style, StyleBoxEmpty.new())
	for color: String in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color", "font_disabled_color"]:
		button.add_theme_color_override(color, Color("45271c"))
	button.add_theme_font_override("font", Handwriting.FONT)
	button.add_theme_font_size_override("font_size", roundi(24 * _ui_scale_factor))
	if button.material == null:
		button.material = Handwriting.material()
	button.add_theme_constant_override("outline_size", 0)
	button.queue_redraw()
	var trace := button.get_node_or_null("WaxTrace") as TextureRect
	if trace != null:
		trace.hide()

func _wire_button_feedback_sfx() -> void:
	for button: Button in [open_book_button, left_select_button, right_select_button, left_sign_button, right_sign_button]:
		if button == null:
			continue
		var hover_callable: Callable = Callable(self, "_on_feedback_button_hover").bind(button)
		if not button.mouse_entered.is_connected(hover_callable):
			button.mouse_entered.connect(hover_callable)
		var focus_callable: Callable = Callable(self, "_on_feedback_button_hover").bind(button)
		if not button.focus_entered.is_connected(focus_callable):
			button.focus_entered.connect(focus_callable)

func _on_feedback_button_hover(button: Button) -> void:
	if button == null or button.disabled:
		return
	_play_sfx(&"button_hover")

func _play_sfx(cue: StringName) -> void:
	var feedback: Node = get_tree().get_first_node_in_group("ritual_feedback")
	if feedback != null:
		feedback.call("play_cue", cue, get_viewport().gui_get_focus_owner())
	var sfx_bus: Node = get_node_or_null("/root/SfxBus")
	if sfx_bus == null or not sfx_bus.has_method("play_cue"):
		return
	sfx_bus.call("play_cue", cue)

func _update_sigilla_state() -> void:
	var left_id: StringName = _offer_id_at(0)
	var right_id: StringName = _offer_id_at(1)
	var left_ready: bool = left_id != &"" and not _submit_locked and not _opening_locked
	var right_ready: bool = right_id != &"" and not _submit_locked and not _opening_locked
	_update_promise_signature_button(left_sign_button, left_id, left_ready)
	_update_promise_signature_button(right_sign_button, right_id, right_ready)

func _update_promise_signature_button(button: Button, offer_id: StringName, ready: bool) -> void:
	if button == null:
		return
	var current_state: StringName = button.get_meta(PROMISE_SIGNATURE_STATE_META, PROMISE_SIGNATURE_STATE_NORMAL) as StringName
	if current_state == PROMISE_SIGNATURE_STATE_SIGNED:
		button.disabled = true
		_set_promise_signature_state(button, PROMISE_SIGNATURE_STATE_SIGNED)
		return
	button.disabled = not ready
	if not ready:
		_set_promise_signature_state(button, PROMISE_SIGNATURE_STATE_DISABLED)
	elif offer_id != &"" and selected_bet_id == offer_id:
		_set_promise_signature_state(button, PROMISE_SIGNATURE_STATE_SELECTED)
	else:
		_set_promise_signature_state(button, PROMISE_SIGNATURE_STATE_NORMAL)

func _set_book_input_enabled(enabled: bool) -> void:
	if left_select_button != null:
		left_select_button.disabled = (not enabled) or _betting_circle_options.size() < 1
	if right_select_button != null:
		right_select_button.disabled = (not enabled) or _betting_circle_options.size() < 2
	_update_sigilla_state()

func _render_pages() -> void:
	var left_offer: Dictionary = _offer_or_empty(0)
	var right_offer: Dictionary = _offer_or_empty(1)
	_apply_page(left_offer, left_contract_label)
	_apply_page(right_offer, right_contract_label)

func _offer_or_empty(index: int) -> Dictionary:
	if index < 0 or index >= _betting_circle_options.size():
		return {
			"id": &"",
			"name": EMPTY_PAGE_TITLE,
			"contract": EMPTY_PAGE_BODY,
		}
	return _betting_circle_options[index]

func _apply_page(offer: Dictionary, contract_label: RichTextLabel) -> void:
	if contract_label != null:
		var localized: Dictionary = _map_offer_for_display(offer.source) if offer.has("source") else offer
		contract_label.text = str(localized.get("contract", EMPTY_PAGE_BODY))

func _refresh_from_catalog_if_empty() -> void:
	# Catalog-only previews are allowed until the first authoritative payload.
	if _has_authoritative_offer or not _betting_circle_options.is_empty():
		return
	_rebuild_options_from_catalog()

func _map_offer_for_display(source_offer: Dictionary) -> Dictionary:
	var bet_id: StringName = StringName(str(source_offer.get("id", source_offer.get("bet_id", ""))))
	var title: String = str(source_offer.get("display_title", source_offer.get("name", "")))
	var subtitle: String = str(source_offer.get("display_subtitle", ""))
	var doom_text: String = str(source_offer.get("doom", ""))
	var condition_text: String = str(source_offer.get("condition", ""))
	var pact_text: String = str(source_offer.get("pact", ""))
	if title == "" and bet_id != &"":
		title = BetCatalog.get_level3_display_title(bet_id)
	return {
		"id": bet_id,
		"source": source_offer.duplicate(true),
		"name": title if title != "" else EMPTY_PAGE_TITLE,
		"contract": _format_contract_body(title if title != "" else EMPTY_PAGE_TITLE, subtitle, doom_text, condition_text, pact_text, bet_id, int(source_offer.get("stake_gain", -1)), source_offer.get("seal_conditions", {}) as Dictionary),
	}

func _rebuild_options_from_catalog() -> void:
	_betting_circle_options = []
	var active_ids: Array[StringName] = BetCatalog.level3_active_bet_ids()
	for bet_id: StringName in active_ids:
		if _betting_circle_options.size() >= 2:
			break
		var bet_data: Dictionary = _find_bet_data(bet_id)
		if bet_data.is_empty():
			continue
		var identity: Dictionary = BetCatalog.resolve_bet_identity(bet_id)
		var source: Dictionary = bet_data.duplicate(true)
		source["display_title"] = identity.get("display_title", bet_data.get("name", String(bet_id)))
		source["display_subtitle"] = identity.get("display_subtitle", "")
		_betting_circle_options.append(_map_offer_for_display(source))

func _find_bet_data(bet_id: StringName) -> Dictionary:
	for bet_value: Dictionary in BetCatalog.level3_active_bets():
		var bet_data: Dictionary = bet_value as Dictionary
		if StringName(str(bet_data.get("id", ""))) == bet_id:
			return bet_data
	return {}

func _format_contract_body(title: String, _subtitle: String, doom_text: String, condition_text: String, pact_text: String, bet_id: StringName = &"", stake_gain: int = -1, conditions: Dictionary = {}) -> String:
	# Aligned comparison layout (docs/Neon/01_FLUSSO.md):
	# 1) Title, 2) Odds, 3) If holds / If breaks, 4) Scar consequence in wax accent.
	var lines: Array[String] = []
	var title_text: String = tr(title.strip_edges())
	if title_text != "":
		lines.append("[center]%s[/center]" % Handwriting.heading(title_text, roundi(CONTRACT_TITLE_SIZE * _ui_scale_factor), CONTRACT_TITLE_COLOR))
	var stake_terms: Dictionary = _stake_terms(bet_id, stake_gain)
	if not stake_terms.is_empty():
		var odds_line: String = str(stake_terms.get("odds", ""))
		if odds_line != "":
			lines.append("[center][i]%s[/i][/center]" % _escape_bbcode(odds_line))
		lines.append("%s  %s" % [
			_contract_heading(tr("Se regge"), CONTRACT_HOLDS_COLOR),
			_escape_bbcode(str(stake_terms.get("reward", ""))),
		])
		lines.append("%s  %s" % [
			_contract_heading(tr("Se cede"), CONTRACT_BREAKS_COLOR),
			_escape_bbcode(str(stake_terms.get("breaks", ""))),
		])
	else:
		var holds: Array[String] = _translated_lines(condition_text)
		if not holds.is_empty():
			lines.append(_contract_heading(tr("SE IL PATTO REGGE"), CONTRACT_HOLDS_COLOR))
			lines.append(_escape_bbcode(" ".join(holds)))
	var breaks: Array[String] = _translated_lines(doom_text)
	if not breaks.is_empty():
		var effect_line: String = _strip_effect_prefix(breaks[breaks.size() - 1])
		# Separate the differentiating Scar/Segno in wax accent so identical
		# reward/loss offers immediately reveal what sets them apart.
		lines.append("")
		lines.append("[color=#%s]%s[/color]" % [Palette.WAX.to_html(false), _escape_bbcode(effect_line)])
	var today: String = _seal_conditions_text(conditions)
	if today != "":
		lines.append("[i]%s[/i]" % _escape_bbcode(today))
	var pact_lines: Array[String] = _translated_lines(pact_text)
	if not stake_terms.is_empty():
		pact_lines = []
	if not pact_lines.is_empty():
		lines.append("\n[center][color=#%s]%s[/color][/center]" % [CONTRACT_NOTE_COLOR.to_html(false), _escape_bbcode(" ".join(pact_lines))])
	if lines.is_empty():
		return EMPTY_PAGE_BODY
	return "\n".join(lines)

func _seal_conditions_text(conditions: Dictionary) -> String:
	# Show active Favore, Pressione or Segni only when they actually move the seal.
	if conditions.is_empty():
		return ""
	var helps: Array[String] = []
	var weighs: Array[String] = []
	var favor: int = int(conditions.get("favor", 0))
	if favor > 0:
		helps.append(tr("Favore +%d") % favor)
	elif favor < 0:
		weighs.append(tr("Favore -%d") % -favor)
	var pressure: int = int(conditions.get("pressure", 0))
	if pressure > 0:
		weighs.append(tr("Pressione %d") % pressure)
	if int(conditions.get("scars", 0)) > 0:
		weighs.append(tr("i Segni"))
	var parts: Array[String] = []
	if not helps.is_empty():
		parts.append(tr("A favore: %s.") % ", ".join(helps))
	if not weighs.is_empty():
		parts.append(tr("Contro: %s.") % ", ".join(weighs))
	if parts.is_empty():
		return ""
	return " ".join(parts)

func _stake_terms(bet_id: StringName, stake_gain: int = -1) -> Dictionary:
	if bet_id == &"":
		return {}
	var profile: Dictionary = BetCatalog.get_pact_family_profile(bet_id)
	var odds: String = tr(str(profile.get("odds", "")))
	var gain: int = stake_gain if stake_gain >= 0 else int(profile.get("stake_gain", 0))
	var reward: String = tr("+%d Gloria in posta.") % gain
	var holds: String = tr("%s: +%d Gloria in posta.") % [odds, gain]
	if bet_id == BetCatalog.BET_DOUBLE_OR_DIE:
		reward = tr("La posta raddoppia.")
		holds = tr("%s: la posta raddoppia.") % odds
	if int(profile.get("pressure_relief", 0)) > 0:
		reward = "%s %s" % [reward, tr("Pressione -1.")]
		holds = "%s %s" % [holds, tr("Pressione -1.")]
	var breaks: String = tr("Perdi metà della posta.")
	if StringName(str(profile.get("stake_loss", ""))) == BetCatalog.STAKE_LOSS_ALL:
		breaks = tr("Perdi tutta la posta.")
	return {"odds": odds, "reward": reward, "holds": holds, "breaks": breaks}

func _contract_heading(text: String, color: Color) -> String:
	return Handwriting.heading(text, roundi(CONTRACT_HEADING_SIZE * _ui_scale_factor), color)

func _translated_lines(source: String) -> Array[String]:
	var result: Array[String] = []
	for raw_line: String in tr(source.strip_edges()).split("\n", false):
		var line: String = tr(raw_line.strip_edges())
		if line != "":
			result.append(line)
	return result

func _strip_effect_prefix(line: String) -> String:
	# "Effetto: ...", "Effect: ...", "Efecto: ..." -> the effect alone.
	var colon: int = line.find(":")
	if colon > 0 and colon <= 8:
		var effect: String = line.substr(colon + 1).strip_edges()
		if effect != "":
			return effect.left(1).to_upper() + effect.substr(1)
	return line

func _escape_bbcode(value: String) -> String:
	# No String.escape_bbcode() helper is relied on; escaping the opening
	# bracket is the supported way to prevent user/content text from becoming tags.
	return value.replace("[", "[lb]")
