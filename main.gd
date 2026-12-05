extends Node3D

var money := 500
var bank_balance := 1000
var loan_balance := 0
var fuel_stock := 500
var fuel_revenue := 0
var reputation := 50
var day := 1
var game_minutes := 8 * 60
var stock := 12
var guest_count := 0
var rooms: Array = []
var player: CharacterBody3D
var camera: Camera3D
var yaw := 0.0
var pitch := -0.08
var ui_root: Control
var money_label: Label
var stats_label: Label
var prompt_label: Label
var notice_label: Label
var action_button: Button
var save_timer := 0.0
var touch_move := Vector2.ZERO
var touch_forward := false
var touch_backward := false
var touch_left := false
var touch_right := false

func _ready() -> void:
	setup_world()
	setup_player()
	setup_ui()
	if OS.get_name() == "Android" or DisplayServer.is_touchscreen_available():
		setup_mobile_controls()
	for i in 4:
		rooms.append({"number": i + 101, "occupied": false, "clean": true, "price": 45 + i * 10})
	load_state()

func setup_world() -> void:
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color("69acd2")
	env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	env.ambient_light_color = Color("fff2d2")
	env.ambient_light_energy = 0.7
	var world_env := WorldEnvironment.new()
	world_env.environment = env
	add_child(world_env)

	var sun := DirectionalLight3D.new()
	add_child(sun)
	sun.rotation_degrees = Vector3(-55, -35, 0)
	sun.light_energy = 1.15

	box("Ground", Vector3(0, -0.25, 0), Vector3(38, 0.5, 28), Color("87966a"), true)

	# Motel wing
	box("Motel Floor", Vector3(-9, 0.05, -3), Vector3(14, 0.1, 13), Color("d4c4a3"), false)
	box("Motel Back", Vector3(-9, 2.2, -9.3), Vector3(14, 4.4, 0.35), Color("e2b58c"), true)
	box("Motel Left", Vector3(-16, 2.2, -3), Vector3(0.35, 4.4, 12), Color("e2b58c"), true)
	box("Motel Roof", Vector3(-9, 4.5, -3), Vector3(15, 0.35, 14), Color("5e6f76"), true)
	box("Reception Desk", Vector3(-8, 0.75, 1.5), Vector3(5, 1.5, 1), Color("9b5f45"), true)
	box("Reception Counter", Vector3(-8, 1.55, 2.05), Vector3(5.4, 0.15, 0.15), Color("e5d1af"), true)
	create_text("RECEPTION", Vector3(-8, 2.5, 1.95), 0.7)

	# Four motel room doors
	for i in 4:
		var x := -14.5 + i * 3.6
		box("Room Door %d" % (101 + i), Vector3(x, 1.55, -9.05), Vector3(2.2, 3.1, 0.18), Color("744e3d"), true)
		create_text("ROOM %d" % (101 + i), Vector3(x, 3.55, -8.85), 0.45)
		box("Bed %d" % i, Vector3(x, 0.55, -6.8), Vector3(2.4, 0.6, 3.2), Color("5ba1a5"), true)
		box("Pillow %d" % i, Vector3(x, 1.05, -7.8), Vector3(1.8, 0.35, 0.7), Color("e8eee9"), true)

	# Market wing
	box("Market Floor", Vector3(9, 0.05, 2), Vector3(14, 0.1, 16), Color("c8d1cc"), false)
	box("Market Back", Vector3(9, 2.4, 9.7), Vector3(14, 4.8, 0.35), Color("f1efe6"), true)
	box("Market Left", Vector3(2, 2.4, 2), Vector3(0.35, 4.8, 15), Color("f1efe6"), true)
	box("Market Roof", Vector3(9, 4.8, 2), Vector3(15, 0.35, 16), Color("5e6f76"), true)
	create_text("SUPERMARKET", Vector3(9, 4.1, 9.45), 0.9)

	for row in 3:
		var z := -3.5 + row * 3.5
		for side in 2:
			var x := 5.0 + side * 7.0
			box("Shelf", Vector3(x, 1.2, z), Vector3(4.2, 2.4, 1.0), Color("8a9c78"), true)
			for level in 3:
				box("Goods", Vector3(x, 0.65 + level * 0.65, z - 0.55), Vector3(3.4, 0.45, 0.25), Color(["e8b44f", "d76a52", "5d96ba"][level]), true)

	box("Checkout", Vector3(9, 0.8, 7.2), Vector3(5.5, 1.6, 1.2), Color("4e616b"), true)
	create_text("CHECKOUT", Vector3(9, 2.1, 7.55), 0.65)
	box("Stock Shelf", Vector3(14.5, 1.25, 7), Vector3(2.2, 2.5, 3.5), Color("ab7a57"), true)
	create_text("STOCK", Vector3(14.5, 3.2, 7), 0.6)

	create_text("MAIN", Vector3(0, 3.2, 8.8), 0.7)

	# Bank branch
	box("Bank Floor", Vector3(-16, 0.05, 9.5), Vector3(7, 0.1, 6), Color("c9bca1"), false)
	box("Bank Wall", Vector3(-16, 2.2, 12.5), Vector3(7.2, 4.4, 0.35), Color("9da8a4"), true)
	box("Bank Desk", Vector3(-16, 0.75, 9), Vector3(5.5, 1.5, 1.1), Color("5d4a3d"), true)
	create_text("BANK", Vector3(-16, 3.2, 12), 0.8)
	box("ATM", Vector3(-18.5, 1.15, 8.0), Vector3(1.4, 2.3, 0.8), Color("3f535a"), true)

	# Fuel station
	box("Fuel Forecourt", Vector3(17, 0.05, -8), Vector3(9, 0.1, 8), Color("59656a"), true)
	box("Fuel Canopy", Vector3(17, 4.2, -8), Vector3(9, 0.35, 7), Color("d75a45"), true)
	for pump_x in [-19.5, -14.5]:
		pass
	box("Fuel Pump 1", Vector3(14.5, 1.25, -8), Vector3(1.2, 2.5, 1.0), Color("e9ece7"), true)
	box("Fuel Pump 2", Vector3(19.5, 1.25, -8), Vector3(1.2, 2.5, 1.0), Color("e9ece7"), true)
	box("Fuel Office", Vector3(17, 1.3, -12), Vector3(5.5, 2.6, 2), Color("d8d2c2"), true)
	create_text("FUEL STATION", Vector3(17, 5.1, -8), 0.8)

