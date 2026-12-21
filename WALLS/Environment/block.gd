extends MeshInstance3D

@onready var anim: AnimationPlayer = $AnimationPlayer
var delay = 0.05
@export var audible = true
var falling = false
@onready var positioner: Node3D = $Positioner
var starting_pos : Vector3
var offset = 0.0
@onready var coll: CollisionShape3D = $StaticBody3D/CollisionShape3D

func _ready() -> void:
	anim.play("hidden")
	starting_pos = global_position
	offset = global_position.y - positioner.position.y

func _process(_delta: float) -> void:
	if falling == true:
		global_position.y = positioner.position.y + offset

func begin():
	hide()
	coll.set_deferred("disabled", false)
	falling = true
	#return
	#sfx.pitch_scale = 0.86
	#sfx.pitch_scale = randf_range(0.8, 0.9)
	#sfx.volume_db = -40.0
	#delay = (abs(global_position.x) + global_position.z) * 0.04
	delay = abs((starting_pos - get_parent_node_3d().global_position).length()) * 0.05
	await get_tree().create_timer(delay, false).timeout
	anim.stop()
	anim.play("start")
	show()
	await get_tree().create_timer(0.4, false).timeout
	if audible == true:
		get_tree().current_scene.click()
	await get_tree().create_timer(0.2, false).timeout
	falling = false

func wait():
	coll.set_deferred("disabled", false)

func goal():
	falling = true
	#return
	#sfx.pitch_scale = 0.78
	#sfx.pitch_scale = randf_range(0.7, 0.8)
	await get_tree().create_timer((delay * -1) + 2.0, false).timeout
	if audible == true:
		get_tree().current_scene.click_2()
	anim.stop()
	anim.play_backwards("start")
	await get_tree().create_timer(2.0, false).timeout
	falling = false
	coll.set_deferred("disabled", true)
