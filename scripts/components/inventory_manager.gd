class_name InventoryManager
extends Node

@onready var owner_entity = get_parent()
@export var slots = 8
@export var debug = false
@export var inventory = {}

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	# inventory setup
	for slot in slots:
		var slot_id = "slot" + str(slot)
		inventory[slot_id] = {}
		inventory[slot_id]["item"] = ""
		inventory[slot_id]["amount"] = 0
	if debug:
		print(owner_entity.name)
		print(inventory)

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	pass

@rpc("authority","call_remote")
func add_item(item : Node) -> bool:
	if item.resource.item_name in Itemregistry.item_dict: # checks to see if the item exists in the game items dictionary
		var added_item = false
		for slot in inventory:
			if inventory[slot]["item"] == item.resource.item_name and not added_item:
				inventory[slot]["amount"] += item.amount
				added_item = true
				if debug:
					print(inventory)
				return true
		if not added_item:
			for slot in inventory:
				if inventory[slot]["item"] == "":
					inventory[slot]["item"] = item.resource.item_name
					inventory[slot]["amount"] += item.amount
					if debug:
						print(inventory)
					return true
	print("Inventory full")
	if debug:
		print(inventory)
	return false

func get_total_items(item_name : String) -> int:
	var item_amount : int = 0
	for slot in inventory:
		if inventory[slot]["item"] == item_name:
			item_amount += inventory[slot]["amount"]
	return item_amount
		
