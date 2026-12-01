extends Node

@export var mainmenu : PackedScene


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	swap_to_main()


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	pass
	
func swap_to_main():
	change_scene_to_packed(mainmenu)

func new_game(packscene : PackedScene):
	call_deferred("change_scene_to_packed",packscene)
	
func quit_game():
	get_tree().quit(0)

func change_scene_to_packed(packscene : PackedScene):
	var node : Node = packscene.instantiate()
	for child in get_children():
		child.queue_free()
	add_child(node)
	if node.has_signal(&"start_game"):
		node.start_game.connect(new_game)
	if node.has_signal(&"return_to_menu"):
		node.return_to_menu.connect(swap_to_main)
	if node.has_signal(&"quit"):
		node.quit.connect(quit_game)
