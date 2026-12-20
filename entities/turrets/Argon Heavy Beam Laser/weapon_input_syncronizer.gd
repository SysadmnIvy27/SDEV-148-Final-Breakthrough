class_name WeaponInputSyncronizer
extends MultiplayerSynchronizer

@onready var fire_mode: Label = $"../Weapon_Hud/FireMode"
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
enum firemodes {MINE, OBLITERATE}

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	fire_mode.text = "Fire Mode: Mine" # Fire modes: mine, obliterate


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	if owner_weapon.Console.controlling_player == null or lock or get_multiplayer_authority() != multiplayer.get_unique_id(): 
		# runs on server side or when not in use
		aim_spring.hide()
		return
	# runs on client side
	horizontal_mesh_joint.rotation.x = horizontal_joint.rotation.x
	vertical_mesh_joint.rotation.z = vertical_joint.rotation.z
	if Input.is_action_just_pressed("escape") and GameGlobals.mouse_is_controling == false:
		print("Escaping")
		if !multiplayer.is_server():
			owner_weapon.deactivate.rpc_id(1)
		owner_weapon.deactivate()
	if shoot_ray.is_colliding():
		aim_spring.show()
	else:
		aim_spring.hide()

func _input(event: InputEvent) -> void:
	if owner_weapon.Console.controlling_player == null or lock or get_multiplayer_authority() != multiplayer.get_unique_id(): return
	if event is InputEventMouseMotion and GameGlobals.mouse_is_controling:
		horizontal_joint.rotate_x(deg_to_rad(-event.relative.x * GameGlobals.mouse_sens))
		horizontal_joint.rotation_degrees.x = clampf(horizontal_joint.rotation_degrees.x,horizontal_limits.y,horizontal_limits.x)
		vertical_joint.rotate_z(deg_to_rad(event.relative.y * GameGlobals.mouse_sens))
		vertical_joint.rotation_degrees.z = clampf(vertical_joint.rotation_degrees.z,vertical_limits.y,vertical_limits.x)
		

func change_firemode():
	pass
