class_name PlayerHud
extends Control


@onready var owner_player : Player = get_parent()
# escape menu logic
@onready var escape_menu: Control = $escape_menu
@onready var save_button: Button = $escape_menu/VBoxContainer/save_button
# console logic
@onready var console: Control = $Console
#admin menu logic
@onready var admin_menu: Control = $AdminMenu
# spawn_menu logic
@onready var spawn_menu: Control = $AdminMenu/spawn_menu
# inventory logic

#vars
var current_screen : Control

# signals
signal save_game
signal exit_to_main
signal quit_to_desk

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	for child in get_children():
		child.hide()
	if get_multiplayer_authority() == multiplayer.get_unique_id():
		set_process(true)
	else:
		set_process(false)
		hide()
	if !multiplayer.is_server():
		save_button.disabled = true
	admin_menu.player = owner_player

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	if owner_player.server_controlling == true: return
	if Input.is_action_just_pressed("escape"):
		if current_screen:
			owner_player.hud_lock = false
			current_screen.queue_free()
			current_screen = null
		else:
			close_all()
			owner_player.hud_lock = true
			escape_menu.show()
	if Input.is_action_just_pressed("console"):
		close_all()
		owner_player.hud_lock = true
		GameGlobals.mouse_is_controling = false
		console.show()
	if Input.is_action_just_pressed("admin_menu"):
		close_all()
		owner_player.hud_lock = true
		GameGlobals.mouse_is_controling = false
		admin_menu.show()
		spawn_menu.show()
	if Input.is_action_just_pressed("inventory"):
		close_all()
		owner_player.hud_lock = true
		GameGlobals.mouse_is_controling = false
	if GameGlobals.mouse_is_controling:
		close_all()
		owner_player.hud_lock = false
		
func close_all():
	for child in get_children():
		child.hide()
	admin_menu.close_all()
	
func open_screen(screen_scene : PackedScene):
	var screen_node : Control = screen_scene.instantiate()
	GameGlobals.mouse_is_controling = false
	owner_player.hud_lock = true
	current_screen = screen_node
	add_child(screen_node)

func _on_save_button_pressed() -> void:
	save_game.emit()

func _on_mainmenu_button_pressed() -> void:
	exit_to_main.emit()

func _on_quit_button_pressed() -> void:
	quit_to_desk.emit()
