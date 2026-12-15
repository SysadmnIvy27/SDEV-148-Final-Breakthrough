class_name RecipeSlot
extends Button

@onready var recipe_slot: Button = $"."
@onready var amount_label: Label = $amount_label
#
@export var item : String
@export var amount : int
@export var byproducts : Array
@export var materials : Array

signal show_recipe

func _ready() -> void:
	pass

func refresh():
	recipe_slot.icon = Itemregistry.item_dict[item]["texture"]
	amount_label.text = str(amount_label)

func _on_pressed() -> void:
	show_recipe.emit(self)
