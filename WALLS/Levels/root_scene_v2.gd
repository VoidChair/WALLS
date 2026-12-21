extends Node3D

var save_file_path = "user://save"
var save_file_name = "/SaveData2.tres"
var saveData = SaveData.new()

@onready var levels: Node3D = $Levels
@onready var overworld: Node3D = $Overworld
@export var current_level : Node3D
var level_number = 0
var direction = 1
var speed = 1

@onready var cam: Camera3D = $Camera3D
var cam_follow = false
var intermission = false
var subject : Node3D
var cam_fov = 30.0
var cam_acc = 2.0
var cam_pos = Vector3(0, 0, 0)

@onready var cubes: Node3D = $Cubes

@onready var cursor: Node3D = $Cursor
@onready var cursor_area: Area3D = $Cursor/CursorArea
@onready var Music: Node3D = $Music
var song := 0

@onready var blackness: ColorRect = $Blackness
@onready var master_bus = AudioServer.get_bus_index("Master")
@onready var pause_menu: Control = $PauseMenu
var current_block: Node3D
var invalid = 0
var blocks = 0
var can_grab = false
var grabbing = false
var block_position = Vector3(0, 0, 0)
var cursor_position = Vector3(0, 0, 0)
var started = false
var next_unlocked = 1
var loading = true

var cursor_icon = load("res://UI/Cursor.png")
var grab_icon = load("res://UI/CursorGrab.png")

@onready var anim: AnimationPlayer = $AnimationPlayer

@onready var click_sfx: AudioStreamPlayer = $SFX

func verify_save_directory(path: String):
	DirAccess.make_dir_absolute(path)

func load_data():
	saveData = ResourceLoader.load(save_file_path + save_file_name)

func save():
	ResourceSaver.save(saveData, save_file_path + save_file_name)

func _ready() -> void:
	#Input.set_mouse_mode(Input.MOUSE_MODE_HIDDEN)
	cam.global_position.x = current_level.global_position.x
	cam.global_position.z = current_level.global_position.z - 9.5
	speedx3()
	verify_save_directory(save_file_path)
	if ResourceLoader.exists(save_file_path + save_file_name):
		load_data()
	else:
		save()
	#AudioServer.set_bus_mute(master_bus, true)
	#Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
	#Input.set_mouse_mode(Input.MOUSE_MODE_CONFINED_HIDDEN)
	AudioServer.set_bus_volume_db(master_bus, -70.0)
	#current_level = title_screen
	#current_level.false_start()
	#test_level.false_start()
	#test_level.show()
	#MainTheme.false_start()
	cursor.position.y = -10
	#await get_tree().create_timer(5.0, false).timeout
	speedx1()
	#test_level.hide()
	#test_level.position.y = -50
	#current_level.begin()
	#current_level.show()
	#blackness.hide()
	#AudioServer.set_bus_mute(master_bus, false)
	AudioServer.set_bus_volume_db(master_bus, 00.0)
	#current_level.hide()
	for c in cubes.get_children():
		c.wait()
	song = current_level.song
	anim.play("FadeIn")
	await get_tree().create_timer(1.0, false).timeout
	for o in overworld.get_children():
		if o != overworld.get_child(current_level.next - 1) and o != current_level:
			o.overworld_wait()
	current_level.initial_begin()
	pause_menu.can_pause = true
	cursor.position.y = 0
	await get_tree().create_timer(2.2, false).timeout
	Music.get_child(song).begin()
	loading = false

func click():
	click_sfx.pitch_scale = randf_range(0.8, 0.9)
	click_sfx.volume_db = randf_range(-30, -25)
	click_sfx.play()

func click_2():
	click_sfx.pitch_scale = randf_range(0.7, 0.8)
	click_sfx.volume_db = randf_range(-30, -25)
	click_sfx.play()

func return_to_selection(l, n, c):
	saveData.levels[n] = 2
	if saveData.levels[n + 1] == 0:
		saveData.levels[n + 1] = 1
	if c == true:
		saveData.bugs[n] = 1
	#save()
	current_level = overworld.get_child(l - 1)
	current_level.begin()
	current_level.update_triggers(n, c)

func activate_selection(l):
	current_level = overworld.get_child(l - 1)
	current_level.initial_begin()


