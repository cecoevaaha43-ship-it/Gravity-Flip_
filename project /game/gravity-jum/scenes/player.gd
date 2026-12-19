extends CharacterBody2D

const SPEED = 300.0
const JUMP_VELOCITY = 400.0
const GRAVITY = 980.0

@onready var anim = $AnimatedSprite2D
@onready var attack_zone = get_node_or_null("AttackZone")
@onready var jump_sound = get_node_or_null("JumpSound")
@onready var hit_sound = get_node_or_null("HitSound")
@onready var die_sound = get_node_or_null("DieSound")
@onready var fire_pickup_sound = get_node_or_null("FirePickupSound")
@onready var lives_label = get_tree().current_scene.get_node_or_null("UI/LivesLabel")



var health_bar = null
var gravity_dir := 1
var spawn_point: Vector2
var is_dead := false
var is_attacking := false
var has_fire := false
var max_hp := 100
var hp := 100

func _ready():
	spawn_point = global_position
	health_bar = get_tree().current_scene.get_node_or_null("UI/PlayerHealthBar")
	update_health_bar()
	update_lives_ui()
func update_lives_ui():
	if lives_label:
		lives_label.text = "Lives: " + str(GameData.lives)

func update_health_bar():
	if health_bar and health_bar.sprite_frames:
		var total_frames = health_bar.sprite_frames.get_frame_count("default")
		var hp_ratio = float(hp) / float(max_hp)
		var target_frame = int(round((1.0 - hp_ratio) * (total_frames - 1)))
		health_bar.frame = clamp(target_frame, 0, total_frames - 1)
func die_from_spikes():
	if is_dead:
		return
	is_dead = true
	velocity = Vector2.ZERO
	
	GameData.lives -= 1
	update_lives_ui()
	
	if die_sound:
		die_sound.play()
		
	anim.play("die")
	await get_tree().create_timer(0.6).timeout
	
	if GameData.lives <= 0:
		# Показываем экран «Вы умерли!» и ставим игру на паузу
		var lose_panel = get_tree().current_scene.get_node_or_null("UI/LosePanel")
		if lose_panel:
			lose_panel.visible = true
			get_tree().paused = true
		else:
			# Запасной вариант, если на уровне забыли добавить LosePanel
			GameData.lives = 3
			GameData.collected_keys.clear()
			get_tree().reload_current_scene()
	else:
		# Жизни ещё остались — перезагружаем уровень (собранные ключи не вернутся)
		get_tree().reload_current_scene()
		
	

func _physics_process(delta):
	if is_dead:
		return

	velocity.y += GRAVITY * gravity_dir * delta

	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = -JUMP_VELOCITY * gravity_dir
		if jump_sound:
			jump_sound.pitch_scale = randf_range(0.9, 1.1)
			jump_sound.play()

	if Input.is_action_just_pressed("flip"):
		gravity_dir *= -1
		up_direction = Vector2(0, -gravity_dir)
		anim.flip_v = not anim.flip_v

	if InputMap.has_action("attack") and Input.is_action_just_pressed("attack") and has_fire and not is_attacking:
		attack()

	var direction := Input.get_axis("move_left", "move_right")
	velocity.x = direction * SPEED

	if direction != 0:
		anim.flip_h = direction < 0
		if attack_zone:
			attack_zone.scale.x = -1 if direction < 0 else 1

	if not is_attacking:
		if not is_on_floor():
			anim.play("jump")
		elif direction != 0:
			anim.play("run")
		else:
			anim.play("idle")

	move_and_slide()

func pickup_fire():
	has_fire = true
	if fire_pickup_sound:
		fire_pickup_sound.play()
	print("Огонь получен!")

func attack():
	is_attacking = true
	anim.play("attack")
	print("Игрок ударил! Объектов в зоне: ", attack_zone.get_overlapping_bodies())
	
	if attack_zone:
		for body in attack_zone.get_overlapping_bodies():
			if body.has_method("take_damage") and body != self:
				body.take_damage(1)
				if hit_sound:
					hit_sound.pitch_scale = randf_range(0.95, 1.05)
					hit_sound.play()
				
	await anim.animation_finished
	is_attacking = false


func take_damage(amount: int):
	if is_dead:
		return
	hp = max(0, hp - amount)
	update_health_bar()
	if hp <= 0:
		die()

func die():
	if is_dead:
		return
	is_dead = true
	velocity = Vector2.ZERO
	if die_sound:
		die_sound.play()
	anim.play("die")
	await get_tree().create_timer(0.5).timeout
	get_tree().reload_current_scene()
	
	# Восстанавливаем здоровье и обновляем шкалу на полную
	hp = max_hp
	update_health_bar()
	global_position = spawn_point
	gravity_dir = 1
	up_direction = Vector2.UP
	anim.flip_v = false
	is_dead = false
