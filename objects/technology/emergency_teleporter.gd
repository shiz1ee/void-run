extends Node3D

const LOCAL_ASSET_PATH = "res://assets/third_party/fab/teleporter/teleporter_visual.tscn"

@export var use_local_asset: bool = true
@onready var visual_mount: Node3D = $VisualMount
@onready var fallback: StaticBody3D = $Fallback

func _ready() -> void:
	load_visual()
	
func load_visual() -> void:
	if not use_local_asset:
		return
	
	if not ResourceLoader.exists(LOCAL_ASSET_PATH):
		print("Teleporter: Using fallback model.")
		return
	
	var asset := ResourceLoader.load(LOCAL_ASSET_PATH) as PackedScene
	
	if asset == null:
		push_warning("Teleporter: Unable to load local asset.")
		return
	
	var visual := asset.instantiate()
	visual_mount.add_child(visual)
	
	remove_child(fallback)
	fallback.queue_free()
	
	print("Teleporter: Local asset loaded.")
