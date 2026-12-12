class_name Player extends CharacterBody2D

@export var stats: Stats

@onready var animation_tree: AnimationTree = $AnimationTree
@onready var playback = animation_tree.get("parameters/StateMachine/playback") as AnimationNodeStateMachinePlayback
@onready var sword_hitbox: Hitbox = $SwordHitbox
@onready var effect_animation_player: AnimationPlayer = $EffectAnimationPlayer
@onready var hurt_audio_stream_player: AudioStreamPlayer = $HurtAudioStreamPlayer
@onready var hit_audio_stream_player: AudioStreamPlayer = $HitAudioStreamPlayer

const SPEED := 100.0
const ROLL_SPEED := 125.0
const HURT = preload("uid://dae1xvdo4w5p2")

var input_vector := Vector2.ZERO
var last_input_vector := Vector2.DOWN

func _ready() -> void:
	stats.no_health.connect(die)

func _physics_process(delta: float) -> void:
	var state = playback.get_current_node()
	match state:
		"MoveState": move_state(delta)
		"AttackState": pass
		"RollState": roll_state(delta)
		
		
func die() -> void:
	hide()
	process_mode = Node.PROCESS_MODE_DISABLED
	remove_from_group("player")
			
func move_state(delta: float) -> void:
	input_vector = Input.get_vector("move_left", "move_right", "move_up", "move_down")
	
	if input_vector != Vector2.ZERO:
		#sword_hitbox.knockback_direction = input_vector.normalized()
		last_input_vector = input_vector
		var direction_vector := Vector2(input_vector.x, -input_vector.y)
		update_blend_position(direction_vector)
		
	if Input.is_action_just_pressed("attack"):
		
		playback.travel("AttackState")
	
	if Input.is_action_just_pressed("roll"):
		playback.travel("RollState")
	velocity = input_vector * SPEED
	move_and_slide()
	
func roll_state(delta: float) -> void:
	velocity = last_input_vector.normalized() * ROLL_SPEED
	move_and_slide()

func update_blend_position(direction_vector: Vector2) -> void:
	animation_tree.set("parameters/StateMachine/MoveState/RunState/blend_position", direction_vector)
	animation_tree.set("parameters/StateMachine/MoveState/StandState/blend_position", direction_vector)
	animation_tree.set("parameters/StateMachine/AttackState/blend_position", direction_vector)
	animation_tree.set("parameters/StateMachine/RollState/blend_position", direction_vector)


func _on_hurtbox_hurt(other_hitbox: Hitbox) -> void:
	hurt.call_deferred(other_hitbox)

func hurt(other_hitbox: Hitbox) -> void:
	stats.health -= other_hitbox.damage
	hurt_audio_stream_player.play()
	effect_animation_player.play("blink")
