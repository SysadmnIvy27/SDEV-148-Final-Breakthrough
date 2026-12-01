extends Control

var gamepath : String
const saves_path = "user://games"
const game_types = {"debug" : {"path" : "res://levels/testing_level/testing_lvl.tscn"}}

# menu ui elements
@onready var menu = $menu
@onready var loading = $loading
@onready var loading_bar: ProgressBar = $loading/VBoxContainer/Loading_Bar
@onready var timer_load: Timer = $Timer_Load
# multiplayer ui elements
@onready var servers: Control = $servers
@onready var serverlist: VBoxContainer = $servers/servers/Server_list/ScrollContainer/serverlist
# game ui elements
@onready var games: Control = $games
@onready var gamelist: VBoxContainer = $games/games/game_list/ScrollContainer/gamelist
# game creation elements
@onready var world_creation: CenterContainer = $world_creation
@onready var save_name: LineEdit = $world_creation/VBoxContainer/HBoxContainer/save_name
@onready var world_type: OptionButton = $world_creation/VBoxContainer/HBoxContainer/world_type
@onready var online_type: OptionButton = $world_creation/VBoxContainer/HBoxContainer/online_type
@onready var delete_world_confirm: ConfirmationDialog = $Delete_World_Dialogue


# exported vars
@export var entry_scene : PackedScene
@export var game_entry_scene : PackedScene

signal start_game
signal quit

var peer : MultiplayerPeer =  OfflineMultiplayerPeer.new()
var listen_peer = PacketPeerUDP.new()
var ip_address = "127.0.0.1"
var game_port : int = 42069
var listen_port : int = 6981
var max_clients : int = 4

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	listen_peer.bind(listen_port) # sets up port to recieve server pings
	# ensures the main menu is the only control showing regardless of which one is active in the editor
	for child in get_children():
		if child.is_class("Control"):
			child.hide()
	menu.show()
	# add entries to world creation pane
	for item in game_types:
		world_type.add_item(item)
	# creates save dir if not created or accidently deleted
	if not DirAccess.dir_exists_absolute(saves_path):
		DirAccess.make_dir_absolute(saves_path)

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	if loading.visible:
		var progress : Array = []
		var status = ResourceLoader.load_threaded_get_status(gamepath ,progress)
		if status == ResourceLoader.THREAD_LOAD_IN_PROGRESS:
			loading_bar.value = progress[0] * 100
		elif status == ResourceLoader.THREAD_LOAD_LOADED:
			loading_bar.value = 100.0
			set_process(false)
			timer_load.start()
		elif status == ResourceLoader.THREAD_LOAD_FAILED:
			print("An error occured")
			loading.hide()
			menu.show()
			listen_peer.close()
	else:
		if listen_peer.get_available_packet_count() > 0:
			var data = listen_peer.get_packet()
			var parsed_string = data.get_string_from_utf8()
			var dict = JSON.parse_string(parsed_string)
			dict["ip"] = listen_peer.get_packet_ip()
			print(dict)
			var added_server = false
			for child in serverlist.get_children():
				if child.ip == dict["ip"]:
					child.update_info(dict)
					added_server = true
			if !added_server:
				add_entry(dict)

func _on_load_game_pressed() -> void:
	menu.hide()
	games.show()
	get_games()

func _on_connect_pressed() -> void:
	menu.hide()
	servers.show()

func _on_timer_load_timeout() -> void:
	multiplayer.multiplayer_peer = peer
	emit_signal("start_game",ResourceLoader.load_threaded_get(gamepath))
	
