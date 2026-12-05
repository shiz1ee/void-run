extends StaticBody3D

@onready var interactable: Interactable = $Interactable

func _ready() -> void:
	interactable.interacted.connect(_on_interacted)
	interactable.enabled = not GameState.has_flag(
		"black_box_recovered"
	)

func _on_interacted() -> void:
	GameState.recover_black_box()
	
	interactable.enabled = false
