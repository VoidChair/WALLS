extends Area3D

var starting_pos: Vector3
var grabbed = false
var subject: Node3D
var target: Node3D
var delay : float
var active = false
var resetting = false
@onready var anim: AnimationPlayer = $AnimationPlayer
@onready var color_anim: AnimationPlayer = $ColorAnim
@onready var coll: CollisionShape3D = $CollisionShape3D

func _ready() -> void:
	hide()
	starting_pos = global_position
	rotation.y = deg_to_rad(180)


func _process(delta: float) -> void:
	if active == false:
		return
	#rotation.y += delta * 0.5333333ff
	
	if grabbed == true:
		global_position.y = lerpf(global_position.y, target.global_position.y, delta * 3)
		global_position.x = lerpf(global_position.x, target.global_position.x, delta * 2)
		global_position.z = lerpf(global_position.z, target.global_position.z, delta * 2)
		rotation.y = lerp_angle(rotation.y, subject.mesh.rotation.y, delta * 3)


func _on_body_entered(body: Node3D) -> void:
	if body.is_in_group("subject") and grabbed == false:
		body.collect(self)
		subject = body

func collect(c, p):
	if resetting == true:
		return
	target = p
	grabbed = true
	if c == 1:
		color_anim.play("Blue")
	elif c == 2:
		color_anim.play("Red")
	elif c == 3:
		color_anim.play("Purple")

func reset():
	resetting = true
	if grabbed == true:
		grabbed = false
		color_anim.play("RESET")
	global_position = starting_pos
	rotation.y = deg_to_rad(180)
	await get_tree().create_timer(1, false).timeout
	resetting = false

func begin():
	coll.set_deferred("disabled", false)
	grabbed = false
	color_anim.play("RESET")
	hide()
	delay = abs((global_position - get_parent_node_3d().global_position).length()) * 0.04
	print(delay)
	await get_tree().create_timer(delay + 1, false).timeout
	anim.play("Spawn")
	await get_tree().create_timer(0.05, false).timeout
	show()
	active = true

func goal():
	coll.set_deferred("disabled", true)
	active = false
	#await get_tree().create_timer((delay * -1) + 2.0, false).timeout
	anim.play_backwards("Spawn")
