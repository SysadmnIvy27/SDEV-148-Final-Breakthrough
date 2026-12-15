extends Control

@onready var recipes: HFlowContainer = $HBoxContainer/MarginContainer/ScrollContainer/recipes
@onready var recieved_items: HFlowContainer = $HBoxContainer/Crafting_Area/CenterContainer/VBoxContainer/Recieved_Items
@onready var required_items: HFlowContainer = $HBoxContainer/Crafting_Area/CenterContainer/VBoxContainer/Required_Items

@export var recipe_slot_scene : PackedScene

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	add_recipes()


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	pass

func add_recipes():
	for item in Reciperegistry.recipe_registry:
		for recipe in Reciperegistry.recipe_registry[item]:
			var recipe_slot : RecipeSlot = recipe_slot_scene.instantiate()
			recipe_slot.item = item
			var property_dict : Dictionary = Reciperegistry.recipe_registry[item][recipe]
			recipe_slot.amount = property_dict["item_amount"]
			recipe_slot.byproducts = Reciperegistry.recipe_registry[item][recipe]["byproducts"]
			recipe_slot.materials = Reciperegistry.recipe_registry[item][recipe]["required_items"]
			recipes.add_child(recipe_slot)
