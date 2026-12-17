extends Control
## Ink and wax-accent signature bar drawn on the book page; native Button owns input.
const Palette = preload("res://scripts/ui/manifesto_palette.gd")
var button: Button

func _ready() -> void:
	button = get_parent() as Button
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	button.draw.connect(queue_redraw)
	resized.connect(queue_redraw)

func _draw() -> void:
	var ink := Palette.INK
	var wax := Palette.WAX
	var selected: bool = button.get_meta(&"registry_promise_signature_state", &"") == &"selected"
	var active: bool = not button.disabled and (button.has_focus() or button.is_hovered())
	if selected and not button.disabled:
		# Subtle warm wax wash behind the active signature so the committed side stands out.
		draw_rect(Rect2(12, 2, size.x - 24, size.y - 4), Color(wax, 0.14 if not active else 0.22))
		# Wax bookmark tab on the left margin of the signature line.
		draw_rect(Rect2(12, 2, 6, size.y - 4), wax)
	var line_color := wax if (selected or active) and not button.disabled else Color(ink, 0.55)
	draw_line(Vector2(16, 3), Vector2(size.x - 16, 3), line_color, 3 if button.is_pressed() else 2)
	if selected or active:
		draw_line(Vector2(16, size.y - 3), Vector2(size.x - 16, size.y - 3), wax if not button.disabled else ink, 4 if active else 2)
	if button.disabled:
		for x: float in [size.x - 28, size.x - 20]:
			draw_line(Vector2(x, size.y * 0.42), Vector2(x, size.y * 0.62), Color(ink, 0.5), 2)
