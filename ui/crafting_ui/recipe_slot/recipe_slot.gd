class_name RecipeSlot
extends Button

@onready var recipe_slot: Button = $"."
@onready var amount_label: Label = $amount_label
#
@export var item : String
@export var amount : int
@export var byproducts : Array
@export var materials : Array
@export var data : Dictionary

signal show_recipe

func _ready() -> void:
	refresh()

func refresh():
	recipe_slot.icon = Itemregistry.item_dict[item]["texture"]
	amount_label.text = str(amount)

func _on_pressed() -> void:
	show_recipe.emit(self)
