extends CharacterBody2D

signal defeated

const FLY_SPEED := 110.0
const ATTACK_RANGE := 420.0
const ATTACK_COOLDOWN := 2.2
const WINDUP_TIME := 0.35
const RECOVER_TIME := 0.9
const STOMP_DAMAGE := 20
const CONTACT_DAMAGE := 20
const ORB_DAMAGE := 15
const STOMP_BOUNCE := -320.0
const BLAST_EVERY := 3
const BLAST_LIFT := -420.0
const BLAST_SHOVE := 120.0
const BLAST := preload("res://Scripts/boss_blast.gd")
const HOVER_HEIGHT := 100.0
const SWOOP_HEIGHT := -6.0
const HOVER_TIME := 3.2
const SWOOP_TIME := 4.5
const BOB := 10.0
const UI_RANGE := 600.0
const PROJECTILE := preload("res://Scenes/enemies/boss_projectile.tscn")

@export var max_health: int = 100

enum State { CHASE, ATTACK, RECOVER, DEAD }

var health: int
var state := State.CHASE
var state_clock := 0.0
var attack_clock := 1.0
var stomp_lock := 0.0
var stomp_chain := 0
var player: Node2D
var altitude := HOVER_HEIGHT
var altitude_target := HOVER_HEIGHT
var fly_clock := HOVER_TIME
var bob_phase := 0.0

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var health_bar: ProgressBar = $UI/BossHealth
@onready var ui: CanvasLayer = $UI
@onready var stomp_zone: Area2D = $StompZone
@onready var hurtbox: Area2D = $Hurtbox
@onready var fire_sound: AudioStreamPlayer2D = $FireSound

var arena_pos: Vector2
var awake := false


func _ready() -> void:
	# Metadata is the fallback, so changing either field works.
	if max_health == 100:
		if has_meta("health"):
			max_health = int(get_meta("health"))
		elif has_meta("max_health"):
			max_health = int(get_meta("max_health"))
	max_health = maxi(1, max_health)
	health = max_health
	health_bar.max_value = max_health
	health_bar.value = health
	# Arena is anchored to the spawn point, so the bar follows the room, not the flying boss.
	arena_pos = global_position
	ui.visible = false
	sprite.play("idle")
	_find_player()


func _physics_process(delta: float) -> void:
	if state == State.DEAD:
		return

	if not awake:
		_wake_if_player_in_arena()
		return

	if not is_instance_valid(player):
		_find_player()

	if is_instance_valid(player):
		ui.visible = player.global_position.distance_to(arena_pos) <= UI_RANGE

	attack_clock = maxf(0.0, attack_clock - delta)
	stomp_lock = maxf(0.0, stomp_lock - delta)
	_fly(delta)

	match state:
		State.CHASE:
			_try_attack()
		State.ATTACK:
			state_clock -= delta
			if state_clock <= 0.0:
				_fire()
				sprite.play("idle")
				state = State.RECOVER
				state_clock = RECOVER_TIME
		State.RECOVER:
			state_clock -= delta
			if state_clock <= 0.0:
				state = State.CHASE

	move_and_slide()
	_check_stomp()

	if is_instance_valid(player):
		sprite.flip_h = player.global_position.x < global_position.x


func _find_player() -> void:
	player = get_tree().current_scene.find_child("Player", true, false)


func _wake_if_player_in_arena() -> void:
	if not is_instance_valid(player):
		_find_player()
	if not is_instance_valid(player):
		return
	if player.global_position.distance_to(arena_pos) > UI_RANGE:
		return

	awake = true
	ui.visible = true
	# Boss fights are the one place the passive radiation drain stays off.
	player.set("drain_paused", true)


