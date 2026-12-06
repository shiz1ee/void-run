extends Area3D

@export var rotation_speed: float = 1.5
@export var float_speed: float = 2.0
@export var float_height: float = 0.15
@export var crystal_id: StringName

@onready var visual: Node3D = $Visual

var time: float = 0.0

func _process(delta: float) -> void:
	time += delta
	
	visual.rotate_y(rotation_speed * delta)
	visual.position.y = sin(time * float_speed) * float_height

func _ready() -> void:
	if crystal_id == &"":
		push_warning("Crystal has no assigned ID.")
		return
	
	if GameState.has_crystal(crystal_id):
		queue_free()
		return
	body_entered.connect(_on_body_entered)


func _on_body_entered(body: Node3D) -> void:
	if body.is_in_group("player"):
		if GameState.collect_crystal(crystal_id):
			queue_free()
