extends Control

#spawn_menu section
@onready var item_list: ItemList = $spawn_menu/MarginContainer/VBoxContainer/ScrollContainer/ItemList
@onready var amount_set: SpinBox = $spawn_menu/MarginContainer/VBoxContainer/amount_set
@onready var spawn_menu: Control = $spawn_menu

@export var player : Player

signal spawn_item

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	for item in Itemregistry.item_dict:
		item_list.add_item(item, Itemregistry.item_dict[item]["texture"], true)
	item_list.sort_items_by_text()

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	pass

func close_all():
	for child in get_children():
			child.hide()

func _on_spawn_item_pressed() -> void:
	if item_list.is_anything_selected() == true:
		var item = item_list.get_item_text(item_list.get_selected_items()[0])
		print("Requesting item: " + item)
		spawn_item.emit(player, item, amount_set.value)
