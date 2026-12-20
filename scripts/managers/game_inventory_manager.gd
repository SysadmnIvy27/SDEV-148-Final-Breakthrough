class_name GameInventoryManager
extends Node

@export var spawnpath : Node

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	pass

@rpc("any_peer")
func pickup_entity(entity_name : String, target_entity : Node):
	print("Item request recieved")
	var entity : Node
	for child in spawnpath.get_children():
		if child.name == entity_name:
			entity = child
	if entity.is_inside_tree() and entity.is_in_group("items"):
		var item_collected = target_entity.inventory_controller.add_node_item(entity)
		if item_collected:
			entity.queue_free()
			await entity.tree_exited
			print("Item collected and removed")

@rpc("any_peer")
func craft_item(item_name : String, item_data : Dictionary, amount : int, ship_inv : bool, inv_owner : String):
	# find the inventory
	var inventory : InventoryManager
	if !ship_inv:
		var player : Player = ReferenceTracker.reference_reconstructor.get_player(inv_owner)
		inventory = player.inventory_controller
	else:
		inventory = ReferenceTracker.ship_inventory
	# check inventory
	var valid_craft = true
	for item in item_data["required_items"]:
		if (item["amount"] * amount) > inventory.get_total_items(item["item_id"]):
			valid_craft = false
	# add items
	if valid_craft:
		var request_array : Array = item_data["required_items"].duplicate(true)
		for item in request_array:
			item["amount"] = item["amount"] * int(amount)
		inventory.remove_items(request_array)
		inventory.add_data_item(item_name , item_data["item_amount"] * amount)
	# alert inventories of the change
	'''
	if !ship_inv:
		if multiplayer.is_server():
			inventory.inventory_updated()
		else:
			inventory.inventory_updated.rpc()
	else:
		inventory.inventory_updated()
		inventory.inventory_updated.rpc()
	'''
