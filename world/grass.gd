extends Node2D
const GRASS_EFFECT = preload("uid://bu58pvcv0o6ot")


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.

func _on_hurtbox_hurt(other_hitbox: Hitbox) -> void:
	var grass_effect_instance = GRASS_EFFECT.instantiate()
	grass_effect_instance.global_position = global_position
	get_tree().current_scene.add_child(grass_effect_instance)
	queue_free()
