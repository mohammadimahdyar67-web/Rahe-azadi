extends CharacterBody3D

var first_person := false
var vehicle_mode := false
var motorcycle_mode := false
var walk_speed := 5.0
var camera: Camera3D
var camera_pivot: Node3D
var body_mesh: MeshInstance3D
var look_sensitivity := 0.0025
var pitch := -0.12

func _ready() -> void:
	var shape := CapsuleShape3D.new()
	shape.radius = 0.38
	shape.height = 1.8
	var collision := CollisionShape3D.new()
	collision.shape = shape
	collision.position.y = 0.9
	add_child(collision)

	body_mesh = MeshInstance3D.new()
	var capsule := CapsuleMesh.new()
	capsule.radius = 0.38
	capsule.height = 1.8
	body_mesh.mesh = capsule
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.19, 0.27, 0.32)
	body_mesh.material_override = mat
	body_mesh.position.y = 0.9
	add_child(body_mesh)

	camera_pivot = Node3D.new()
	camera_pivot.position.y = 1.5
	camera_pivot.rotation.x = pitch
	add_child(camera_pivot)
	camera = Camera3D.new()
	camera.position = Vector3(0, 1.0, 4.8)
	camera.current = true
	camera_pivot.add_child(camera)

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT):
		_rotate_view(event.relative)
	elif event is InputEventScreenDrag:
		_rotate_view(event.relative)

func _rotate_view(delta_motion: Vector2) -> void:
	rotation.y -= delta_motion.x * look_sensitivity
	pitch = clampf(pitch - delta_motion.y * look_sensitivity, -1.1, 0.75)
	camera_pivot.rotation.x = pitch

func _physics_process(delta: float) -> void:
	var axis := Vector2(
		Input.get_action_strength("move_right") - Input.get_action_strength("move_left"),
		Input.get_action_strength("move_back") - Input.get_action_strength("move_forward")
	)
	var dir := (transform.basis * Vector3(axis.x, 0, axis.y)).normalized()
	var speed := 10.0 if vehicle_mode else walk_speed
	if motorcycle_mode and vehicle_mode:
		speed = 13.0
	if dir.length() > 0.05:
		velocity.x = dir.x * speed
		velocity.z = dir.z * speed
		if not first_person:
			look_at(global_position + Vector3(dir.x, 0, dir.z), Vector3.UP)
	else:
		velocity.x = move_toward(velocity.x, 0, speed * 5.0 * delta)
		velocity.z = move_toward(velocity.z, 0, speed * 5.0 * delta)
	if not is_on_floor():
		velocity.y -= 18.0 * delta
	elif Input.is_action_just_pressed("jump"):
		velocity.y = 6.0
	move_and_slide()

func toggle_camera() -> void:
	first_person = not first_person
	camera.position = Vector3(0, 0.12, 0.08) if first_person else Vector3(0, 1.0, 4.8)
	camera.fov = 82.0 if first_person else 72.0
	body_mesh.visible = not first_person

func set_vehicle_mode(enabled: bool, motorcycle: bool) -> void:
	vehicle_mode = enabled
	motorcycle_mode = motorcycle
