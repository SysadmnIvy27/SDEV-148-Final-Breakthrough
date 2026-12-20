class_name  UIConsole
extends StaticBody3D

@export var controlling_player : Player
@export var ui : PackedScene
@export var ui_shown : bool = false
@export var helper_text : String

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

@rpc("any_peer")
func interact(entity_name : String):
	var entity : Player = ReferenceTracker.reference_reconstructor.get_player(entity_name)
	entity.hud.open_screen(ui)
	'''
	if multiplayer.is_server():
		controlling_player = entity
		entity.server_controlling = true
		entity.lock_movement = true
	else:
		controlling_player = entity
	'''

@rpc("any_peer")
func release():
	pass
	'''
	# server side value setting
	controlling_player.server_controlling = false
	controlling_player.lock_movement = false
	'''
