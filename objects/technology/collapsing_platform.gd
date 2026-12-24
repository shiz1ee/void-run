extends CSGBox3D

const WARNING = preload(
	"res://assets/materials/emissive/emission_amber.tres"
)

var busy := false

func _ready() -> void:
	$Landing.body_entered.connect(_on_landing)

func _on_landing(body: Node3D) -> void:
	if busy or GameState.crystals_collected < 1:
		return
	
	if not body.is_in_group("player"):
		return
	
	busy = true
	
	var original := material
	material = WARNING
	
	await get_tree().create_timer(0.9).timeout
	
	use_collision = false
	hide()
	
	await get_tree().create_timer(2.5).timeout
	
	material = original
	use_collision = true
	show()
	
	busy = false
