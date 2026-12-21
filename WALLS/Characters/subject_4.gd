extends CharacterBody3D

@onready var forward: Area3D = $Looker/Forward
@onready var forward_coll: CollisionShape3D = $Looker/Forward/CollisionShape3D
@onready var left: RayCast3D = $Looker/Left
@onready var left_2: RayCast3D = $Looker/Left2

@onready var right: RayCast3D = $Looker/Right
@onready var right_2: RayCast3D = $Looker/Right2

@onready var front: RayCast3D = $Looker/Front
@onready var pit_detect: RayCast3D = $Looker/PitDetect
@onready var pit_detect_2: RayCast3D = $Looker/PitDetect2

@onready var pit_detect_right: RayCast3D = $Looker/PitDetectRight
@onready var pit_detect_right_2: RayCast3D = $Looker/PitDetectRight2

@onready var pit_detect_left: RayCast3D = $Looker/PitDetectLeft
@onready var pit_detect_left_2: RayCast3D = $Looker/PitDetectLeft2

@onready var line_of_sight: Node3D = $Looker/LineOfSight
@onready var looker: Node3D = $Looker

@onready var mesh: Node3D = $MeshControl
@onready var coll: CollisionShape3D = $CollisionShape3D

@onready var interact_anim: AnimationPlayer = $InteractAnim

@onready var trail_timer: Timer = $TrailTimer
@onready var dots: Node3D = $Dots
const TRAIL = preload("res://Characters/subject_4_trail.tscn")

@onready var bonk_sfx: AudioStreamPlayer = $BonkSFX
@onready var bonk_sfx_2: AudioStreamPlayer = $BonkSFX2

@export var starting_rot := 0.0
var starting_position := Vector3(0, 0, 0)
var started = false
var delay := 0.05

var speed = 10.0
var acc = 1.0
var decel = 8.0
var rot_acc = 10.0
var grav = -60.0
var ascend = false
var grounded = false

var can_move = false
var can_fall = false
var interrupt = false

var left_turn = true
var right_turn = true
var go_forward = true
var walled = false
var pit = false

@onready var destroy_timer: Timer = $DestroyTimer
@onready var distance_check: Area3D = $DistanceCheck
var destructive = false
var last_pos := Vector3(0, 0, 0)

var test = 0

func begin():
	distance_check.global_position = Vector3(snappedf(global_position.x, 0.5), 0, snappedf(global_position.z, 0.5))
	ascend = false
	looker.rotation.y = deg_to_rad(starting_rot)
	mesh.rotation.y = looker.rotation.y
	starting_position = global_position * Vector3(1, 0, 1)
	#global_position.y = 30.0
	show()
	delay = (abs(global_position.x) + global_position.z) * 0.04 + 0.05
	await get_tree().create_timer(delay, false).timeout
	coll.set_deferred("disabled", false)
	velocity.y = grav
	can_fall = true

func start():
	if dots.get_child_count() > 0:
		for c in dots.get_children():
			c.queue_free()
	can_move = true
	started = true
	trail_timer.start()
	trail_timer.paused = false
	destroy_timer.start()
	last_pos = Vector3(snappedf(global_position.x, 0.5), 0, snappedf(global_position.z, 0.5))

func reset():
	#anim_tree.active = false
	#anim_tree.active = true
	grounded = true
	#anim_tree["parameters/conditions/fall"] = false
	#anim_tree["parameters/conditions/land"] = true
	#anim_tree["parameters/Movement/blend_position"] = 0
	can_move = false
	can_fall = true
	started = false
	ascend = false
	walled = false
	global_position = starting_position
	looker.rotation.y = deg_to_rad(starting_rot)
	mesh.rotation.y = looker.rotation.y
	mesh.rotation.x = 0.0
	mesh.show()
	velocity = Vector3(0, 0, 0)
	distance_check.global_position = Vector3(snappedf(global_position.x, 0.5), 0, snappedf(global_position.z, 0.5))
	#cube_anim.stop()
	#cube_anim.queue("Drop")
	#cube_hold = false
	trail_timer.stop()
	trail_timer.paused = false
	destroy_timer.stop()
	destructive = false
	coll.set_deferred("disabled", false)
	if dots.get_child_count() > 0:
		for c in dots.get_children():
			c.pause()