func setup_player() -> void:
	player = CharacterBody3D.new()
	player.name = "Player"
	player.position = Vector3(0, 1.05, 10)
	add_child(player)

	var body_shape := CollisionShape3D.new()
	var cylinder := CylinderShape3D.new()
	cylinder.radius = 0.38
	cylinder.height = 1.8
	body_shape.shape = cylinder
	player.add_child(body_shape)

	camera = Camera3D.new()
	camera.current = true
	camera.position = Vector3(0, 0.65, 0)
	player.add_child(camera)

func setup_ui() -> void:
	ui_root = Control.new()
	ui_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(ui_root)

	var panel := PanelContainer.new()
	panel.position = Vector2(18, 18)
	panel.size = Vector2(310, 92)
	ui_root.add_child(panel)
	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 14)
	margin.add_theme_constant_override("margin_top", 8)
	panel.add_child(margin)
	var stats := VBoxContainer.new()
	margin.add_child(stats)

	money_label = Label.new()
	stats.add_child(money_label)
	stats_label = Label.new()
	stats.add_child(stats_label)

	prompt_label = Label.new()
	prompt_label.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	prompt_label.position = Vector2(-220, -180)
	prompt_label.size = Vector2(440, 50)
	prompt_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	prompt_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	prompt_label.add_theme_font_size_override("font_size", 19)
	ui_root.add_child(prompt_label)

	notice_label = Label.new()
	notice_label.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	notice_label.position = Vector2(-330, 24)
	notice_label.size = Vector2(310, 48)
	notice_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	notice_label.add_theme_font_size_override("font_size", 18)
	ui_root.add_child(notice_label)

	action_button = Button.new()
	action_button.text = "INTERACT  [E]"
	action_button.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	action_button.position = Vector2(-90, -105)
	action_button.size = Vector2(180, 54)
	action_button.add_theme_font_size_override("font_size", 20)
	action_button.pressed.connect(_on_interact)
	ui_root.add_child(action_button)

func setup_mobile_controls() -> void:
	# Left-side directional pad
	var pad := Control.new()
	pad.position = Vector2(34, 530)
	pad.size = Vector2(220, 170)
	pad.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui_root.add_child(pad)

	create_hold_button(pad, "▲", Vector2(78, 0), Vector2(64, 64), "forward")
	create_hold_button(pad, "▼", Vector2(78, 106), Vector2(64, 64), "backward")
	create_hold_button(pad, "◀", Vector2(0, 53), Vector2(64, 64), "left")
	create_hold_button(pad, "▶", Vector2(156, 53), Vector2(64, 64), "right")

	# A transparent right-side region converts finger drag into camera look.
	var look_area := Control.new()
	look_area.set_anchors_preset(Control.PRESET_FULL_RECT)
	look_area.position = Vector2(540, 0)
	look_area.size = Vector2(740, 720)
	look_area.mouse_filter = Control.MOUSE_FILTER_STOP
	look_area.gui_input.connect(_on_touch_look)
	ui_root.add_child(look_area)

	panel_mobile_layout()