func _fly(delta: float) -> void:
	fly_clock -= delta
	if fly_clock <= 0.0:
		var low := altitude_target < 40.0
		altitude_target = HOVER_HEIGHT if low else SWOOP_HEIGHT
		fly_clock = HOVER_TIME if low else SWOOP_TIME
	altitude = move_toward(altitude, altitude_target, 140.0 * delta)
	bob_phase += delta * 2.0

	var target := global_position
	if is_instance_valid(player):
		# Smaller bob while low so it hugs the floor instead of popping up.
		var bob := BOB if altitude > 40.0 else 3.0
		target.y = player.global_position.y - altitude - sin(bob_phase) * bob
		if state == State.CHASE:
			var dx := player.global_position.x - global_position.x
			if absf(dx) > 46.0:
				target.x += signf(dx) * minf(absf(dx) - 46.0, 90.0)
			# Strafe while airborne so it visibly circles instead of parking.
			if altitude > 40.0:
				target.x += sin(bob_phase * 0.55) * 60.0

	velocity = velocity.move_toward((target - global_position).limit_length(FLY_SPEED), FLY_SPEED * 5.0 * delta)


func _try_attack() -> void:
	if attack_clock > 0.0 or not is_instance_valid(player):
		return

	var distance := absf(player.global_position.x - global_position.x)
	if distance <= ATTACK_RANGE and distance > 70.0:
		state = State.ATTACK
		state_clock = WINDUP_TIME
		attack_clock = ATTACK_COOLDOWN
		sprite.play("attack")


func _fire() -> void:
	if not is_instance_valid(player):
		return

	var origin := global_position + Vector2(0, -30)
	var aim := (player.global_position - origin).normalized()

	fire_sound.play()

	for spread in [-0.14, 0.0, 0.14]:
		var orb = PROJECTILE.instantiate()
		orb.direction = aim.rotated(spread)
		orb.damage = ORB_DAMAGE
		get_tree().current_scene.add_child(orb)
		orb.global_position = origin


func _check_stomp() -> void:
	if state == State.DEAD or stomp_lock > 0.0:
		return

	# Overlap check catches the player on the frame they start falling,
	# which body_entered misses when thedy enter the zone while still rising.
	for body in stomp_zone.get_overlapping_bodies():
		var player_body := body as CharacterBody2D
		if player_body and player_body.name == "Player" and player_body.velocity.y >= 0.0:
			player_body.velocity.y = STOMP_BOUNCE
			stomp_lock = 0.4
			_take_damage(STOMP_DAMAGE)
			if state != State.DEAD:
				stomp_chain += 1
				if stomp_chain >= BLAST_EVERY:
					stomp_chain = 0
					_blast(player_body)
			return


func _blast(player_body: CharacterBody2D) -> void:
	var away := signf(player_body.global_position.x - global_position.x)
	if away == 0.0:
		away = 1.0

	player_body.velocity.y = BLAST_LIFT
	stomp_lock = 1.0
	# The player script rewrites velocity.x every frame, so the shove is positional.
	var shove := player_body.create_tween()
	shove.tween_property(player_body, "global_position:x", player_body.global_position.x + away * BLAST_SHOVE, 0.25)

	var fx := BLAST.new()
	get_tree().current_scene.add_child(fx)
	fx.global_position = global_position + Vector2(0, -24)


func _on_hurtbox_body_entered(body: Node2D) -> void:
	if state == State.DEAD or body.name != "Player":
		return

	var bar := body.get_node_or_null("Healthbar") as ProgressBar
	if bar:
		bar.value = maxf(0.0, bar.value - CONTACT_DAMAGE)


func _take_damage(amount: int) -> void:
	if state == State.DEAD:
		return

	health = maxi(0, health - amount)
	health_bar.value = health

	if health <= 0:
		_die()
		return

	sprite.modulate = Color(5, 5, 5)
	create_tween().tween_property(sprite, "modulate", Color.WHITE, 0.25)


func _die() -> void:
	state = State.DEAD
	defeated.emit()
	$DeathSound.play()
	stomp_zone.set_deferred("monitoring", false)
	hurtbox.set_deferred("monitoring", false)
	set_physics_process(false)

	var tween := create_tween()
	tween.tween_property(sprite, "modulate:a", 0.0, 0.8)
	tween.parallel().tween_property(sprite, "scale", sprite.scale * 1.5, 0.8)
	tween.tween_callback(queue_free)
