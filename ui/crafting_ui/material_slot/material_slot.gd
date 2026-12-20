class_name MaterialSlot
extends ColorRect

@onready var texture: TextureRect = $texture
@onready var amount_label: Label = $amount_label

@export var item : String
@export var base_amount : int
@export var requested_amount : int = 1
@export var inv_amount : int = 0

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	refresh()


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	pass

func refresh():
	amount_label.remove_theme_color_override("font_color")
	if (inv_amount >= (base_amount * requested_amount)):
		amount_label.add_theme_color_override("font_color", Color(0.0, 1.0, 0.0, 1.0))
	else:
		amount_label.add_theme_color_override("font_color", Color(1.0, 0.0, 0.0, 1.0))
	amount_label.text = str(inv_amount) + "/" + str(base_amount * requested_amount)
	texture.texture = Itemregistry.item_dict[item]["texture"]