func _physics_process(delta: float) -> void:
	if not is_on_floor() and can_fall == true:
		velocity.y += grav * delta 
		if grounded == true:
			grounded = false
			#if pit == true:
				#anim_tree["parameters/conditions/land"] = false
				#anim_tree["parameters/conditions/fall"] = true
	elif is_on_floor() and grounded == false:
		interact_anim.play("Drop")
		grounded = true
		#anim_tree["parameters/conditions/fall"] = false
		#anim_tree["parameters/conditions/land"] = true
	
	
	if left.is_colliding() or left_2.is_colliding() or not pit_detect_left.is_colliding() or not pit_detect_left_2.is_colliding():
		left_turn = false
	else:
		left_turn = true
	
	if right.is_colliding() or right_2.is_colliding() or not pit_detect_right.is_colliding() or not pit_detect_right_2.is_colliding():
		right_turn = false
	else:
		right_turn = true
	
	if front.is_colliding():
		go_forward = false
	else:
		go_forward = true
	
	
	
	
	var direction := looker.transform.basis.z
	if can_move and is_on_floor():
		velocity.x = lerp(velocity.x, direction.x * speed, delta * acc)
		velocity.z = lerp(velocity.z, direction.z * speed, delta * acc)
	else:
		velocity.x = lerp(velocity.x, direction.x * 0, delta * decel)
		velocity.z = lerp(velocity.z, direction.z * 0, delta * decel)
	
	mesh.rotation.y = lerp_angle(mesh.rotation.y, looker.rotation.y, delta * rot_acc)
	if walled == true:
		mesh.rotation.x -= (abs(velocity.x) + abs(velocity.z)) * delta * 6
		mesh.rotation.x = lerp_angle(mesh.rotation.x, 0.0, delta * 3)
	#elif not is_on_floor() and can_move == true:
		#mesh.rotation.x += abs(velocity.y) * delta * 1.0
	else:
		mesh.rotation.x += (abs(velocity.x) + abs(velocity.z)) * delta
		#mesh.rotation.x += abs(velocity.length()) * delta
	#mesh.rotation.x += (abs(velocity.x) + abs(velocity.z)) * delta
	
	move_and_slide()

func intersection():
	if walled == true or interrupt == true or started == false:
		return
	can_move = false
	walled = true
	#anim_tree["parameters/conditions/go"] = false
	#anim_tree["parameters/conditions/look"] = true
	trail_timer.paused = true
	#cube_anim.play("Look")
	#await get_tree().create_timer(0.6, false).timeout
	if started == false or interrupt == true or walled == false:
		return
	if left_turn == true:
		looker.rotation.y += deg_to_rad(90)
		#anim_tree["parameters/conditions/look"] = false
		#anim_tree["parameters/conditions/go"] = true
		await get_tree().create_timer(0.1, false).timeout
		if started == false:
			return
		walled = false
		#cube_anim.play("CollisionReset")
		can_move = true
		destroy_timer.start()
		trail_timer.paused = false
		return
	#await get_tree().create_timer(0.7, false).timeout
	if started == false or interrupt == true or walled == false:
		return
	if right_turn == true:
		looker.rotation.y += deg_to_rad(-90)
	else:
		looker.rotation.y += deg_to_rad(180)
	#anim_tree["parameters/conditions/look"] = false
	#anim_tree["parameters/conditions/go"] = true
	await get_tree().create_timer(0.1, false).timeout
	if started == false or interrupt == true:
		return
	walled = false
	#cube_anim.play("CollisionReset")
	can_move = true
	destroy_timer.start()
	trail_timer.paused = false

