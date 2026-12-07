extends CharacterBody2D

enum PlayerState{
	idle,
	walk,
	jump,
	fall,
	duck,
	slide,
	wall,
	swimming,
	hurt
}

@onready var anim: AnimatedSprite2D = $AnimatedSprite2D
@onready var collision_shape: CollisionShape2D = $CollisionShape2D
@onready var hitbox_collision_shape: CollisionShape2D = $hitbox/CollisionShape2D
@onready var ray_right: RayCast2D = $ray_right
@onready var ray_left: RayCast2D = $ray_left
@onready var ray_r: RayCast2D = $hurtbox/ray_r
@onready var ray_l: RayCast2D = $hurtbox/ray_l


@onready var reloadtimer: Timer = $reloadtimer

@export var max_speed = 180.0
@export var acceleration = 400
@export var deceleration = 400
@export var slide_deceleration = 100
@export var wall_acceleration = 40
@export var wall_jump_velocity = 240
@export var water_max_speed = 100
@export var water_acceleration = 200
@export var water_jump_force = -100

const JUMP_VELOCITY = -300.0

var jump_count = 0
@export var max_jump_count = 2
var direction: float = 0.0
var status: PlayerState
var player_life := 10
var knockback_vector := Vector2.ZERO


func _ready() -> void:
	go_to_idle_state()

func _physics_process(delta: float) -> void:
		
	match status:
		PlayerState.idle:
			idle_state(delta)
		PlayerState.walk:
			walk_state(delta)
		PlayerState.jump:
			jump_state(delta)
		PlayerState.fall:
			fall_state(delta)
		PlayerState.duck:
			duck_state(delta)
		PlayerState.slide:
			slide_state(delta)
		PlayerState.wall:
			wall_state(delta)
		PlayerState.swimming:
			swimming_state(delta)
		PlayerState.hurt:
			hurt_state(delta)
	if knockback_vector != Vector2.ZERO:
		velocity = knockback_vector
			
	move_and_slide()
	
			
func go_to_idle_state():
	status = PlayerState.idle
	anim.play("idle")
	
func go_to_walk_state():
	status = PlayerState.walk
	anim.play("walk")
	
func go_to_jump_state():
	status = PlayerState.jump
	anim.play("jump")
	velocity.y = JUMP_VELOCITY
	jump_count += 1
	
func go_to_fall_state():
	status = PlayerState.fall
	anim.play("fall")
	
func go_to_duck_state():
	status = PlayerState.duck
	anim.play("duck")
	set_small_collider()
	
	
func exit_from_duck_state():
	set_large_collider()
	
func go_to_slide_state():
	status = PlayerState.slide
	anim.play("slide")
	set_small_collider()
	
func exit_from_slide_state():
	set_large_collider()
	
func go_to_wall_state():
	status = PlayerState.wall
	anim.play("wall")
	velocity = Vector2.ZERO
	jump_count = 0
	
func go_to_swimming_state():
	status = PlayerState.swimming
	anim.play("swimming")
	velocity.y = min(velocity.y, 150)
	
func go_to_hurt_state():
	if status == PlayerState.hurt:
		return
		
	status = PlayerState.hurt
	anim.play("hurt")
	velocity.x = 0
	reloadtimer.start()
	
func idle_state(delta):
	apply_gravity(delta)
	move(delta)
	
	if Input.is_action_just_pressed("jump"):
		go_to_jump_state()
		return
		
	if Input.is_action_pressed("duck"):
		go_to_duck_state()
		return
		
	if velocity.x != 0:
		go_to_walk_state()
		return
	
func walk_state(delta):
	apply_gravity(delta)
	move(delta)
	if velocity.x == 0:
		go_to_idle_state()
		return
		
	if Input.is_action_just_pressed("jump"):
		go_to_jump_state()
		return
		
	if Input.is_action_just_pressed("duck"):
		go_to_slide_state()
		return
		
	if !is_on_floor():
		jump_count += 1
		go_to_fall_state()
		return
		
func jump_state(delta):
	apply_gravity(delta)
	move(delta)

	if is_on_wall() and is_touching_wall():
		go_to_wall_state()
		return

	if Input.is_action_just_pressed("jump") && can_jump():
		go_to_jump_state()
		return

	if velocity.y > 0:
		go_to_fall_state()
		return
		
func fall_state(delta):
	apply_gravity(delta)
	move (delta)
	if Input.is_action_just_pressed("jump") && can_jump():
		go_to_jump_state()
		return
		
		
	if is_on_floor():
		jump_count = 0
		if velocity.x == 0:
			go_to_idle_state()
		else:
			go_to_walk_state()
		return
		
	if is_on_wall() and is_touching_wall():
		go_to_wall_state()
		return
	
func duck_state(delta):
	apply_gravity(delta)
	update_direction()
	if Input.is_action_just_released("duck"):
		exit_from_duck_state()
		go_to_idle_state()
		return
		
func slide_state(delta):
	apply_gravity(delta)
	velocity.x = move_toward(velocity.x, 0, slide_deceleration * delta)
	
	if Input.is_action_just_released("duck"):
		exit_from_slide_state()
		go_to_walk_state()
		return
		
	if velocity.x == 0:
		exit_from_slide_state()
		go_to_duck_state()
		return
		
