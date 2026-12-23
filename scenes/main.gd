extends Node

const CENTRAL_CONTROL = preload(
    "res://scenes/sectors/central_control/central_control.tscn"
)

const RECOVERY_CHAMBER = preload(
    "res://scenes/sectors/recovery/recovery_chamber.tscn"
)

const RUN_SECONDS := 180.0
const FALL_PENALTY := 5.0

@onready var hud: Label = $Game/GameUI/RunHUD

var time_left := 0.0
var penalty_notice := 0.0

func _ready() -> void:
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
	
	time_left = RUN_SECONDS

func _process(delta: float) -> void:
	if time_left <= 0.0:
		return
	
	time_left = maxf(0.0, time_left - delta)
	
	var seconds := ceili(time_left)
	
	hud.text = "%02d:%02d    CORES %d/%d" % [
		floori(seconds / 60.0),
		seconds % 60,
		GameState.crystals_collected,
		GameState.TOTAL_CRYSTALS
	]
	
	if penalty_notice > 0.0:
		penalty_notice -= delta
		hud.text += "    -5s"
	
	if time_left <= 0.0:
		end_run()

func end_run() -> void:
	hud.text = "CONTAINMENT FAILED"
	
	$Game/Player.set_physics_process(false)
	$Game/Player.set_process_unhandled_input(false)
	
	await get_tree().create_timer(1.5).timeout
	
	get_tree().reload_current_scene()

func _on_player_fell() -> void:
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
	
	penalty_notice = 1.0