func bonk():
	distance_check.global_position = Vector3(snappedf(global_position.x, 0.5), 0, snappedf(global_position.z, 0.5))
	#anim_tree["parameters/conditions/bonk"] = true
	can_move = false
	trail_timer.paused = true
	walled = true
	destructive = false
	destroy_timer.stop()
	#velocity = Vector3(0, 0, 0)
	velocity = looker.transform.basis.z * -2.0
	#global_position.x = snappedf(global_position.x, 1.0)
	#global_position.z = snappedf(global_position.z, 1.0)
	bonk_sfx.pitch_scale = randf_range(1.1, 1.3)
	bonk_sfx.play()
	bonk_sfx_2.play()
	await get_tree().create_timer(0.5, false).timeout
	#can_move = false
	#anim_tree["parameters/conditions/bonk"] = false
	await get_tree().create_timer(0.6, false).timeout
	if started == false or walled == false:
		return
	#looker.rotation.y += deg_to_rad(-90)
	#cube_anim.play("CollisionReset")
	await get_tree().create_timer(0.1, false).timeout
	if started == false or walled == false:
		return
	walled = false
	intersection()
	return
	#can_move = true
	#trail_timer.paused = false

func fall():
	if started == false:
		return
	interact_anim.play("Fall")
	await get_tree().create_timer(0.3, false).timeout
	if started == false:
		return
	can_fall = false
	can_move = false
	velocity = Vector3(0, 0, 0)
	mesh.hide()
	await get_tree().create_timer(0.7, false).timeout
	if started == false:
		return
	can_move = false
	trail_timer.paused = true
	interact_anim.play("Spawn")
	can_fall = true
	velocity = Vector3(0, 0, 0)
	global_position = starting_position + Vector3(0, 30, 0)
	looker.rotation.y = deg_to_rad(starting_rot)
	mesh.rotation.y = looker.rotation.y
	mesh.rotation.x = 0
	mesh.show()
	destroy_timer.stop()
	destructive = false
	await get_tree().create_timer(1.5, false).timeout
	if started == false:
		return
	trail_timer.paused = false
	can_move = true
	distance_check.global_position = Vector3(snappedf(global_position.x, 0.5), 0, snappedf(global_position.z, 0.5))
	last_pos = Vector3(snappedf(global_position.x, 0.5), 0, snappedf(global_position.z, 0.5))
	destroy_timer.start()

func _on_trail_timer_timeout() -> void:
	var dot = TRAIL.instantiate()
	dots.add_child(dot)
	dot.global_position = global_position


func _on_forward_body_entered(body: Node3D) -> void:
	#if body.is_in_group("block") and walled == false and can_move == true:
		#print(destroy_timer.time_left)
	#if body.is_in_group("block") and walled == false and can_move == true and velocity.length() > 6.0:
	if body.is_in_group("block") and walled == false and can_move == true and destructive == true:
		body.destroy()
		#print((last_pos - current_pos).length())
		distance_check.global_position = Vector3(snappedf(global_position.x, 0.5), 0, snappedf(global_position.z, 0.5))
		destructive = false
		if velocity.x > 0.1:
			velocity.x = floorf(2.0)
		elif velocity.x < -0.1:
			velocity.x = floorf(-2.0)
		elif velocity.z > 0.1:
			velocity.z = floorf(2.0)
		elif velocity.z < -0.1:
			velocity.z = floorf(-2.0)
	#if body.is_in_group("block") and walled == false and can_move == true:
		#var current_pos = Vector3(snappedf(global_position.x, 0.5), 0, snappedf(global_position.z, 0.5))
		#if abs((last_pos - current_pos).length()) > 3.5:
			#body.destroy()
			#print(global_position)
			##print((last_pos - current_pos).length())
			#last_pos = Vector3(snappedf(global_position.x, 0.5), 0, snappedf(global_position.z, 0.5))
			#if velocity.x > 0.1:
				#velocity.x = floorf(2.0)
			#elif velocity.x < -0.1:
				#velocity.x = floorf(-2.0)
			#elif velocity.z > 0.1:
				#velocity.z = floorf(2.0)
			#elif velocity.z < -0.1:
				#velocity.z = floorf(-2.0)
			#destructive = false
			#destroy_timer.start()
		#else:
			#bonk()
	elif body.is_in_group("environment") and walled == false and can_move == true:
		bonk()
	elif body.is_in_group("cube") and walled == false and can_move == true:
		bonk()


func _on_destroy_timer_timeout() -> void:
	pass
	#destructive = true
	#print("destroy")


func _on_distance_check_body_entered(body: Node3D) -> void:
	if body.is_in_group("ball") and can_move == true:
		destructive = true
		velocity.x *= 1.2
		velocity.z *= 1.2
