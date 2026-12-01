class_name WorldSaveManager
extends Node

@export var save_nodepath : Node

signal loading_complete
signal saving_complete

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	pass

func load_world():
	var data : Dictionary = SaveManager.load_game()
	if data.is_empty(): return
	for item in data["items"]:
		print(item)
		var entity_data = item
		var entity = Itemregistry.item_dict[entity_data["item_id"]]["packed_scene"].instantiate()
		save_nodepath.add_child(entity, true)
		entity.load_entity(entity_data)
	loading_complete.emit()

func save_world():
	print("Saving World")
	var save_data : Dictionary = {}
	save_data["items"] = []
	for child in save_nodepath.get_children():
		if child.is_in_group("persistent") and child.is_in_group("items"):
			save_data["items"].append(child.save_entity())
	SaveManager.save_game(save_data)
	saving_complete.emit()
	print(save_data)
	print("World Saved")
