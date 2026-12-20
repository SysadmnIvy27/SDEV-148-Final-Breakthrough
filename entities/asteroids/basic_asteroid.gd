class_name Asteroid
extends RigidBody3D

var ore_types : Array = ["iron_ore", "copper_ore", "gold_ore"]
@export var contained_ores : Array = []
@onready var explode: AudioStreamPlayer = $Explode
var num_ores : int
var max_ore : int = 1000
var min_ore : int = 500
@export var og_ore : int
@export var current_ore : int

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	num_ores = randi_range(1, len(ore_types))
	og_ore = randi_range(min_ore,max_ore)
	current_ore = og_ore
	for ore in num_ores:
		contained_ores.append(ore_types.pick_random())


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func hit():
	var lost_ore : int = 0
	for ore in contained_ores:
		ReferenceTracker.ship_inventory.add_data_item(ore, ((og_ore / num_ores) / 10))
		lost_ore += ((og_ore / num_ores) / 10)
	current_ore -= lost_ore
	if current_ore < 10:
		destroy()
		
func destroy():
	for ore in contained_ores:
		ReferenceTracker.ship_inventory.add_data_item(ore, (current_ore / num_ores))
	explode.play()
	await explode.finished
	queue_free()
