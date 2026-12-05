extends Node

enum StoryPhase {
	AWAKENING,
	FACILITY_EXPLORATION,
	ADMINISTRATIVE_OVERRIDE,
	RESISTANCE,
	RESTORED,
	COMPLETED
}

signal story_phase_changed(phase: StoryPhase)
signal flag_changed(flag: StringName, value: bool)
signal ability_unlocked(ability: StringName)
signal crystal_count_changed(collected: int, total: int)

const TOTAL_CRYSTALS: int = 5

var crystals_collected: int = 0
var story_phase: StoryPhase = StoryPhase.AWAKENING
var world_flags: Dictionary[StringName, bool] = {}
var unlocked_abilities: Dictionary[StringName, bool] = {}

func collect_crystal() -> void:
	crystals_collected += 1
	
	crystal_count_changed.emit(crystals_collected, TOTAL_CRYSTALS)
	
	print("Crystals: ", crystals_collected, "/", TOTAL_CRYSTALS)

func reset_run() -> void:
	crystals_collected = 0
	crystal_count_changed.emit(crystals_collected, TOTAL_CRYSTALS)

func set_story_phase(phase: StoryPhase) -> void:
	if story_phase == phase:
		return
	
	story_phase = phase
	story_phase_changed.emit(phase)

func set_flag(flag: StringName, value: bool = true) -> void:
	if has_flag(flag) == value:
		return
	
	world_flags[flag] = value
	flag_changed.emit(flag, value)

func has_flag(flag: StringName) -> bool:
	return world_flags.get(flag, false)

func unlock_ability(ability: StringName) -> void:
	if has_ability(ability):
		return
	
	unlocked_abilities[ability] = true
	ability_unlocked.emit(ability)

func has_ability(ability: StringName) -> bool:
	return unlocked_abilities.get(ability, false)

func recover_black_box() -> void:
	if has_flag("black_box_recovered"):
		return
	set_flag("black_box_recovered")
	
	unlock_ability("suit_interface")
	unlock_ability("inventory")
	unlock_ability("echo_comms")
	
	set_story_phase(StoryPhase.FACILITY_EXPLORATION)
	
	print("Black box recovered.")
	print("ECHO initiated.")
