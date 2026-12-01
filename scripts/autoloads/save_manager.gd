extends Node

@export var current_save_data : Dictionary = {}

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	pass

func save_game(data : Dictionary):
	var json = JSON.stringify(data,"\t")
	var file = FileAccess.open(current_save_data["dir_path"] + "/" + "save.json", FileAccess.WRITE)
	file.store_string(json)
	file.close()

func load_game() -> Dictionary:
	var saves = []
	for file in DirAccess.get_files_at(current_save_data["dir_path"]):
		if file.ends_with(".json"):
			saves.append(file)
	if saves.is_empty(): return {}
	var save = FileAccess.open(current_save_data["dir_path"] + "/" + saves[0], FileAccess.READ)
	var content = save.get_as_text()
	save.close()
	var json = JSON.new()
	json.parse(content)
	var data = json.data as Dictionary
	print(data)
	return data
