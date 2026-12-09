extends Node3D

@export var preview_active: bool = true
@export var animation_speed: float = 1.4

@onready var ring_01: MeshInstance3D = $Ring01
@onready var ring_02: MeshInstance3D = $Ring02

var elapsed: float = 0.0

func _ready() -> void:
	set_active(preview_active)

func _process(delta: float) -> void:
	elapsed += delta * animation_speed
	
	var wave := sin(elapsed) * 0.5 + 0.5
	
	ring_01.position.y = lerpf(0.25, 0.95, wave)
	ring_02.position.y = lerpf(1.15, 1.85, wave)
	
	var pulse := 1.0 + sin(elapsed * 2.0) * 0.025
	
	ring_01.scale = Vector3(pulse, 1.0, pulse)
	ring_02.scale = Vector3(pulse, 1.0, pulse)

func set_active(active: bool) -> void:
	visible = active
	set_process(active)
