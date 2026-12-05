class_name Interactable
extends Node

signal interacted

@export var prompt: String = "Interact"
@export var enabled: bool = true

func interact() -> bool:
	if not enabled:
		return false
		
	interacted.emit()
	print("Interaction successful: ", prompt)
	return true
