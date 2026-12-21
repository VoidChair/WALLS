extends Node3D

var targets: Array
var target_1 = false
var subject: Node3D
var locked = false
@onready var test_mesh: MeshInstance3D = $TestMesh
@onready var ray: ShapeCast3D = $Ray1
@onready var ray_2: ShapeCast3D = $Ray2
@onready var mesh_root: Node3D = $MeshRoot
@onready var anim: AnimationPlayer = $AnimationPlayer
@onready var laser: MeshInstance3D = $Laser

func _physics_process(_delta: float) -> void:
	if ray.is_colliding():
		laser.scale.z = (ray.get_collision_point(0) - global_position).length()
	else:
		laser.scale.z = 100
	#if targets.size() <= 0: return
	#ray_1.look_at(targets[0].global_position + Vector3(0, 1.0, 0), Vector3.UP, true)
	#if ray_1.is_colliding():
		#if ray_1.get_collider(0).is_in_group("subject"):
			#target_1 = true
			#locked = true
			#subject = ray_1.get_collider(0)
			#lock_on()
			#mesh_root.look_at(targets[0].global_position, Vector3.UP, true)
	#else:
		#target_1 = false
		#locked = false
	#if targets.size() <= 1: return
	#ray_2.look_at(targets[0].global_position + Vector3(0, 1.0, 0), Vector3.UP, true)
	#if ray_2.is_colliding():
		#if ray_2.get_collider(0).is_in_group("subject") and target_1 == false:
			#subject = ray_2.get_collider(0)
			#mesh_root.look_at(targets[1].global_position, Vector3.UP, true)
			#lock_on()
	#
	#for s in targets:
		#var space_state = get_world_3d().direct_space_state
		#var query = PhysicsRayQueryParameters3D.create(global_position + Vector3(0, 1, 0), s.global_position + Vector3(0, 1, 0))
		#var result = space_state.intersect_ray(query)
		#if result.is_empty():
			#pass
		#else:
			#test_mesh.global_position = result["position"]
			#print(result["position"])

func lock_on():
	if locked == true:
		return
	locked = true
	anim.play("lock_on")

func fire():
	if subject and locked == true:
		subject.explode()

func repeat():
	locked = false


func _on_detect_area_body_entered(body: Node3D) -> void:
	if body.is_in_group("subject") and ray.is_colliding():
		if ray.get_collider(0).is_in_group("subject"):
			body.explode()
		#targets.append(body)


#func _on_detect_area_body_exited(body: Node3D) -> void:
	#if body.is_in_group("subject"):
		#targets.erase(body)
