class_name ItemInventory
extends Control

@onready var inventory_area: HFlowContainer = $ScrollContainer/HFlowContainer
@export var inventory_manager : InventoryManager
@export var slot_scene : PackedScene


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	reset()


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	pass

func reset():
	for child in inventory_area.get_children():
		child.queue_free()
	for inv_slot in inventory_manager.inventory:
		var slot : ItemSlot = slot_scene.instantiate()
		slot.item = inventory_manager.inventory[inv_slot]["item"]
		slot.amount = inventory_manager.inventory[inv_slot]["amount"]
		inventory_area.add_child(slot)
		
