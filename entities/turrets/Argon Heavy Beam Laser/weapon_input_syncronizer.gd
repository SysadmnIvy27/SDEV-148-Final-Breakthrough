class_name WeaponInputSyncronizer
extends MultiplayerSynchronizer

@onready var weapon_hud: Control = $"../Weapon_Hud"
@onready var fire_mode_label: Label = $"../Weapon_Hud/FireMode"
@onready var cooldown: Timer = $"../Cooldown"
@onready var target_range: Label = $"../Weapon_Hud/VBoxContainer/TargetRange"
@onready var type_label: Label = $"../Weapon_Hud/VBoxContainer/TypeLabel"
@onready var amount_label: Label = $"../Weapon_Hud/VBoxContainer/AmountLabel"
@onready var audio_stream_player: AudioStreamPlayer = $"../AudioStreamPlayer"
@onready var progress_bar: TextureProgressBar = $"../Weapon_Hud/Cooldown_UI/ProgressBar"
@onready var cooldown_ui: HBoxContainer = $"../Weapon_Hud/Cooldown_UI"
@export var owner_weapon : Node3D
@export var horizontal_joint : Node3D
@export var vertical_joint : Node3D
@export var horizontal_mesh_joint : Node3D
@export var vertical_mesh_joint : Node3D
@export var horizontal_limits : Vector2i
@export var vertical_limits : Vector2i
@export var shoot_ray : RayCast3D
@export var aim_spring : SpringArm3D
@export var lock = true
enum {MINE, OBLITERATE}
var firemode = MINE
var is_cooldown : bool

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	weapon_hud.hide()
	change_firemode(MINE)


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	if owner_weapon.Console.controlling_player == null or lock or get_multiplayer_authority() != multiplayer.get_unique_id(): 
		# runs on server side or when not in use
		weapon_hud.hide()
		aim_spring.hide()
		return
	# runs on client side
	weapon_hud.show()
	horizontal_mesh_joint.rotation.x = horizontal_joint.rotation.x
	vertical_mesh_joint.rotation.z = vertical_joint.rotation.z
	if Input.is_action_just_pressed("escape") and GameGlobals.mouse_is_controling == false:
		print("Escaping")
		if !multiplayer.is_server():
			owner_weapon.deactivate.rpc_id(1)
		owner_weapon.deactivate()
	if Input.is_action_just_pressed("swap_firemode"):
		if firemode == MINE:
			change_firemode(OBLITERATE)
		elif firemode == OBLITERATE:
			change_firemode(MINE)
	if shoot_ray.is_colliding():
		aim_spring.show()
		target_range.text = "Range: " + str(roundf(aim_spring.get_hit_length())) + "m"
		var entity = shoot_ray.get_collider()
		if entity.is_in_group("asteroids"):
			entity = entity as Asteroid
			type_label.show()
			amount_label.show()
			type_label.text = "Contains: " + str(entity.contained_ores)
			amount_label.text = "Current Ore: " + str(entity.current_ore)
			if Input.is_action_just_pressed("interact") and not is_cooldown:
				if firemode == MINE:
					entity.hit()
				elif firemode == OBLITERATE:
					entity.destroy()
				audio_stream_player.play()
				cooldown.start()
				is_cooldown = true
		else:
			type_label.hide()
			amount_label.hide()
	else:
		aim_spring.hide()
		type_label.hide()
		amount_label.hide()
	if is_cooldown:
		cooldown_ui.show()
		progress_bar.value = (cooldown.time_left / cooldown.wait_time) * 100
	else:
		cooldown_ui.hide()

func _input(event: InputEvent) -> void:
	if owner_weapon.Console.controlling_player == null or lock or get_multiplayer_authority() != multiplayer.get_unique_id(): return
	if event is InputEventMouseMotion and GameGlobals.mouse_is_controling:
		horizontal_joint.rotate_x(deg_to_rad(-event.relative.x * GameGlobals.mouse_sens))
		horizontal_joint.rotation_degrees.x = clampf(horizontal_joint.rotation_degrees.x,horizontal_limits.y,horizontal_limits.x)
		vertical_joint.rotate_z(deg_to_rad(event.relative.y * GameGlobals.mouse_sens))
		vertical_joint.rotation_degrees.z = clampf(vertical_joint.rotation_degrees.z,vertical_limits.y,vertical_limits.x)
		

func change_firemode(state):
	if is_cooldown: return
	firemode = state
	match firemode:
		MINE:
			fire_mode_label.text = "Fire Mode: Mine"
			cooldown.wait_time = 3
			audio_stream_player.pitch_scale = 4
		OBLITERATE:
			fire_mode_label.text = "Fire Mode: Obliterate"
			cooldown.wait_time = 30
			audio_stream_player.pitch_scale = 0.5


func _on_cooldown_timeout() -> void:
	is_cooldown = false
