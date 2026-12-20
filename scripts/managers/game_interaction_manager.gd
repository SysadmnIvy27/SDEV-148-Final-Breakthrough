class_name GameInteractionManager
extends Node

@export var players_path : Node
@export var interactables_path : Node

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	pass

@rpc("any_peer")
func request_interaction(player_id : String, entity_name : String):
	var entity
	for node in interactables_path.get_children():
		if node.name == entity_name:
			entity = node
	if entity.is_in_group(&"consoles"):
		if entity is WeaponConsole and !entity.locked:
			entity = entity as WeaponConsole
			entity.locked = true
			print(player_id + " attempting to access: " + entity_name)
			entity.interact(ReferenceTracker.reference_reconstructor.get_player(player_id).name)
			if int(ReferenceTracker.reference_reconstructor.get_player(player_id).name) != 1:
				entity.interact.rpc_id(int(ReferenceTracker.reference_reconstructor.get_player(player_id).name), player_id)
		elif entity is UIConsole:
			entity = entity as UIConsole
			print(player_id + " attempting to access: " + entity_name)
			if int(ReferenceTracker.reference_reconstructor.get_player(player_id).name) == 1:
				entity.interact(ReferenceTracker.reference_reconstructor.get_player(player_id).name)
			else:
				entity.interact.rpc_id(int(ReferenceTracker.reference_reconstructor.get_player(player_id).name), player_id)
