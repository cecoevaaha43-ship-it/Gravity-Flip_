extends CharacterBody2D

const SPEED = 140.0
const GRAVITY = 980.0

enum State { SLEEP, WAKE_UP, CHASE, ATTACK, DEAD }
var current_state = State.SLEEP

var player: Node2D = null
var attack_step := 1
var is_attacking := false
var max_hp := 3
var hp := 3

@onready var anim = $AnimatedSprite2D
@onready var detect_area = get_node_or_null("DetectArea")
@onready var attack_area = get_node_or_null("AttackArea")
@onready var health_bar = get_node_or_null("HealthBar") # Теперь это AnimatedSprite2D

func _ready():
	anim.play("sleep")
	update_health_bar()
	if detect_area:
		detect_area.body_entered.connect(_on_detect_body_entered)
	if attack_area:
		attack_area.body_entered.connect(_on_attack_body_entered)

# Функция для обновления кадра шкалы здоровья
func update_health_bar():
	if health_bar and health_bar.sprite_frames:
		var total_frames = health_bar.sprite_frames.get_frame_count("default")
		# Вычисляем индекс кадра: при полном HP = 0, при 0 HP = последний кадр
		var hp_ratio = float(hp) / float(max_hp)
		var target_frame = int(round((1.0 - hp_ratio) * (total_frames - 1)))
		health_bar.frame = clamp(target_frame, 0, total_frames - 1)




func _physics_process(delta):
	if current_state == State.DEAD:
		return

	match current_state:
		State.SLEEP, State.WAKE_UP:
			velocity = Vector2.ZERO

		State.CHASE:
			if player:
				var dir = global_position.direction_to(player.global_position)
				velocity = dir * SPEED
				if dir.x != 0:
					anim.flip_h = dir.x < 0
				anim.play("run")
				if attack_area and attack_area.overlaps_body(player):
					current_state = State.ATTACK

		State.ATTACK:
			velocity = Vector2.ZERO
			if not is_attacking:
				perform_attack()

	move_and_slide()

func _on_detect_body_entered(body):
	if body.is_in_group("player") and current_state == State.SLEEP:
		player = body
		wake_up()

func _on_attack_body_entered(body):
	if body.is_in_group("player") and current_state == State.CHASE:
		current_state = State.ATTACK

func wake_up():
	current_state = State.WAKE_UP
	anim.play("wake up")
	
	# Удаляем все стены в группе "fire_wall" на уровне
	for wall in get_tree().get_nodes_in_group("platform"):
		wall.queue_free()
		
	await anim.animation_finished
	if current_state == State.WAKE_UP:
		current_state = State.CHASE

func perform_attack():
	is_attacking = true
	if attack_step == 1:
		anim.play("atack1")
		attack_step = 2
	else:
		anim.play("atack2")
		attack_step = 1
		
	await anim.animation_finished
	is_attacking = false
	
	if current_state == State.DEAD:
		return
		
	if player and attack_area and attack_area.overlaps_body(player):
		if player.has_method("take_damage"):
			player.take_damage(35)
	else:
		current_state = State.CHASE

func take_damage(amount := 1):
	if current_state == State.DEAD:
		return
	hp -= amount
	update_health_bar()
	if hp <= 0:
		die()


func die():
	current_state = State.DEAD
	if health_bar:
		health_bar.visible = false
	velocity = Vector2.ZERO
	anim.play("die")
	await anim.animation_finished
	queue_free()
