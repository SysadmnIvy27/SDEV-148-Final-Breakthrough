class_name InventoryManager
extends Node

@onready var owner_entity = get_parent()
@export var slots = 8
@export var debug = false
@export var debug_items = false
@export var inventory : Dictionary = {}
var debug_array = [{ "item_id": "iron_ore", "amount": 500 },{ "item_id": "copper_ore", "amount": 500 },{ "item_id": "gold_ore", "amount": 500 }]

signal inv_updated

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
	if debug_items:
		for item in debug_array:
			add_data_item(item["item_id"], item["amount"])

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	pass

@rpc("authority","call_remote")
func add_node_item(item : Node) -> bool:
	if item.resource.item_name in Itemregistry.item_dict: # checks to see if the item exists in the game items dictionary
		var added_item = false
		for slot in inventory:
			if inventory[slot]["item"] == item.resource.item_name and not added_item:
				inventory[slot]["amount"] += item.amount
				added_item = true
				if debug:
					print(inventory)
				update()
				return true
		if not added_item:
			for slot in inventory:
				if inventory[slot]["item"] == "":
					inventory[slot]["item"] = item.resource.item_name
					inventory[slot]["amount"] += item.amount
					if debug:
						print(inventory)
					update()
					return true
	print("Inventory full")
	if debug:
		print(inventory)
	update()
	return false
	
func add_data_item(item_id : String, item_amount : int):
	if item_id in Itemregistry.item_dict: # checks to see if the item exists in the game items dictionary
		var added_item = false
		for slot in inventory:
			if inventory[slot]["item"] == item_id and not added_item:
				inventory[slot]["amount"] += item_amount
				added_item = true
				if debug:
					print(inventory)
				update()
				return true
		if not added_item:
			for slot in inventory:
				if inventory[slot]["item"] == "":
					inventory[slot]["item"] = item_id
					inventory[slot]["amount"] += item_amount
					if debug:
						print(inventory)
					update()
					return true
	print("Inventory full")
	if debug:
		print(inventory)
	update()
	return false
	
func remove_items(items : Array):
	for item in items:
		var requested_num : int = item["amount"]
		for slot in inventory:
			if requested_num != 0:
				if inventory[slot]["item"] == item["item_id"] and (inventory[slot]["amount"] - requested_num) > 0:
					inventory[slot]["amount"] -= requested_num
					requested_num = 0
				elif inventory[slot]["item"] == item["item_id"] and (inventory[slot]["amount"] - requested_num) <= 0:
					requested_num = absi(inventory[slot]["amount"] - requested_num)
					inventory[slot]["item"] = ""
					inventory[slot]["amount"] = 0
	update()

func get_total_items(item_name : String) -> int:
	var item_amount : int = 0
	for slot in inventory:
		if inventory[slot]["item"] == item_name:
			item_amount += inventory[slot]["amount"]
	return item_amount
		
@rpc("any_peer")
func inventory_updated():
	inv_updated.emit()

func update():
	inventory_updated()
	if multiplayer.multiplayer_peer.get_connection_status() == MultiplayerPeer.CONNECTION_CONNECTED:
		inventory_updated.rpc()
