extends Node

var recipe_registry : Array = []
const recipe_path = "res://resources/recipes/"

func _ready() -> void:
	for file in ResourceLoader.list_directory(recipe_path):
		if file.ends_with(".tres"):
			var resource : Recipe = load(recipe_path + file)
			var crafting_dict = {"result_items" : resource.result_items, "crafting_items" : resource.crafting_items}
			recipe_registry.append(crafting_dict)
	print("Resource Registry")
	print(recipe_registry)
