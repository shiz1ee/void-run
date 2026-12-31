class_name MeltdownArena extends Node3D


@onready var key: DirectionalLight3D = $Environment/DirectionalLight3D
@onready var world: WorldEnvironment = $Environment/WorldEnvironment

@onready var lights: Array[OmniLight3D] = [
	$Decorations/ResearchStation/ResearchLight,
	$Decorations/CargoStation/CargoLight,
	$Decorations/MaintenanceStation/MaintenanceLight,
	$Decorations/ReactorStation/ReactorLight
]

var danger := 0.0
var phase := 0.0

func _ready() -> void:
	world.environment = world.environment.duplicate() as Environment

func update_alarm(delta: float, cores: int, seconds: float) -> void:
	var target := minf(cores / 4.0, 1.0)
	
	if seconds <= 30.0:
		target = 1.0
	elif seconds <= 60.0:
		target = maxf(target, 0.6)
	danger = move_toward(danger, target, delta * 0.5)
	
	phase += delta * (6.0 if seconds <= 10.0 else 3.0)
	
	var pulse := 0.5 + 0.5 * sin(phase)
	6.0 if seconds <= 10.0 else 3.0
	
	key.light_energy = lerpf(0.8, 0.52, danger)
	
	world.environment.fog_light_color = Color("#302052").lerp(
		Color("#501727"),
		danger
	)
	
	for light in lights:
		light.light_color = Color("#ffb347").lerp(
			Color("#ff3528"),
			danger
		)
		
		var strength := 1.5 if light == lights[3] else 0.7
		
		light.light_energy = 1.2 + strength * danger * pulse