func create_game():
	# load values from creation screen
	var world_name : String = save_name.text
	var online : String = online_type.get_item_text(online_type.get_selected_id())
	var world : String = world_type.get_item_text(world_type.get_selected_id())
	# check if world name is blank
	if world_name.strip_edges() == "":
		world_name = "New_World"
	# check online mode
	if online == "Online":
		peer = ENetMultiplayerPeer.new()
		peer.create_server(game_port, max_clients)
	# create save file
	var game_config = ConfigFile.new()
	game_config.set_value("game_info","world_name", world_name)
	game_config.set_value("game_info","world_type", world)
	game_config.set_value("game_info","online_type", online)
	DirAccess.make_dir_absolute(saves_path + "/" + world_name)
	game_config.save(saves_path + "/" + world_name + "/" + "game_info.cfg")
	# create list for save manager
	var info_dict = {}
	info_dict["save_name"] = world_name
	info_dict["world_type"] = world
	info_dict["online_mode"] = online
	info_dict["dir_path"] = saves_path + "/" + world_name
	SaveManager.current_save_data = info_dict
	# load created game
	world_creation.hide()
	loading.show()
	gamepath = game_types[world]["path"]
	ResourceLoader.load_threaded_request(gamepath,"",true)
	print("Creating world: " + world_name)
	
func get_games():
	for child in gamelist.get_children():
		child.queue_free()
	for dir in DirAccess.get_directories_at(saves_path):
		var config_file = ConfigFile.new()
		config_file.load(saves_path + "/" + dir + "/" + "game_info.cfg")
		var info_dict = {}
		info_dict["save_name"] = config_file.get_value("game_info","world_name")
		info_dict["world_type"] = config_file.get_value("game_info","world_type")
		info_dict["online_mode"] = config_file.get_value("game_info","online_type")
		info_dict["dir_path"] = saves_path + "/" + dir
		print(info_dict)
		var entry : SaveGameEntry = game_entry_scene.instantiate()
		entry.game_name = info_dict["save_name"]
		entry.world = info_dict["world_type"]
		entry.online = info_dict["online_mode"]
		entry.data = info_dict
		entry.load_game.connect(load_game)
		entry.remove_game.connect(delete_game)
		gamelist.add_child(entry)

func add_entry(data): # data = game_info = {"GameType" : game_type, "max_players" : max_players, "current_players" : num_players, "ip" : ip_address}
	var entry = entry_scene.instantiate()
	entry.ip = data["ip"]
	entry.game_type = data["GameType"]
	entry.num_players = data["current_players"]
	entry.max_players = data["max_players"]
	entry.join_game.connect(join_game)
	serverlist.add_child(entry)

func join_game(ip : String, gametype : String):
	peer = ENetMultiplayerPeer.new()
	peer.create_client(ip, game_port)
	menu.hide()
	servers.hide()
	loading.show()
	gamepath = game_types[gametype]["path"]
	ResourceLoader.load_threaded_request(gamepath,"",true)

func load_game(data : Dictionary):
	SaveManager.current_save_data = data
	if data["online_mode"] == "Online":
		peer = ENetMultiplayerPeer.new()
		peer.create_server(game_port,max_clients)
	games.hide()
	loading.show()
	gamepath = game_types[data["world_type"]]["path"]
	ResourceLoader.load_threaded_request(gamepath,"",true)

func delete_game(data : Dictionary):
	delete_world_confirm.dialog_text = "Are you sure you want to delete " + data["save_name"]
	var delete_call : Callable = Callable(self,"_on_delete_world_dialogue_confirmed")
	if delete_world_confirm.is_connected("confirmed", delete_call):
		delete_world_confirm.confirmed.disconnect(delete_call)
	delete_world_confirm.confirmed.connect(delete_call.bind(data))
	delete_world_confirm.show()
	

func _on_server_back_button_pressed() -> void:
	servers.hide()
	menu.show()

func _on_games_back_button_pressed() -> void:
	games.hide()
	menu.show()

func _on_create_game_cancel_pressed() -> void:
	world_creation.hide()
	games.show()

func _on_new_game_pressed() -> void:
	games.hide()
	world_creation.show()

func _on_create_game_pressed() -> void:
	create_game()

func _on_exit_button_pressed() -> void:
	quit.emit()

func _on_delete_world_dialogue_confirmed(data : Dictionary) -> void:
	OS.move_to_trash(ProjectSettings.globalize_path(data["dir_path"]))
	get_games()
