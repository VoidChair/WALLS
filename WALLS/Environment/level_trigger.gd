extends Area3D


@export var level := "1"
@export var next := 1
@export var end := false
@export var current_level : Node3D
@onready var level_number: Label3D = $Cube1/LevelNumber
@onready var anim: AnimationPlayer = $AnimationPlayer
@onready var color: AnimationPlayer = $Color
@onready var sfx: AudioStreamPlayer = $SFX
@onready var area_coll: CollisionShape3D = $CollisionShape3D
var delay := 0.05
var active = false

#func begin():
func _ready() -> void:
	await get_tree().create_timer(0.1, false).timeout
	if get_tree().current_scene.saveData.levels[next] == 0:
		
		#if get_parent_node_3d().get_parent_node_3d().subject == 1:
			#color.play("blue")
			##color.queue("flag_blue")
		#elif get_parent_node_3d().get_parent_node_3d().subject == 2:
			#color.play("red")
		#elif get_parent_node_3d().get_parent_node_3d().subject == 3:
			#color.play("purple")
		area_coll.set_deferred("disabled", false)
		show()
		position.y = 0
		color.play("locked")
		#area_coll.set_deferred("disabled", true)
	elif get_tree().current_scene.saveData.levels[next] == 1:
		if get_parent_node_3d().get_parent_node_3d().subject == 1:
			color.play("blue")
			#color.queue("flag_blue")
		elif get_parent_node_3d().get_parent_node_3d().subject == 2:
			color.play("red")
		elif get_parent_node_3d().get_parent_node_3d().subject == 3:
			color.play("purple")
		area_coll.set_deferred("disabled", false)
		show()
		position.y = 0
	elif get_tree().current_scene.saveData.levels[next] == 2:
		if get_parent_node_3d().get_parent_node_3d().subject == 1:
			color.play("blue")
			color.queue("flag_blue")
		elif get_parent_node_3d().get_parent_node_3d().subject == 2:
			color.play("red")
			color.queue("flag_red")
		elif get_parent_node_3d().get_parent_node_3d().subject == 3:
			color.play("purple")
			color.queue("flag_purple")
		area_coll.set_deferred("disabled", false)
		show()
		position.y = 0
	if get_tree().current_scene.saveData.bugs[next] == 1:
		if get_parent_node_3d().get_parent_node_3d().subject == 1:
			color.queue("bug_blue")
			#color.queue("flag_blue")
		elif get_parent_node_3d().get_parent_node_3d().subject == 2:
			color.queue("bug_red")
		elif get_parent_node_3d().get_parent_node_3d().subject == 3:
			color.queue("bug_purple")
	if end == true:
		level_number.text = "?"
	else:
		level_number.text = level
	#anim.play("hidden")
	#anim.play("start")
	#anim.play("start")
	#active = true

func begin():
	if active == true:
		return
	anim.play("hidden")
	active = true
	delay = abs((global_position - get_parent_node_3d().global_position).length()) * 0.05
	await get_tree().create_timer(delay, false).timeout
	anim.play("start")

func activate():
	active = true

func goal():
	active = false
	await get_tree().create_timer((delay * -1) + 2.0, false).timeout
	anim.play_backwards("start")

func _on_body_entered(body: Node3D) -> void:
	if active == false:
		return
	if body.is_in_group("subject"):
		#active = false
		body.goal()
		sfx.play()
		current_level.next_level(next)
		#get_tree().current_scene.level(level)
		#get_tree().current_scene.goal(next)
		#get_parent_node_3d().get_parent_node_3d().next = next
		#get_tree().current_scene.next_level(next)

func locked():
	color.play("locked")

func unlocked():
	area_coll.set_deferred("disabled", false)
	if get_parent_node_3d().get_parent_node_3d().subject == 1:
		color.play("blue")
	elif get_parent_node_3d().get_parent_node_3d().subject == 2:
		color.play("red")
	elif get_parent_node_3d().get_parent_node_3d().subject == 3:
		color.play("purple")

func completed(c):
	if get_parent_node_3d().get_parent_node_3d().subject == 1:
		color.play("flag_blue")
		#color.play("flag")
		if c == true:
			color.queue("bug_blue")
			#color.queue("bug")
	elif get_parent_node_3d().get_parent_node_3d().subject == 2:
		color.play("flag_red")
		#color.play("flag")
		if c == true:
			color.queue("bug_red")
			#color.queue("bug")
	elif get_parent_node_3d().get_parent_node_3d().subject == 3:
		color.play("flag_purple")
		#color.play("flag")
		if c == true:
			color.queue("bug_purple")
			#color.queue("bug")
