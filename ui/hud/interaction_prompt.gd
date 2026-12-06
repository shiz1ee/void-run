extends Control

const FADE_DURATION = 0.15
const HIGHLIGHT_COLOR = Color("#28e7f2")

@export var player: PioneerPlayer

@onready var panel: PanelContainer = $PromptPanel
@onready var prompt_label: Label = $PromptPanel/HBoxContainer/PromptLabel
@onready var key_label: Label = $PromptPanel/HBoxContainer/KeyLabel
@onready var confirm_sound: AudioStreamPlayer = $ConfirmSound
@onready var reticle: TextureRect = player.get_node("Reticle")

var prompt_visible: bool = false
var fade_tween: Tween
var feedback_tween: Tween

func _ready() -> void:
	panel.modulate.a = 0.0
	key_label.modulate = HIGHLIGHT_COLOR
	
	player.interaction_succeeded.connect(
		_on_interaction_succeeded
	)
func _process(_delta: float) -> void:
	if SceneManager.is_transitioning:
		set_prompt("")
		return
	
	var target = player.get_interactable()
	
	if target != null:
		set_prompt(target.prompt)
	else:
		set_prompt("")

func set_prompt(message: String) -> void:
	var should_show = not message.is_empty()
	
	if should_show:
		prompt_label.text = message
	if should_show == prompt_visible:
		return
	
	prompt_visible = should_show
	
	if fade_tween != null and fade_tween.is_running():
		fade_tween.kill()
	
	fade_tween = create_tween()
	fade_tween.set_parallel(true)
	
	var target_alpha = 1.0 if should_show else 0.0
	var target_color = HIGHLIGHT_COLOR if should_show else Color.WHITE
	
	fade_tween.tween_property(
		panel,
		"modulate:a",
		target_alpha,
		FADE_DURATION
	)

	fade_tween.tween_property(
		reticle,
		"modulate",
		target_color,
		FADE_DURATION
	)

func _on_interaction_succeeded() -> void:
	confirm_sound.play()
	
	if feedback_tween != null and feedback_tween.is_running():
		feedback_tween.kill()
	
	key_label.modulate = Color("#39ff88")
	
	feedback_tween = create_tween()
	feedback_tween.tween_property(
		key_label,
		"modulate",
		HIGHLIGHT_COLOR,
		0.35
	)
