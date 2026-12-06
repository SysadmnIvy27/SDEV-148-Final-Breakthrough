extends BaseControlableWeapon

@export var animation : AnimationPlayer
@export var weapon_syncronizer : WeaponInputSyncronizer
var Console : WeaponConsole

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	if !multiplayer.is_server():
		camera.hide()
	animation.play(&"closed")
	set_process(false)


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	pass

@rpc("any_peer")
func activate(player_name : String):
	if multiplayer.is_server():
		weapon_syncronizer.set_multiplayer_authority(Console.controlling_player.player_id)
		animation.play(&"open")
		await animation.animation_finished
		weapon_syncronizer.lock = false
		animation.play(&"opened")
	else:
		Console.controlling_player = ReferenceTracker.reference_reconstructor.get_player(player_name)
		weapon_syncronizer.set_multiplayer_authority(Console.controlling_player.player_id)

@rpc("any_peer")
func deactivate():
	if multiplayer.is_server():
		weapon_syncronizer.lock = true
		animation.play(&"close")
		await animation.animation_finished
		animation.play(&"closed")
		Console.release()
