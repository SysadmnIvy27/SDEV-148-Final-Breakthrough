class_name Recipe
extends Resource

## Primary item produced by this recipe
@export var produced_item : String
## Amount of the primary item produced by this recipe
@export var produced_quantity : int
## The item(s) produced in addition to the primary item 
@export var byproducts : Array = [{"item_id" : "", "amount" : 1}]
## The item(s) required to make the primary item and its byproducts in the format: {"item_id" : "", "amount" : 0}
@export var required_items : Array = [{"item_id" : "", "amount" : 1}]
