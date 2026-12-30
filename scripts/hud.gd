extends CanvasLayer
signal interact_pressed
signal camera_pressed
signal vehicle_pressed
signal save_pressed
signal load_pressed
var objective_label: Label
var status_label: Label
var dialogue_panel: PanelContainer
var dialogue_label: Label
var hint_label: Label
func _ready() -> void:
	var root := Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(root)
	status_label = _label(root,"راه آزادی | هاوانا ۱۹۵۸",Vector2(20,16),Vector2(430,42),22)
	objective_label = _label(root,"هدف: با راهنمای میدان صحبت کن.",Vector2(20,62),Vector2(620,44),19)
	hint_label = _label(root,"",Vector2(20,112),Vector2(620,40),17)
	dialogue_panel = PanelContainer.new()
	dialogue_panel.position = Vector2(250,420)
	dialogue_panel.size = Vector2(780,170)
	dialogue_panel.visible = false
	root.add_child(dialogue_panel)
	dialogue_label = Label.new()
	dialogue_label.add_theme_font_size_override("font_size",21)
	dialogue_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	dialogue_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	dialogue_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	dialogue_label.text_direction = Control.TEXT_DIRECTION_RTL
	dialogue_panel.add_child(dialogue_label)
	_button(root,"▲",Vector2(105,520),Vector2(64,58),func():Input.action_press("move_forward"),func():Input.action_release("move_forward"))
	_button(root,"▼",Vector2(105,645),Vector2(64,58),func():Input.action_press("move_back"),func():Input.action_release("move_back"))
	_button(root,"◀",Vector2(35,582),Vector2(64,58),func():Input.action_press("move_left"),func():Input.action_release("move_left"))
	_button(root,"▶",Vector2(175,582),Vector2(64,58),func():Input.action_press("move_right"),func():Input.action_release("move_right"))
	_button(root,"تعامل",Vector2(1080,575),Vector2(150,64),func():interact_pressed.emit())
	_button(root,"دوربین",Vector2(1080,495),Vector2(150,58),func():camera_pressed.emit())
	_button(root,"وسیله",Vector2(1080,415),Vector2(150,58),func():vehicle_pressed.emit())
	_button(root,"ذخیره",Vector2(1080,335),Vector2(150,54),func():save_pressed.emit())
	_button(root,"بارگذاری",Vector2(1080,265),Vector2(150,54),func():load_pressed.emit())
func _label(parent: Control,value: String,pos: Vector2,dimensions: Vector2,size: int) -> Label:
	var l := Label.new()
	l.text = value
	l.position = pos
	l.size = dimensions
	l.add_theme_font_size_override("font_size",size)
	l.text_direction = Control.TEXT_DIRECTION_RTL
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	parent.add_child(l)
	return l
func _button(parent: Control,value: String,pos: Vector2,dimensions: Vector2,down: Callable,up: Callable = Callable()) -> void:
	var b := Button.new()
	b.text = value
	b.position = pos
	b.size = dimensions
	b.add_theme_font_size_override("font_size",19)
	b.button_down.connect(down)
	if up.is_valid(): b.button_up.connect(up)
	parent.add_child(b)
func set_objective(value: String) -> void: objective_label.text = value
func set_status(value: String) -> void: status_label.text = value
func show_hint(value: String) -> void: hint_label.text = value
func show_dialogue(speaker: String,line: String) -> void:
	dialogue_label.text = speaker+"\n"+line+"\n\nبرای بستن، دوباره تعامل را بزن."
	dialogue_panel.visible = true
func hide_dialogue() -> void: dialogue_panel.visible = false