func create_hold_button(parent: Control, text: String, position: Vector2, size: Vector2, direction: String) -> void:
	var button := Button.new()
	button.text = text
	button.position = position
	button.size = size
	button.add_theme_font_size_override("font_size", 28)
	button.button_down.connect(func() -> void: set_touch_direction(direction, true))
	button.button_up.connect(func() -> void: set_touch_direction(direction, false))
	parent.add_child(button)

func set_touch_direction(direction: String, pressed: bool) -> void:
	match direction:
		"forward": touch_forward = pressed
		"backward": touch_backward = pressed
		"left": touch_left = pressed
		"right": touch_right = pressed

func panel_mobile_layout() -> void:
	for child in ui_root.get_children():
		if child is PanelContainer:
			child.position = Vector2(14, 14)
			child.size = Vector2(330, 104)
		if child is Label:
			if child == prompt_label:
				child.position = Vector2(180, 610)
				child.size = Vector2(920, 52)
				child.add_theme_font_size_override("font_size", 22)
	if action_button:
		action_button.position = Vector2(1030, 590)
		action_button.size = Vector2(210, 84)
		action_button.text = "INTERACT"

func _on_touch_look(event: InputEvent) -> void:
	if event is InputEventScreenDrag:
		yaw -= event.relative.x * 0.006
		pitch = clamp(pitch - event.relative.y * 0.006, -1.35, 1.35)
		player.rotation.y = yaw
		camera.rotation.x = pitch

func box(box_name: String, position: Vector3, size: Vector3, color: Color, collision: bool) -> Node3D:
	var root := Node3D.new()
	root.name = box_name
	root.position = position
	add_child(root)
	var mesh_instance := MeshInstance3D.new()
	var box_mesh := BoxMesh.new()
	box_mesh.size = size
	mesh_instance.mesh = box_mesh
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mat.roughness = 0.72
	mesh_instance.material_override = mat
	root.add_child(mesh_instance)
	if collision:
		var body := StaticBody3D.new()
		body.name = box_name + "Collision"
		root.add_child(body)
		var shape := CollisionShape3D.new()
		var box_shape := BoxShape3D.new()
		box_shape.size = size
		shape.shape = box_shape
		body.add_child(shape)
	return root

