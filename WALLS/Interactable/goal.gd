extends Area3D

@onready var anim: AnimationPlayer = $AnimationPlayer
@onready var goal_sfx: AudioStreamPlayer = $GoalSFX
@onready var goal_sfx_2: AudioStreamPlayer = $GoalSFX2
@export var current_scene : Node3D
@export var title_screen := false
var active = false
var delay := 0.05

func _ready() -> void:
	anim.play("hidden")

func begin():
	#delay = (abs(global_position.x) + global_position.z) * 0.04
	delay = abs((global_position - get_parent_node_3d().global_position).length()) * 0.1
	await get_tree().create_timer(delay, false).timeout
	active = true
	anim.play("start")

func goal():
	await get_tree().create_timer((delay * -1) + 2.0, false).timeout
	active = false
	anim.play_backwards("start")
	anim.queue("hidden")


func goal_sound():
	goal_sfx.play()

func goal_one():
	pass

func _on_body_entered(body: Node3D) -> void:
	if body.is_in_group("subject") and active == true and title_screen == false:
		body.goal()
		goal_sfx_2.play()
		current_scene.goal()
		#get_tree().current_scene.goal()
	elif body.is_in_group("subject") and active == true and title_screen == true:
		body.goal()
		goal_sfx_2.play()
		current_scene.title_goal()
