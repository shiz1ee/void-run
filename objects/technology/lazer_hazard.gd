extends Area3D

@export var required_cores: int = 0
@export var travel_distance: float = 2.5
@export var cycle_duration: float = 3.5
@export var phase_offset: float = 0.0

@onready var initial_position: Vector3 = self.position

var elapsed := 0.0

func _ready() -> void:
	hide()
	monitoring = false
	
	body_entered.connect(_on_hit)

func _physics_process(delta: float) -> void:
	if GameState.crystals_collected < required_cores:
		return
	
	if not visible:
		show()
		monitoring = true
	
	elapsed += delta
	
	var phase := elapsed * TAU / cycle_duration
	var movement := sin(phase + phase_offset)
	
	self.position.x = initial_position.x + movement * travel_distance

func _on_hit(body: Node3D) -> void:
	if visible and body.is_in_group("player") and body.is_physics_processing():
		body.fell.emit()
