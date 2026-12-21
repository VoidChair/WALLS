extends Camera3D

@onready var cam_anim: AnimationPlayer = $CamAnim
@onready var stars: Node3D = $Stars
var sitting = false

func _ready() -> void:
	cam_anim.play("Hidden")
	for s in stars.get_children():
		s.hidden()

func contemplate():
	sitting = true
	await get_tree().create_timer(3.0, false).timeout
	if sitting == false:
		return
	get_tree().current_scene.zoom_out()
	cam_anim.play("Chill")
	stars.show()
	for s in stars.get_children():
		s.sit()

func lock_in():
	if sitting == false:
		return
	sitting = false
	cam_anim.play("LockIn")
	cam_anim.queue("Hidden")
	for s in stars.get_children():
		s.hidden()
