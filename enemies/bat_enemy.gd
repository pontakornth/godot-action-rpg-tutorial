extends CharacterBody2D


@export var aggro_range := 128.0
@export var min_range := 4.0
@export var stats: Stats
const SPEED := 30.0
const FRICTION := 500.0
@onready var sprite_2d: Sprite2D = $Sprite2D
@onready var animation_tree: AnimationTree = $AnimationTree
@onready var playback = animation_tree.get("parameters/StateMachine/playback") as AnimationNodeStateMachinePlayback
@onready var ray_cast_2d: RayCast2D = $RayCast2D

func _ready() -> void:
	stats.no_health.connect(queue_free)

func _physics_process(delta: float) -> void:
	var state = playback.get_current_node()
	match state:
		"idle": pass
		"chase":
			var player = get_player()
			if player is Player:
				velocity = global_position.direction_to(player.global_position) * SPEED
				sprite_2d.scale.x = sign(velocity.x);
			else:
				velocity = Vector2.ZERO
			move_and_slide()
		"hit":
			velocity = velocity.move_toward(Vector2.ZERO, FRICTION * delta)
			move_and_slide()

func get_player() -> Player:
	return get_tree().get_first_node_in_group("player")

func take_hit(other_hitbox: Hitbox) -> void:
	stats.health -= other_hitbox.damage
	velocity = other_hitbox.knockback_direction * other_hitbox.knockback_amount
	playback.start("hit")

func is_player_in_range() -> bool:
	var result := false
	var player := get_player()
	if player is Player:
		var distance_to_the_player = global_position.distance_to(player.global_position)
		if distance_to_the_player <= aggro_range and distance_to_the_player > min_range:
			result = true
	return result
	
func can_see_player() -> bool:
	if not is_player_in_range():
		return false
	var player := get_player()
	ray_cast_2d.target_position = player.global_position - global_position
	var has_line_of_sight_to_player = not ray_cast_2d.is_colliding()
	return has_line_of_sight_to_player


func _on_hurt(other_hitbox: Hitbox) -> void:
	take_hit.call_deferred(other_hitbox)
