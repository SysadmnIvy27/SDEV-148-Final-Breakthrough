class_name WeaponConsole
extends StaticBody3D


@export var commanded_weapon : BaseControlableWeapon
@export var controlling_player : Player
@export var locked : bool = false
@export var helper_text : String
var camera : Camera3D

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	helper_text = "Control: " + commanded_weapon.weapon_name
	commanded_weapon.Console = self
	camera = commanded_weapon.camera


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	if locked and controlling_player.is_inside_tree():
		helper_text = "Controlled by: " + controlling_player.name
	else:
		helper_text = "Control: " + commanded_weapon.weapon_name

@rpc("any_peer")
func interact(entity_name : String):
	var entity = ReferenceTracker.reference_reconstructor.get_player(entity_name)
	if multiplayer.is_server():
		controlling_player = entity
		commanded_weapon.activate(entity.name)
		if entity.player_id == 1:
			entity.player_input.swap_camera(name, "Console")
		else:
			entity.player_input.swap_camera.rpc_id(entity.player_id, name, "Console")
			commanded_weapon.activate.rpc_id(entity.player_id, entity.name)
		entity.server_controlling = true
		entity.lock_movement = true
	else:
		controlling_player = entity

@rpc("any_peer")
func release():
	# reseting players local camera
	if controlling_player.player_id == 1:
		controlling_player.player_input.reset_camera()
	else:
		controlling_player.player_input.reset_camera.rpc_id(controlling_player.player_id)
	# server side value setting
	controlling_player.server_controlling = false
	controlling_player.lock_movement = false
	locked = false