func is_touching_wall() -> bool:
	print("Ray esquerdo: ", ray_left.get_collider())
	print("Ray direito: ", ray_right.get_collider())
	print("Está em uma parede física: ", is_on_wall())
	
	if ray_left.is_colliding():
		var normal = ray_left.get_collision_normal()
		if abs(normal.x) > abs(normal.y):
			return true

	if ray_right.is_colliding():
		var normal = ray_right.get_collision_normal()
		if abs(normal.x) > abs(normal.y):
			return true

	return false
	
func wall_state(delta):
	if not is_on_wall() or not is_touching_wall():
		go_to_fall_state()
		return
		
	velocity.y += wall_acceleration * delta

	if is_on_floor():
		go_to_idle_state()
		return

	var normal = get_wall_normal()

	if normal.x > 0:
		anim.flip_h = false
		direction = 1
	elif normal.x < 0:
		anim.flip_h = true
		direction = -1

	if Input.is_action_just_pressed("jump"):
		velocity.x = wall_jump_velocity * direction
		go_to_jump_state()
		return
	
func swimming_state(delta):
	update_direction()
	
	if direction:
		velocity.x = move_toward(velocity.x, water_max_speed * direction, water_acceleration * delta)
	else:
		velocity.x = move_toward(velocity.x, 0, water_acceleration * delta)
		
	var vertical_direction = Input.get_axis("jump", "duck")
	if vertical_direction:
		velocity.y = move_toward(velocity.y, water_max_speed * vertical_direction, water_acceleration * delta)
	else:
		velocity.y = move_toward(velocity.y, 0, water_acceleration * delta)
	
	velocity.y += water_acceleration * delta
	velocity.y = min(velocity.y, water_max_speed)
	
	if Input.is_action_just_pressed("jump"):
		velocity.y = water_jump_force
	
func hurt_state(delta):
	apply_gravity(delta)
		
func move (delta):
	update_direction()
	
	if direction:
		velocity.x = move_toward(velocity.x, direction * max_speed, acceleration * delta)
	else:
		velocity.x = move_toward(velocity.x, 0, deceleration * delta)

func apply_gravity(delta):
	if not is_on_floor():
		velocity += get_gravity() * delta
		
func update_direction():
	direction = Input.get_axis("left", "right")
	
	if direction < 0:
		anim.flip_h = true
	elif direction > 0:
		anim.flip_h = false
		
	if knockback_vector != Vector2.ZERO:
		velocity = knockback_vector
	
func can_jump() -> bool:
	return jump_count < max_jump_count

func set_small_collider():
	collision_shape.shape.radius = 5
	collision_shape.shape.height = 10
	collision_shape.position.y = 2
	
	hitbox_collision_shape.shape.size.y = 10
	hitbox_collision_shape.position.y = 2
	
func set_large_collider():
	collision_shape.shape.radius = 6
	collision_shape.shape.height = 12
	collision_shape.position.y = 0
	
	hitbox_collision_shape.shape.size.y = 15
	hitbox_collision_shape.position.y = 0.5

func _on_hitbox_area_entered(area: Area2D) -> void:
	if area.is_in_group("enemies"):
		hit_enemy(area)
		
	elif area.is_in_group("lethalarea"):
		hit_lethal_area()
		
func _on_hitbox_body_entered(body: Node2D) -> void:
		if body.is_in_group("lethalarea"):
			go_to_hurt_state()
		elif body.is_in_group("water"):
			go_to_swimming_state()
			

func _on_hurtbox_body_entered(body: Node2D) -> void:
	if body.is_in_group("lethalarea"):
		
		var knockback_direction = sign(global_position.x - body.global_position.x)
		
		if knockback_direction == 0:
			knockback_direction = 1
			
			take_damage(Vector2(knockback_direction * 200, -200))
			
		elif body.is_in_group("lethalarea"):
			take_damage(Vector2(0, -200))

			

func take_damage(knockback_force := Vector2.ZERO, duration := 0.25):
	if Globals.player_life > 0:
		Globals.player_life -= 1
	else:
		queue_free()
		return

	# Deixa o jogador vermelho
	anim.modulate = Color(1, 0, 0, 1)

	# Cria o Tween
	var knockback_tween = get_tree().create_tween()
	knockback_tween.set_parallel(true)

	# Retorna à cor normal
	knockback_tween.tween_property(
		anim, "modulate", Color(1, 1, 1, 1), duration
	)

	# Aplica o knockback
	if knockback_force != Vector2.ZERO:
		knockback_vector = knockback_force
		
		knockback_tween.tween_property(
			self, "knockback_vector", Vector2.ZERO, duration
		)

func hit_enemy(area: Area2D):
	if velocity.y > 0:
		#inimigo morre
		area.get_parent().take_damage()
		go_to_jump_state()
	else:
		#player morre
		go_to_hurt_state()
			
	
func hit_lethal_area():
	go_to_hurt_state()


func _on_reloadtimer_timeout() -> void:
	get_tree().reload_current_scene()


func _on_hitbox_body_exited(body: Node2D) -> void:
	if body.is_in_group("water"):
		jump_count = 0
		go_to_jump_state()
