extends Node

#region /// constants, variables and exports etc etc 

var time_left := 0.0
var penalty_tween: Tween
var exit_open := false
var finished := false
var run_time := 0.0
var exit_zone: Area3D
var exit_sign: Label3D

const CENTRAL_CONTROL = preload("res://scenes/sectors/central_control/central_control.tscn")
const RECOVERY_CHAMBER = preload("res://scenes/sectors/recovery/recovery_chamber.tscn")
const RUN_SECONDS := 180.0
const FALL_PENALTY := 5.0

@onready var hud: Label = $Game/GameUI/RunHUD
@onready var penalty_label: Label = $Game/GameUI/PenaltyLabel
@onready var camera: Camera3D = $Game/Player/Camera3D
#endregion
func _ready() -> void:
	penalty_label.modulate.a = 0.0
	$Game/Player.fell.connect(_on_player_fell)
	
	SceneManager.setup(
		$Game/World,
		$Game/Player,
		$TransitionUI/FadeRect
	)
	
	GameState.reset_run()
	
	hud.text = "Find the terminal at the end of the corridor"
	
	await SceneManager.change_sector(RECOVERY_CHAMBER)
	
	var terminal := SceneManager.active_sector.get_node(
		"InteractiveObjects/StartTerminal/Interactable"
	) as Interactable
	
	await terminal.interacted
	
	terminal.enabled = false
	hud.text = " "
	
	await SceneManager.change_sector(CENTRAL_CONTROL)
	
	var arena := SceneManager.active_sector
	
	exit_zone = arena.get_node("ExitZone")
	
	exit_sign = arena.get_node(
		"Decorations/ExitStation/Label3D6"
	)
	
	exit_zone.monitoring = false
	
	exit_zone.get_node("ExitPad/Effects").set_active(false)
		
	GameState.crystal_count_changed.connect(
		_on_cores_changed
	)
	time_left = RUN_SECONDS
	
	penalty_label.modulate.a = 0.0

func _process(delta: float) -> void:
	if finished or time_left <= 0.0:
		return

	run_time += delta
	time_left = maxf(0.0, time_left - delta)

	if time_left <= 0.0:
		end_run()
		return

	var arena := SceneManager.active_sector as MeltdownArena

	if arena:
		arena.update_alarm(delta, GameState.crystals_collected, time_left)

	update_warning()

	var seconds := ceili(time_left)

	var clock := "%02d:%02d" % [
		floori(seconds / 60.0),
		seconds % 60
	]

	if not exit_open:
		hud.text = clock + "    CORES %d/%d" % [
			GameState.crystals_collected,
			GameState.TOTAL_CRYSTALS
		]
		return

	if not exit_zone.overlaps_body($Game/Player):
		hud.text = clock + "    ESCAPE TO THE GREEN PLATFORM"
		return

	hud.text = clock + "    [E] INITIATE EXTRACTION"

	if Input.is_action_just_pressed("interact"):
		extract_player()

func end_run() -> void:
	if finished:
		return
	finished = true
	
	camera.v_offset = 0.0
	hud.add_theme_color_override(
		"font_color",
		Color("#ff5353")
	)
	
	hud.text = "CONTAINMENT FAILED"
	
	$Game/Player.set_physics_process(false)
	$Game/Player.set_process_unhandled_input(false)
	
	await get_tree().create_timer(1.5).timeout
	
	get_tree().reload_current_scene()

func _on_player_fell() -> void:
	if finished:
		return
	var spawn := SceneManager.active_sector.get_node(
		"SpawnPoints/DefaultSpawn"
	) as Marker3D
	
	$Game/Player.spawn_at(spawn.global_transform)
	
	if time_left <= 0.0:
		return
		
	time_left = maxf(0.0, time_left - FALL_PENALTY)
	
	if time_left <= 0.0:
		end_run()
		return
	
	show_penalty()

func show_penalty() -> void:
	if penalty_tween and penalty_tween.is_valid():
		penalty_tween.kill()

	penalty_label.modulate.a = 1.0

	penalty_tween = create_tween()

	penalty_tween.tween_interval(0.4)

	penalty_tween.tween_property(
		penalty_label,
		"modulate:a",
		0.0,
		0.8
	).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)

func update_warning() -> void:
	var color := Color("#e4f6ff")
	
	if time_left <= 30.0:
		color = Color("#ff5353")
	elif time_left <= 60.0:
		color = Color("#ffbe55")
	
	camera.v_offset = 0.0
	
	if time_left <= 10.0:
		var pulse := 0.5 + 0.5 * cos(time_left * TAU)
		
		color = color.lerp(
			Color("#ffb0a0"),
			pulse
		)
		
		var kick := maxf(
			0.0,
			1.0 - fposmod(-time_left, 1.0) * 5.0
		)
		
		camera.v_offset = sin(time_left * 50.0) * kick * 0.012
	
	hud.add_theme_color_override("font_color", color)

func _on_cores_changed(count: int, total: int) -> void:
	if count < total or exit_open or finished:
		return
	if time_left <= 0.0:
		return
	
	exit_open = true
	
	time_left = minf(time_left, 30.0)
	
	exit_sign.text = "EXTRACT HERE"
	exit_sign.modulate = Color("#63FFAD")
	
	exit_zone.get_node("ExitPad/Effects").set_active(true)
	
	exit_zone.set_deferred("monitoring", true)


func extract_player() -> void:
	if finished or not exit_open or time_left <= 0.0:
		return
	
	finished = true
	
	$Game/Player.set_physics_process(false)
	$Game/Player.set_process_unhandled_input(false)
	
	camera.v_offset = 0.0
	
	penalty_label.hide()
	
	hud.add_theme_color_override(
		"font_color",
		Color("#63FFAD")
	)
	
	hud.text = "EXTRACTION INITIATED"
	
	var burst := exit_zone.get_node(
		"ExitPad/Effects/ArrivalBurst"
	) as GPUParticles3D
	
	burst.restart()
	
	await get_tree().create_timer(0.65).timeout
	
	hud.text = "EXTRACTION SUCCESSFUL"
	
	await get_tree().create_timer(0.8).timeout
	
	hud.text = "EXTRACTION SUCCESSFUL     %.2f s       [R] Retry" % run_time
	
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	
func _unhandled_key_input(event: InputEvent) -> void:
	if not finished:
		return

	if event is InputEventKey:
		if event.pressed and not event.echo:
			if event.physical_keycode == KEY_R:
				get_tree().reload_current_scene()
