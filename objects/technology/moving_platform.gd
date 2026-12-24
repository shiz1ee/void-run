extends AnimatableBody3D

@onready var start := position

var elapsed := 0.0

func _physics_process(delta: float) -> void:
	#if GameState.crystals_collected < 1:
	#	return
	
	elapsed += delta
	
	var weight := (1.0 - cos(elapsed * TAU / 4.2)) * 0.5
	
	position = start + Vector3(-2.5, 0.7, -1.8) * weight
