extends Area3D

@export var walls: Node3D


func _on_body_entered(body: Node3D) -> void:
	if body.is_in_group("subject"):
		for c in walls.get_children():
			c.flip()
