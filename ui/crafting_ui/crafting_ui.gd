extends Control

@onready var inventory: ItemInventory = $HBoxContainer/Inventory_Area/VBoxContainer/Inventory

@onready var item_texture: TextureRect = $HBoxContainer/Crafting_Area/CenterContainer/VBoxContainer/Item_texture
@onready var item_amount: Label = $HBoxContainer/Crafting_Area/CenterContainer/VBoxContainer/Item_texture/Item_amount
@onready var recieved_items: HFlowContainer = $HBoxContainer/Crafting_Area/CenterContainer/VBoxContainer/Recieved_Items
@onready var required_items: HFlowContainer = $HBoxContainer/Crafting_Area/CenterContainer/VBoxContainer/Required_Items

@onready var recipes: HFlowContainer = $HBoxContainer/MarginContainer/ScrollContainer/recipes

@export var recipe_slot_scene : PackedScene
@export var material_slot_scene : PackedScene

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
			recipe_slot.amount = recipe["item_amount"]
			recipe_slot.byproducts = recipe["byproducts"]
			recipe_slot.materials = recipe["required_items"]
			recipes.add_child(recipe_slot)
			recipe_slot.show_recipe.connect(choose_recipe)

func choose_recipe(recipe_slot : RecipeSlot):
	item_texture.texture = Itemregistry.item_dict[recipe_slot.item]["texture"]
	item_amount.text = str(recipe_slot.amount)
	for item in recipe_slot.materials:
		var material_slot : MaterialSlot = material_slot_scene.instantiate()
		material_slot.item = recipe_slot.item
		material_slot.base_amount = recipe_slot.amount
		material_slot.inv_amount = inventory.inventory_manager.get_total_items(recipe_slot.item)
		required_items.add_child(material_slot)