func next_level(l):
	current_level = levels.get_child(l - 1)
	level_number = l - 1
	Music.get_child(song).stop()
	await get_tree().create_timer(1.0, false).timeout
	current_level.begin()
	#current_level.hide()
	#current_level.active = false
	#if l == 0:
		#current_level.restart(false)
		#current_level.position.y = -50.0
		##current_level = overworld
		#if level_number != 0:
			#saveData.levels[level_number] = 2
			#if level_number + 1 < 16:
				#if saveData.levels[level_number + 1] != 2:
					#saveData.levels[level_number + 1] = 1
			#if level_number + 2 < 16:
				#if saveData.levels[level_number + 2] != 2:
					#saveData.levels[level_number + 2] = 1
			#if saveData.levels[1] == 2 and saveData.levels[2] == 2 and saveData.levels[3] == 2 and saveData.levels[4] == 2 and saveData.levels[5] == 2 and saveData.levels[6] == 2 and saveData.levels[7] == 2 and saveData.levels[8] == 2 and saveData.levels[9] == 2 and saveData.levels[10] == 2 and saveData.levels[11] == 2 and saveData.levels[12] == 2 and saveData.levels[13] == 2 and saveData.levels[14] == 2 and saveData.levels[15] == 2 and saveData.levels[16] == 0:
				#saveData.levels[16] = 1
			#save()
	##if l > 1 and l < 16:
		##saveData.levels[l - 1] = 2
		##if saveData.levels[l] != 2:
			##saveData.levels[l] = 1
		##save()
	##elif l == 16: 
		##saveData.levels[l - 1] = 2
		##l = 0
		##save()
	##elif current_level == overworld:
		##current_level.restart_overworld()
		##current_level.position.y = -50.0
		##current_level = levels.get_child(l)
		##level_number = l
	#else:
		#current_level.restart(false)
		#current_level.position.y = -50.0
		#current_level = levels.get_child(l)
		#level_number = l
	#if l == 17:
		#saveData.levels[16] = 2
		#save()
	#current_level.position.y = 0.0
	#current_level.begin()
	#current_level.show()
	#await get_tree().create_timer(2.5, false).timeout
	#pause_menu.can_pause = true
	#var n = 0
	#if saveData.levels[16] == 0:
		#while saveData.levels[n + 1] == 2:
			#n += 1
	#else:
		#n = 15
	#next_unlocked = n 
	##overworld.hint_number = n

#func overworld_return():
	#current_level.hide()
	#current_level.active = false
	#current_level.restart(false)
	#current_level.position.y = -50.0
	##current_level = overworld
	#level_number = 0
	#current_level.position.y = 0.0
	#current_level.begin()
	#current_level.show()
	#await get_tree().create_timer(2.5, false).timeout
	#pause_menu.can_pause = true

func goal(_l):
	current_level.goal()

func disable_pause():
	pause_menu.can_pause = false

func enable_pause():
	pause_menu.can_pause = true

func level_select():
	if current_level.overworld == true or loading == true:
		return
	#current_level.level_select()
	current_level.goal()
	#pause_menu.can_pause = false

func begin():
	can_grab = false
	cursor.position.y = 0
	Music.get_child(song).stop()
	loading = false

func start():
	can_grab = false
	cursor.position.y = -10
	Music.get_child(song).start()
	if current_block:
		current_block.unhover()
	

func stop():
	cam.lock_in()
	cam_acc = 2.0
	cam_fov = 30.0
	can_grab = true
	cursor.position.y = 0
	Music.get_child(song).stop()

func music_stop():
	Music.get_child(song).stop()

func deafen():
	Music.get_child(song).deafen()

func undeafen():
	Music.get_child(song).undeafen()

func restart():
	if loading == true:
		return
	current_level.restart(true)
	loading = true

func contemplate():
	Music.get_child(song).contemplate()
	cam.contemplate()

func zoom_out():
	cam_acc = 0.5
	cam_fov = 35.0


