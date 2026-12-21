extends StaticBody3D

@onready var anim: AnimationPlayer = $AnimationPlayer
var delay := 1.0
@onready var coll: CollisionShape3D = $CollisionShape3D

func _ready() -> void:
	hide()

func begin():
	coll.set_deferred("disabled", false)
	delay = abs((global_position - get_parent_node_3d().global_position).length()) * 0.06
	await get_tree().create_timer(delay, false).timeout
	anim.play("Begin")
	await get_tree().create_timer(.05, false).timeout
	show()

func goal():
	await get_tree().create_timer((delay * -1) + 2.0, false).timeout
	anim.stop()
	anim.play_backwards("Begin")
	coll.set_deferred("disabled", true)
