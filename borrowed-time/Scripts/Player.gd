extends CharacterBody2D

@onready var sfx_jump: AudioStreamPlayer = $sfx/sfx_jump
@onready var sfx_sword_swing_1: AudioStreamPlayer = $sfx/sfx_sword_swing1
@onready var sfx_sword_swing_2: AudioStreamPlayer = $sfx/sfx_sword_swing2
@onready var sfx_sword_swing_3: AudioStreamPlayer = $sfx/sfx_sword_swing3

@onready var sprite: Node2D = $Sprite
@onready var animation_tree: AnimationTree = $Sprite/AnimatedSprite2D/AnimationTree
@onready var attack_buffer_timer: Timer = $attack_buffer_timer
@onready var hurtbox: Hurtbox = $Sprite/Hurtbox
@onready var ptc_running: GPUParticles2D = $Sprite/Particles/ptc_running

# extras
@onready var touch_controls = get_tree().get_first_node_in_group("touch_control")

const FRICTION = 800.0
const MAX_WALK_SPEED = 50.0
const MAX_RUN_SPEED = 150.0
const JUMP_VELOCITY = -300.0


var jump : bool
var attack_buffer : bool = false

func _on_attack_buffer_timer_timeout() -> void:
	attack_buffer = false

func _ready() -> void:
	animation_tree.active = true
	hurtbox.target_group = "enemy_hitbox"
	hurtbox.hit_received.connect(_on_hit_received)

func _on_hit_received(damage: int, _source: Hitbox) -> void:
	print("Player hit for ", damage)
	# reduce player health, trigger hurt animation, etc.

func handle_movement(delta) -> void:
	# Handle jump.
	jump = Input.is_action_just_pressed("move_up") and is_on_floor() and not attack_buffer
	if jump:
		velocity.y = JUMP_VELOCITY
		sfx_jump.pitch_scale = randf_range(0.85 ,1.0)
		sfx_jump.play()
	
	# Get the input direction and handle the movement/deceleration, -1, 0, 1
	var direction : int = int(signf(Input.get_axis("move_left", "move_right")))
	var strength : float = absf(Input.get_axis("move_left", "move_right"))
	
	if attack_buffer:
		velocity.x = move_toward(velocity.x, 0, FRICTION * delta)
	else:
		# flip the sprite
		if direction > 0:
			sprite.scale.x = 1
		elif direction < 0:
			sprite.scale.x = -1
		
		
		if direction:
			if Input.is_action_pressed("run") or (touch_controls.visible and strength > 0.9):
				# running
				velocity.x = direction * MAX_RUN_SPEED
			else:
				# walking
				velocity.x = direction * MAX_WALK_SPEED * strength
		else:
			# idle
			velocity.x = move_toward(velocity.x, 0, FRICTION * delta)

func _physics_process(delta: float) -> void:
	# Add the gravity.
	if not is_on_floor():
		velocity += get_gravity() * delta
	
	handle_movement(delta)
	
	
	# ========== Animations ===========
	
	# blend space with velocity.x, walk-run
	var speed: float = absf(velocity.x)
	var speed_blend_value: float
	
	if speed < 1.0:
		speed_blend_value = -1.0
	elif speed <= MAX_WALK_SPEED:
		speed_blend_value = lerpf(-0.6, 0.0, speed / MAX_WALK_SPEED)
	else:
		speed_blend_value = lerpf(0.0, 1.0, clamp((speed - MAX_WALK_SPEED) / (MAX_RUN_SPEED - MAX_WALK_SPEED), 0.0, 1.0))
	animation_tree.set("parameters/PlayerStates/movement/move_states/moveStates/move/blend_position", speed_blend_value)
	animation_tree.set("parameters/PlayerStates/movement/move_states/move_scale/scale", clampf(speed_blend_value, 0.7, 1.0))
	
	# Run particles
	ptc_running.emitting = speed_blend_value > 0.5 and is_on_floor()
	
	# attack
	if Input.is_action_just_pressed("attack"):
		attack_buffer = true
		attack_buffer_timer.start()
	
	move_and_slide()

# ========== Particles ==========


# ========== attackes ==========
func on_attack_1() -> void:
	sfx_sword_swing_1.play()

func on_attack_2() -> void:
	sfx_sword_swing_2.play()

func on_attack_3() -> void:
	sfx_sword_swing_3.play()
