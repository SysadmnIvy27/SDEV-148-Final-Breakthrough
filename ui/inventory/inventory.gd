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
	for inv_slot in inventory_manager.inventory:
		var slot = slot_scene.instantiate()
		inventory_area.add_child(slot)
		
