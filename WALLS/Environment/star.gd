extends Node3D

@onready var anim: AnimationPlayer = $AnimationPlayer
var wait_time = 1.0
var star_scale = 1.0
var active = true

func _ready() -> void:
	start()

func hidden():
	active = false

func sit():
	active = true
	start()

func start():
	anim.play("Hidden")
	wait_time = randf_range(1.0, 36.0)
	await get_tree().create_timer(wait_time, false).timeout
	if active == false:
		return
	star_scale = randf_range(0.5, 1.0)
	scale = Vector3(star_scale, star_scale, star_scale)
	anim.speed_scale= randf_range(1.0, 1.5)
	anim.play("Shimmer")
	wait_time = randf_range(1.0, 10.0)
	await get_tree().create_timer(wait_time, false).timeout
	if active == false:
		return
	shimmer()

func shimmer():
	anim.speed_scale= randf_range(1.0, 1.5)
	star_scale = randf_range(0.5, 1.0)
	scale = Vector3(star_scale, star_scale, star_scale)
	anim.play("Shimmer")
	wait_time = randf_range(24.0, 36.0)
	await get_tree().create_timer(wait_time, false).timeout
	if active == false:
		return
	shimmer()
