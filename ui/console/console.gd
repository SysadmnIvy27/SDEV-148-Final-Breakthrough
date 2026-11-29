extends Control
"""
@onready var code_edit: CodeEdit = $MarginContainer/HBoxContainer/CodeEdit

var prefixes : PackedStringArray = ["."]

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	code_edit.code_completion_enabled = true
	code_edit.code_completion_prefixes = prefixes
	code_edit.code_completion_requested.connect(code_completion_request)

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func code_completion_request():
	code_edit.code_completion_options.clear()
	code_edit.add_code_completion_option(CodeEdit.KIND_FUNCTION, "/spawn (item_id)", "/spawn")
	code_edit.update_code_completion_options(true)

func _on_send_button_pressed() -> void:
	pass # Replace with function body.
"""
