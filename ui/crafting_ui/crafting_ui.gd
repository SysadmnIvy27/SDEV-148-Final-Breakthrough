extends Control

@onready var owner_hud : PlayerHud = get_parent()

@onready var option_button: OptionButton = $HBoxContainer/Inventory_Area/VBoxContainer/OptionButton
@onready var inventory: ItemInventory = $HBoxContainer/Inventory_Area/VBoxContainer/Inventory

@onready var item_texture: TextureRect = $HBoxContainer/Crafting_Area/CenterContainer/VBoxContainer/Item_texture
@onready var item_amount: Label = $HBoxContainer/Crafting_Area/CenterContainer/VBoxContainer/Item_texture/Item_amount
@onready var recieved_items: HFlowContainer = $HBoxContainer/Crafting_Area/CenterContainer/VBoxContainer/Recieved_Items
@onready var required_items: HFlowContainer = $HBoxContainer/Crafting_Area/CenterContainer/VBoxContainer/Required_Items
@onready var spin_box: SpinBox = $HBoxContainer/Crafting_Area/CenterContainer/VBoxContainer/SpinBox
@onready var craft_button: Button = $HBoxContainer/Crafting_Area/CenterContainer/VBoxContainer/Craft_button

@onready var recipes: HFlowContainer = $HBoxContainer/MarginContainer/VBoxContainer/ScrollContainer/recipes

@export var recipe_slot_scene : PackedScene
@export var material_slot_scene : PackedScene

var selected_recipe : RecipeSlot
var selected_recipe_data : Dictionary
var valid_craft : bool
var ship_inv : bool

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
			recipe_slot.data = recipe
			recipes.add_child(recipe_slot)
			recipe_slot.show_recipe.connect(choose_recipe)
			print("Added Recipe: " + str(recipe) + " for " + item)

func choose_recipe(recipe_slot : RecipeSlot):
	# set main item amount and texture
	item_texture.texture = Itemregistry.item_dict[recipe_slot.item]["texture"]
	item_amount.text = str(recipe_slot.amount)
	# add new entries
	add_entries(recipe_slot)
	selected_recipe = recipe_slot
	selected_recipe_data = selected_recipe.data
	prevalidate_craft(int(spin_box.value))

func add_entries(recipe_slot : RecipeSlot):
	# remove old entries
	for child in required_items.get_children():
		child.queue_free()
	# add new entries
	for item in recipe_slot.materials:
		var material_slot : MaterialSlot = material_slot_scene.instantiate()
		material_slot.item = item["item_id"]
		material_slot.base_amount = item["amount"]
		material_slot.requested_amount = int(spin_box.value)
		if inventory.inventory_manager:
			material_slot.inv_amount = inventory.inventory_manager.get_total_items(item["item_id"])
		required_items.add_child(material_slot)


func _on_spin_box_value_changed(value: float) -> void:
	prevalidate_craft(int(value))

@rpc("any_peer")
func prevalidate_craft(multiplier : int):
	if selected_recipe and inventory.inventory_manager != null:
		add_entries(selected_recipe)
		valid_craft = true
		for item in selected_recipe.materials:
			if (item["amount"] * multiplier) > inventory.inventory_manager.get_total_items(item["item_id"]):
				valid_craft = false
	if valid_craft:
		craft_button.disabled = false
	else:
		craft_button.disabled = true

func _on_craft_button_pressed() -> void:
	prevalidate_craft(int(spin_box.value))
	if !valid_craft: return
	print("Requesting Craft")
	var inv_owner
	if ship_inv:
		inv_owner = "Ship"
	else:
		inv_owner = owner_hud.owner_player.name
	if multiplayer.get_unique_id() == 1:
		owner_hud.owner_player.inventory_manager.craft_item(selected_recipe.item, selected_recipe_data, int(spin_box.value),ship_inv,inv_owner)
	else:
		owner_hud.owner_player.inventory_manager.craft_item.rpc_id(1,selected_recipe.item, selected_recipe_data, int(spin_box.value),ship_inv,inv_owner)

func _on_option_button_item_selected(index: int) -> void:
	if option_button.get_item_text(index) == "Ship Inventory":
		inventory.inventory_manager = ReferenceTracker.ship_inventory
		ship_inv = true
	elif option_button.get_item_text(index) == "Player Inventory":
		inventory.inventory_manager = owner_hud.owner_player.inventory_controller
		ship_inv = false
	inventory.reset()