func create_text(text: String, position: Vector3, font_size: float) -> void:
	var label := Label3D.new()
	label.text = text
	label.position = position
	label.font_size = int(64 * font_size)
	label.modulate = Color("26343a")
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	add_child(label)

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		yaw -= event.relative.x * 0.0025
		pitch = clamp(pitch - event.relative.y * 0.0025, -1.35, 1.35)
		player.rotation.y = yaw
		camera.rotation.x = pitch
	elif event.is_action_pressed("ui_cancel"):
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		if Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _physics_process(delta: float) -> void:
	if not player:
		return
	var input_dir := Input.get_vector("move_left", "move_right", "move_forward", "move_backward")
	if touch_forward:
		input_dir.y -= 1.0
	if touch_backward:
		input_dir.y += 1.0
	if touch_left:
		input_dir.x -= 1.0
	if touch_right:
		input_dir.x += 1.0
	input_dir = input_dir.limit_length(1.0)
	var direction := (player.transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
	if direction:
		player.velocity.x = move_toward(player.velocity.x, direction.x * 5.5, 12 * delta)
		player.velocity.z = move_toward(player.velocity.z, direction.z * 5.5, 12 * delta)
	else:
		player.velocity.x = move_toward(player.velocity.x, 0, 12 * delta)
		player.velocity.z = move_toward(player.velocity.z, 0, 12 * delta)
	player.move_and_slide()

func _process(delta: float) -> void:
	game_minutes += delta * 2.0
	save_timer += delta
	if save_timer >= 30.0:
		save_timer = 0.0
		save_state()
	if game_minutes >= 24 * 60:
		game_minutes = 0
		day += 1
		var payroll := guest_count * 8
		money -= payroll
		notice("Day %d: motel payroll -$%d" % [day, payroll])
	update_ui()

func update_ui() -> void:
	var hour := int(game_minutes / 60.0) % 24
	var minute := int(game_minutes) % 60
	money_label.text = "$%d   |   Day %d   |   %02d:%02d" % [money, day, hour, minute]
	stats_label.text = "Market: %d   |   Guests: %d   |   Fuel: %d L   |   Bank: $%d" % [stock, guest_count, fuel_stock, bank_balance]
	var nearest := get_nearest_action()
	prompt_label.text = nearest[0]

func get_nearest_action() -> Array:
	var p := player.position
	var distance_reception := p.distance_to(Vector3(-8, 1, 2))
	var distance_stock := p.distance_to(Vector3(14.5, 1, 7))
	var distance_checkout := p.distance_to(Vector3(9, 1, 7.2))
	var distance_bank := p.distance_to(Vector3(-16, 1, 9))
	var distance_fuel := p.distance_to(Vector3(17, 1, -8))
	var room_distances: Array = []
	for i in rooms.size():
		room_distances.append(p.distance_to(Vector3(-14.5 + i * 3.6, 1, -8)))
	if distance_reception < 4.0:
		return ["E - Check in a guest ($45+)", "reception"]
	if distance_stock < 4.0:
		return ["E - Buy market stock ($120)", "stock"]
	if distance_checkout < 4.0:
		return ["E - Serve customers", "checkout"]
	if distance_bank < 4.5:
		return ["E - Open bank services", "bank"]
	if distance_fuel < 5.0:
		return ["E - Refuel / restock fuel", "fuel"]
	for i in rooms.size():
		if room_distances[i] < 3.2:
			var room: Dictionary = rooms[i]
			if not room["clean"]:
				return ["E - Clean Room %d" % room["number"], "clean:%d" % i]
			if room["occupied"]:
				return ["E - Check out Room %d" % room["number"], "checkout_room:%d" % i]
			return ["Room %d - available for $%d/night" % [room["number"], room["price"]], "room:%d" % i]
	return ["Explore the motel and supermarket", "none"]

func _on_interact() -> void:
	var action: String = get_nearest_action()[1]
	if action == "reception":
		for room: Dictionary in rooms:
			if not room["occupied"]:
				room["occupied"] = true
				room["clean"] = true
				guest_count += 1
				reputation = min(100, reputation + 2)
				money += room["price"]
				notice("Guest checked into Room %d - +$%d" % [room["number"], room["price"]])
				return
		notice("No vacant rooms")
	elif action == "stock":
		if money >= 120:
			money -= 120
			stock += 20
			notice("Stock purchased: 20 units")
		else:
			notice("Need $120 to buy stock")
	elif action == "checkout":
		if stock >= 2:
			stock -= 2
			money += 58
			reputation = min(100, reputation + 1)
			notice("Customer sale completed: +$58")
		else:
			notice("Market stock is low")
	elif action.begins_with("clean:"):
		var index := int(action.split(":")[1])
		rooms[index]["clean"] = true
		money -= 5
		reputation = min(100, reputation + 3)
		notice("Room cleaned: -$5")
	elif action.begins_with("checkout_room:"):
		var index := int(action.split(":")[1])
		rooms[index]["occupied"] = false
		rooms[index]["clean"] = false
		guest_count = max(0, guest_count - 1)
		notice("Guest checked out. Clean the room next.")
	elif action == "bank":
		if money >= 250:
			money -= 250
			bank_balance += 250
			notice("Deposited $250 into bank")
		elif bank_balance >= 300:
			bank_balance -= 300
			money += 300
			notice("Withdrew $300 from bank")
		else:
			notice("Not enough cash or bank balance")
	elif action == "fuel":
		if fuel_stock >= 20:
			fuel_stock -= 20
			fuel_revenue += 90
			money += 90
			reputation = min(100, reputation + 1)
			notice("Vehicle refueled: +$90")
		elif money >= 180:
			money -= 180
			fuel_stock += 200
			notice("Fuel tanker restocked: 200 L")
		else:
			notice("Need $180 to restock fuel")

func notice(message: String) -> void:
	if notice_label:
		notice_label.text = message

func save_state() -> void:
	var config := ConfigFile.new()
	config.set_value("economy", "money", money)
	config.set_value("economy", "bank_balance", bank_balance)
	config.set_value("economy", "day", day)
	config.set_value("economy", "reputation", reputation)
	config.set_value("economy", "stock", stock)
	config.set_value("economy", "fuel_stock", fuel_stock)
	config.set_value("economy", "guest_count", guest_count)
	config.set_value("rooms", "data", rooms)
	config.save("user://combined_simulator.cfg")

func load_state() -> void:
	var config := ConfigFile.new()
	if config.load("user://combined_simulator.cfg") != OK:
		return
	money = config.get_value("economy", "money", money)
	bank_balance = config.get_value("economy", "bank_balance", bank_balance)
	day = config.get_value("economy", "day", day)
	reputation = config.get_value("economy", "reputation", reputation)
	stock = config.get_value("economy", "stock", stock)
	fuel_stock = config.get_value("economy", "fuel_stock", fuel_stock)
	guest_count = config.get_value("economy", "guest_count", guest_count)
	var saved_rooms: Array = config.get_value("rooms", "data", rooms)
	if saved_rooms.size() == rooms.size():
		rooms = saved_rooms

func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST:
		save_state()
		get_tree().quit()
