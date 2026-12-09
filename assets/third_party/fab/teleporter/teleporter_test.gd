extends Node3D

func _ready() -> void:
	for node in find_children("*", "MeshInstance3D", true, false):
		var mesh_node := node as MeshInstance3D
		var bounds := mesh_node.global_transform * mesh_node.get_aabb()
		
		print("Mesh: ", mesh_node.name)
		print("Size: ", bounds.size)
		print("Minimum: ", bounds.position)
		print("Maximum: ", bounds.end)
		print("---------------------")