func _input(event: InputEvent) -> void:
	if event.is_action_pressed("grab") and can_grab == true and grabbing == false and current_block and blocks > 0:
		block_position = current_block.global_position
		cursor_position = cursor.global_position
		cursor_area.position.y -= 5
		blocks = 0
		current_block.grab()
		current_level.can_start = false
		#Input.set_mouse_mode(Input.MOUSE_MODE_CONFINED_HIDDEN)
		Input.set_mouse_mode(Input.MOUSE_MODE_HIDDEN)
		can_grab = false
		grabbing = true
		#Input.set_custom_mouse_cursor(grab_icon)
	elif event.is_action_pressed("grab") and grabbing == true and invalid <= 0:
		grabbing = false
		#Input.set_custom_mouse_cursor(cursor_icon)
		cursor_area.position.y += 5
		current_level.can_start = true
		#Input.set_mouse_mode(Input.MOUSE_MODE_CONFINED)
		Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
		current_block.release()
	elif event.is_action_pressed("rotate") and grabbing == true:
		current_block.get_rotated()
	elif event.is_action_pressed("fullscreen"):
		if get_window().mode == Window.MODE_FULLSCREEN:
			get_window().set_mode(Window.MODE_WINDOWED)
		else:
			get_window().set_mode(Window.MODE_FULLSCREEN)
	elif event.is_action("speedx1"):
		speedx1()
	elif event.is_action("speedx2"):
		speedx2()
	elif event.is_action("speedx3"):
		speedx3()
	#elif event.is_action("skip"):
		#goal()

func speedx1():
	Engine.time_scale = 1.0
	speed = 1

func speedx2():
	Engine.time_scale = 1.5
	speed = 2

func speedx3():
	Engine.time_scale = 2.0
	speed = 3

func follow():
	cam_follow = true
	Music.get_child(song).fade_out()

func cam_locked(l, s, g):
	Engine.time_scale = 1.0
	subject = g
	current_level.overworld_transition()
	current_level = l 
	song = s
	current_level.overworld_begin()
	await get_tree().create_timer(.1, false).timeout
	await get_tree().create_timer(current_level.overworld_delay + 1.9, false).timeout
	cam_follow = false
	Music.get_child(song).begin()
	can_grab = false
	cursor.position.y = 0
	if speed == 1:
		speedx1()
	elif speed == 2:
		speedx2()
	elif speed == 3:
		speedx3()

func _physics_process(delta: float) -> void:
	
	
	var mousePos := get_viewport().get_mouse_position()
	
	var rayStart: Vector3 = cam.project_ray_origin(mousePos)
	var dir: Vector3 = cam.project_ray_normal(mousePos)
	
	var plane := Plane(Vector3.UP)
	
	var intersection = plane.intersects_ray(rayStart, dir)
	
	if intersection:
		cursor.global_position.x = intersection.x
		cursor.global_position.z = intersection.z
	
	
	if grabbing == true:
		current_block.global_position = round(cursor.global_position + (block_position - cursor_position)) 
	
	if cam_follow == true and subject:
		cam.global_position.x = lerpf(cam.global_position.x, subject.global_position.x, delta * 2)
		cam.global_position.z = lerpf(cam.global_position.z, subject.global_position.z - 23.5, delta * 2)
	else:
		cam.global_position.x = lerpf(cam.global_position.x, current_level.global_position.x, delta * 3)
		cam.global_position.z = lerpf(cam.global_position.z, current_level.global_position.z - 9.5, delta * 3)
	
	cam.fov = lerpf(cam.fov, cam_fov, delta * cam_acc)

func block_move(p):
	current_block.global_position = p

func _on_cursor_area_body_entered(body: Node3D) -> void:
	if body.is_in_group("block") and grabbing == false:
		blocks += 1
		can_grab = true
		if current_block != null:
			current_block.unhover()
		current_block = body
		current_block.hover()


func _on_cursor_area_body_exited(body: Node3D) -> void:
	if body.is_in_group("block") and grabbing == false:
		blocks -= 1
		if blocks <= 0:
			current_block.unhover()
			can_grab = false


func _on_death_plane_body_entered(body: Node3D) -> void:
	if body.is_in_group("subject"):
		body.fall()
	elif body.is_in_group("cube"):
		body.fall()


func _on_cursor_area_area_entered(area: Area3D) -> void:
	if area.is_in_group("switch") and grabbing == false:
		blocks += 1
		can_grab = true
		if current_block != null:
			current_block.unhover()
		current_block = area
		current_block.hover()


func _on_cursor_area_area_exited(area: Area3D) -> void:
	if area.is_in_group("switch") and grabbing == false:
		blocks -= 1
		if blocks <= 0:
			current_block.unhover()
			can_grab = false
