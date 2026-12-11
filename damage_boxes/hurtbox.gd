class_name Hurtbox extends Area2D

signal hurt(hitbox: Hitbox)

func _ready() -> void:
	area_entered.connect(_on_area_entered)
	
func _on_area_entered(other_hitbox: Area2D) -> void:
	if other_hitbox is not Hitbox:
		return
	hurt.emit(other_hitbox)
