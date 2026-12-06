extends RigidBody3D
class_name base_item

@export var resource : BaseItemInfo
@export var amount : int = 1
@export var mesh : MeshInstance3D
@export var persistent : bool = true
var interacting = false
var VisualInteractionBox : MeshInstance3D

func _ready() -> void:
	VisualInteractionBox = MeshInstance3D.new()
	add_child(VisualInteractionBox)
	VisualInteractionBox.hide()
	print("Running ready on: " + resource.item_name)
	can_sleep = false
	if persistent:
		add_to_group(&"persistent", true)
	if !is_in_group(&"items"):
		add_to_group(&"items", true)
	if mesh:
		var interaction_box = BoxMesh.new()
		var bounds : AABB = mesh.get_aabb()
		interaction_box.size = bounds.size * 1.1
		VisualInteractionBox.position = bounds.get_center()
		VisualInteractionBox.mesh = interaction_box
		VisualInteractionBox.material_override = GameGlobals.interaction_material
		
func _process(_delta: float) -> void:
	if interacting == true:
		VisualInteractionBox.show()
		interacting = false
	else:
		VisualInteractionBox.hide()

@rpc("any_peer","call_local")
func pickup(entity):
	entity.add_item(resource.item_name)
	queue_free()
	
func on_use(_entity):
	push_warning("on_use() is undefined for" + resource.item_name + "and will do nothing when used, please redefine.")

func save_entity() -> Dictionary:
	var entity_info = {
		"item_id" : resource.item_name,
		"amount" : amount,
		"position" : [global_position.x,global_position.y,global_position.z],
		"rotation" : [rotation.x,rotation.y,rotation.z]
	}
	return entity_info

func load_entity(data : Dictionary):
	if data.has("amount"): # for fixing old saves before amounts were created
		amount = data["amount"]
	else:
		amount = 1
	global_position = Vector3(data["position"][0],data["position"][1],data["position"][2])
	rotation = Vector3(data["rotation"][0],data["rotation"][1],data["rotation"][2])
