extends Node3D
const WorldBuilder = preload("res://scripts/world.gd")
const PlayerController = preload("res://scripts/player.gd")
const GameHud = preload("res://scripts/hud.gd")
var player: CharacterBody3D
var hud: CanvasLayer
var mission_step := 0
var vehicle_mode := false
var dialogue_open := false
var dialogue_lines := ["هاوانا، کوبا — سال ۱۹۵۸. شهر در آستانه دگرگونی بزرگی است.","برای شناخت تاریخ، اسناد و روایت‌های مردم را جمع‌آوری کن.","بسته اسناد را به کتابخانه قدیمی برسان.","این اسناد بخشی از حافظه تاریخی مردم کوبا هستند. سپاسگزارم."]
func _ready() -> void:
	_setup_input()
	WorldBuilder.new().build(self)
	player = PlayerController.new()
	player.name = "Player"
	add_child(player)
	player.position = Vector3(0, 1.2, 7)
	hud = GameHud.new()
	add_child(hud)
	hud.set_objective("هدف: با راهنمای میدان صحبت کن.")
	hud.set_status("راه آزادی | هاوانا ۱۹۵۸")
	hud.interact_pressed.connect(_on_interact)
	hud.camera_pressed.connect(_on_camera)
	hud.vehicle_pressed.connect(_on_vehicle)
	hud.save_pressed.connect(_save_game)
	hud.load_pressed.connect(_load_game)
	_load_game(false)
func _setup_input() -> void:
	var actions := {"move_forward":[KEY_W,KEY_UP],"move_back":[KEY_S,KEY_DOWN],"move_left":[KEY_A,KEY_LEFT],"move_right":[KEY_D,KEY_RIGHT],"jump":[KEY_SPACE]}
	for action in actions:
		if not InputMap.has_action(action):
			InputMap.add_action(action)
		for keycode in actions[action]:
			var event := InputEventKey.new()
			event.physical_keycode = keycode
			InputMap.action_add_event(action,event)
func _on_interact() -> void:
	if dialogue_open:
		dialogue_open = false
		hud.hide_dialogue()
		return
	var target := _nearest_interactable()
	if target.is_empty():
		hud.show_hint("چیزی برای تعامل در نزدیکی نیست.")
		return
	match target.kind:
		"guide":
			dialogue_open = true
			hud.show_dialogue("راهنمای میدان",dialogue_lines[1])
			if mission_step == 0:
				mission_step = 1
				hud.set_objective("هدف: به پیام‌رسان کنار میدان سر بزن.")
		"courier":
			dialogue_open = true
			hud.show_dialogue("پیام‌رسان",dialogue_lines[2])
			if mission_step == 1:
				mission_step = 2
				hud.set_objective("هدف: اسناد را به کتابخانه قدیمی برسان.")
		"archive":
			dialogue_open = true
			hud.show_dialogue("کتابدار",dialogue_lines[3])
			if mission_step == 2:
				mission_step = 3
				hud.set_objective("ماموریت کامل شد! شهر را کاوش کن.")
		"vehicle","motorcycle","boat":
			vehicle_mode = not vehicle_mode
			player.set_vehicle_mode(vehicle_mode,target.kind == "motorcycle")
			hud.show_hint("وضعیت وسیله نقلیه تغییر کرد.")
func _nearest_interactable() -> Dictionary:
	var best: Node3D
	var best_distance := 3.5
	for item in get_tree().get_nodes_in_group("interactables"):
		if not is_instance_valid(item): continue
		var distance := player.global_position.distance_to(item.global_position)
		if distance < best_distance:
			best = item
			best_distance = distance
	if best == null: return {}
	return {"kind":str(best.get_meta("kind",""))}
func _on_camera() -> void:
	player.toggle_camera()
	hud.show_hint("نمای دوربین تغییر کرد.")
func _on_vehicle() -> void:
	_on_interact()
func _save_game() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("progress","mission_step",mission_step)
	cfg.set_value("player","position",player.global_position)
	cfg.set_value("player","first_person",player.first_person)
	cfg.save("user://rahe_azadi_save.cfg")
	hud.show_hint("پیشرفت ذخیره شد.")
func _load_game(show_message := true) -> void:
	var cfg := ConfigFile.new()
	if cfg.load("user://rahe_azadi_save.cfg") == OK:
		mission_step = int(cfg.get_value("progress","mission_step",0))
		player.global_position = cfg.get_value("player","position",player.global_position)
		if bool(cfg.get_value("player","first_person",false)) != player.first_person:
			player.toggle_camera()
		var goals := ["هدف: با راهنمای میدان صحبت کن.","هدف: به پیام‌رسان کنار میدان سر بزن.","هدف: اسناد را به کتابخانه قدیمی برسان.","ماموریت کامل شد! شهر را کاوش کن."]
		hud.set_objective(goals[clampi(mission_step,0,3)])
		if show_message: hud.show_hint("پیشرفت بارگذاری شد.")
	elif show_message:
		hud.show_hint("ذخیره‌ای پیدا نشد.")
