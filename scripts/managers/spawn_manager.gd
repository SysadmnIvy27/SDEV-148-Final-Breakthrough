class_name WorldSpawnManager
extends Node

@export var spawn_node : Node3D

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	pass

func admin_request_spawn(player : Player, item_id : String, item_amount : int):
	print("Request for spawn recieved")
	if player.name.to_int() != 1: return
	var item : Node3D = Itemregistry.item_dict[item_id]["packed_scene"].instantiate()
	item.amount = item_amount
	spawn_node.add_child(item, true)
	item.global_position = player.item_spawn.global_position
