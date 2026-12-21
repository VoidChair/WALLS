extends StaticBody3D

@onready var anim: AnimationPlayer = $AnimationPlayer
var delay := 0.05
@export var activated = false
@export var target: Node3D


func begin():
	pass

func activate():
	if target:
		target.activate()
	anim.play("Activate")

func deactivate():
	if target:
		target.deactivate()
	anim.play_backwards("Activate")

func goal():
	pass
	#await get_tree().create_timer((delay * -1) + 2.0, false).timeout
	#anim.play("goal")

func reset():
	if target:
		target.reset()
	anim.stop()
	anim.play("RESET")
	pass
