extends Node3D

const Player_scene : PackedScene = preload("res://player/player.tscn")
const items : Array = ["debug_item", "debug_item", "debug_item"]
var game_info : Dictionary
var broadcast_peer : PacketPeerUDP = PacketPeerUDP.new()
var send_port : int = 6981
var max_players : int = 5
var num_players : int

@onready var spawned_nodes: Node3D = $Spawned_Nodes
@onready var player_spawn: Marker3D = $Player_spawn
@onready var inventory_manager: Node = $Game_Managers/inventory_manager
@onready var item_spawner: MultiplayerSpawner = $MultiplayerSpawnerItems
@onready var world_save_manager: WorldSaveManager = $Game_Managers/world_save_manager
@export var game_type : String
@onready var multiplayer_spawner_players: MultiplayerSpawner = $MultiplayerSpawnerPlayers
@onready var world_spawn_manager: WorldSpawnManager = $Game_Managers/world_spawn_manager
@onready var game_interaction_manager: GameInteractionManager = $Game_Managers/game_interaction_manager
@onready var reference_reconstructor: WorldReferenceReconstructor = $Game_Managers/reference_reconstructor
@onready var ship_inv: InventoryManager = $Ship_Nodes/Ship_inv

signal return_to_menu
signal quit

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	ReferenceTracker.reference_reconstructor = reference_reconstructor
	ReferenceTracker.ship_inventory = ship_inv
	add_spawnable_items() # adds items from autoload registry to multiplayer spawners
	if multiplayer.is_server():
		game_info = {"GameType" : game_type, "max_players" : max_players, "current_players" : num_players}
		# setup broadcast peer
		broadcast_peer.set_broadcast_enabled(true)
		broadcast_peer.set_dest_address("255.255.255.255",send_port)
		# load game
		await world_save_manager.load_world()
		if multiplayer.multiplayer_peer.get_class() == "ENetMultiplayerPeer": # sends pings if the player is in online mode after the game has loaded
			ping()
		# adding player
		add_player(1,player_spawn)
		multiplayer.peer_connected.connect(add_player)
		multiplayer.peer_disconnected.connect(rem_player)
	else:
		set_process(false)
		multiplayer.server_disconnected.connect(exit_game)
	client_side_setup()

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	pass
	
func exit_game(): # exits back to main menu
	if multiplayer.multiplayer_peer.get_connection_status() == MultiplayerPeer.CONNECTION_CONNECTED and multiplayer.is_server():
		world_save_manager.save_world()
	for peer : int in multiplayer.get_peers():
		multiplayer.multiplayer_peer.disconnect_peer(peer, true)
	multiplayer.multiplayer_peer.close()
	await get_tree().create_timer(1).timeout
	return_to_menu.emit()
	
func quit_game():
	if multiplayer.is_server():
		world_save_manager.save_world()
	quit.emit()

func add_player(id : int, marker : Marker3D = null):
	var target_pod = get_pod()
	if target_pod != null:
		marker = target_pod.spawn_marker
	else:
		marker = player_spawn
	var player : Player = Player_scene.instantiate()
	player.name = str(id)
	player.inventory_manager = inventory_manager
	player.interaction_manager = game_interaction_manager
	player.player_id = id
	player.global_transform = marker.global_transform
	player.server_controlling = true
	spawned_nodes.add_child(player)
	print("Player Joined")
	if marker != player_spawn:
		target_pod.spawned_player = player
		print("Pod triggered")
		target_pod._on_player_join()
	num_players += 1
	
func rem_player(id):
	if !is_multiplayer_authority(): return
	for child in spawned_nodes.get_children():
		if child.name.to_int() == id:
			child.queue_free()
			num_players -= 1
	for pod in $Spawn_Points.get_children():
		if pod.spawned_player_id == id:
			pod._on_player_leave()

func get_pod():
	for pod in $Spawn_Points.get_children():
		if pod.spawnable == true:
			return pod
	return null

func add_spawnable_items():
	for item in Itemregistry.item_dict:
		item_spawner.add_spawnable_scene(Itemregistry.item_dict[item]["path"])

func ping():
	while true:
		await get_tree().create_timer(3).timeout
		game_info = {"GameType" : game_type, "max_players" : max_players, "current_players" : num_players}
		var serialized_info = JSON.stringify(game_info).to_utf8_buffer()
		broadcast_peer.put_packet(serialized_info)
		print("ping: " + str(game_info))

func client_side_setup():
	while spawned_nodes.get_children().is_empty():
		print("Children: " + str(spawned_nodes.get_children()))
		await get_tree().create_timer(1.0).timeout
	var child_found = false
	while !child_found:
		for child in spawned_nodes.get_children():
			if child.name.to_int() == multiplayer.get_unique_id():
				print("found player on peer: " + str(multiplayer.get_unique_id()))
				child_found = true
				child = child as Player
				if child.name.to_int() == 1:
					child.hud.save_game.connect(world_save_manager.save_world)
					child.hud.admin_menu.spawn_item.connect(world_spawn_manager.admin_request_spawn)
				child.reference_retriver = reference_reconstructor
				child.inventory_manager = inventory_manager
				child.hud.exit_to_main.connect(exit_game)
				child.hud.quit_to_desk.connect(quit_game)
				child.local_setup_complete = true
