class_name ItemSlot
extends Button

@onready var item_slot: ItemSlot = $"."
@onready var amount_label: Label = $amount_label

@export var item : String
@export var amount : int

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	refresh()


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	pass

func refresh():
	if item:
		item_slot.icon = Itemregistry.item_dict[item]["texture"]
		amount_label.text = str(amount)
	else:
		item_slot.icon = null
		amount_label.hide()
