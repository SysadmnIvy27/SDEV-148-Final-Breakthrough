extends Node

var recipe_registry : Dictionary = {}
const recipe_path = "res://resources/recipes/"

func _ready() -> void:
	for file in ResourceLoader.list_directory(recipe_path):
		if file.ends_with(".tres"):
			var resource : Recipe = load(recipe_path + file)
			if (resource.produced_item not in recipe_registry):
				recipe_registry[resource.produced_item] = []
			var recipe = {"item_amount" : resource.produced_quantity, "byproducts" : resource.byproducts, "required_items": resource.required_items}
			recipe_registry[resource.produced_item].append(recipe)
	print("Resource Registry")
	print(recipe_registry)
