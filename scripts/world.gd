extends RefCounted
func build(root: Node3D) -> void:
	var env := WorldEnvironment.new()
	var e := Environment.new()
	e.background_mode = Environment.BG_SKY
	e.sky = Sky.new()
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = Color(0.72,0.78,0.83)
	e.ambient_light_energy = 0.65
	env.environment = e
	root.add_child(env)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-48,-32,0)
	sun.light_energy = 1.15
	root.add_child(sun)
	_box(root,"زمین",Vector3(0,-0.6,0),Vector3(100,1,100),Color(0.72,0.65,0.48),true)
	_box(root,"دریای کارائیب",Vector3(0,-0.72,-54),Vector3(150,0.5,15),Color(0.08,0.42,0.58),false)
	_box(root,"جاده",Vector3(0,-0.08,0),Vector3(5,0.12,70),Color(0.22,0.22,0.2),false)
	_box(root,"میدان",Vector3(0,0.02,0),Vector3(17,0.16,13),Color(0.82,0.76,0.62),false)
	var colors := [Color(0.82,0.65,0.42),Color(0.74,0.79,0.72),Color(0.76,0.48,0.34),Color(0.83,0.78,0.61)]
	var positions := [Vector3(-15,0,-5),Vector3(15,0,-12),Vector3(-19,0,13),Vector3(20,0,10),Vector3(-13,0,-27),Vector3(14,0,-30)]
	for i in positions.size():
		var size := Vector3(8,7,7)
		_box(root,"ساختمان تاریخی",positions[i]+Vector3(0,3.5,0),size,colors[i%4],true)
	_npc(root,"راهنمای میدان",Vector3(2,0,1),Color(0.78,0.64,0.45),"guide")
	_npc(root,"پیام‌رسان",Vector3(11,0,-5),Color(0.3,0.48,0.38),"courier")
	_npc(root,"کتابدار",Vector3(-13,0,-15),Color(0.55,0.42,0.3),"archive")
	_transport(root,"خودروی قدیمی",Vector3(-7,0,8),"vehicle",Color(0.68,0.22,0.15))
	_transport(root,"موتورسیکلت",Vector3(7,0,11),"motorcycle",Color(0.18,0.2,0.22))
	_transport(root,"قایق بندر",Vector3(27,0,-18),"boat",Color(0.78,0.72,0.52))
func _npc(root: Node3D,label: String,pos: Vector3,color: Color,kind: String) -> void:
	var n := Node3D.new()
	n.name = label
	n.position = pos
	n.add_to_group("interactables")
	n.set_meta("kind",kind)
	root.add_child(n)
	var body := MeshInstance3D.new()
	var capsule := CapsuleMesh.new()
	capsule.radius = 0.38
	capsule.height = 1.7
	body.mesh = capsule
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	body.material_override = mat
	body.position.y = 0.85
	n.add_child(body)
	var head := MeshInstance3D.new()
	var sphere := SphereMesh.new()
	sphere.radius = 0.25
	head.mesh = sphere
	var skin := StandardMaterial3D.new()
	skin.albedo_color = Color(0.72,0.54,0.39)
	head.material_override = skin
	head.position.y = 1.85
	n.add_child(head)
func _transport(root: Node3D,label: String,pos: Vector3,kind: String,color: Color) -> void:
	var n := Node3D.new()
	n.name = label
	n.position = pos
	n.add_to_group("interactables")
	n.set_meta("kind",kind)
	root.add_child(n)
	var visual := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = Vector3(2,0.8,3.4) if kind != "motorcycle" else Vector3(0.65,0.7,2)
	visual.mesh = mesh
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	visual.material_override = mat
	visual.position.y = 0.55
	n.add_child(visual)
func _box(root: Node3D,label: String,pos: Vector3,size: Vector3,color: Color,solid: bool) -> void:
	var node: Node3D = StaticBody3D.new() if solid else Node3D.new()
	node.name = label
	node.position = pos
	root.add_child(node)
	var visual := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = size
	visual.mesh = mesh
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	visual.material_override = mat
	node.add_child(visual)
	if solid:
		var collision := CollisionShape3D.new()
		var shape := BoxShape3D.new()
		shape.size = size
		collision.shape = shape
		node.add_child(collision)
