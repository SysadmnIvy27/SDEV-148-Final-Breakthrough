class_name SaveGameEntry
extends HBoxContainer

@onready var save_name : Label = $save_name
@onready var load_button : Button = $load_button

@export var game_name : String
@export var world : String
@export var online : String
@export var save_location : String
@export var data : Dictionary

signal load_game
signal remove_game

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	save_name.text = game_name

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func _on_load_button_pressed() -> void:
	load_game.emit(data)

func _on_delete_button_pressed() -> void:
	remove_game.emit(data)
