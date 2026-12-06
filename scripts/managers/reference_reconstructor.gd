class_name WorldReferenceReconstructor
extends Node

@export var spawning_path : Node
@export var interactables_path : Node
@export var root : Node

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	pass

func request_reference(Name : String, type : String) -> Node:
	if type == "Console":
		return get_console(Name)
	return null


func get_player(Name : String) -> Node3D:
	for child in spawning_path.get_children():
		if child.name == Name:
			return child
	return null

func get_console(Name : String) -> Node3D:
	for child in interactables_path.get_children():
		if child.name == Name:
			return child
	return null
