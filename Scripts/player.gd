extends CharacterBody3D

@onready var camera = $hero_male/Camera3D
@onready var Health_Gui= $CanvasLayer/Health
@onready var Score_Gui = $CanvasLayer/Score
@onready var Player = $"."
@onready var Model = $hero_male
@onready var Anim : AnimationPlayer = get_node("hero_male/AnimationPlayer")

@export var cam_down_tilt = -17

const SPEED = .2
var Jump_power = 4.5
var move_dir = 0
var health = 1


func _physics_process(delta: float) -> void:
	# Add the gravity.
	if not is_on_floor():
		velocity += get_gravity() * delta

	# Handle jump.
	if Input.is_action_just_pressed("ui_accept") and is_on_floor():
		velocity.y = Jump_power

	# Get the input direction and handle the movement/deceleration.
	# As good practice, you should replace UI actions with custom gameplay actions.
	
	move_and_slide()
func _process(delta: float) -> void:
	var move_forward = Input.get_axis("Back", "Forward")
	if Input.is_action_pressed("Left"):
		move_dir += 1.5
	elif Input.is_action_pressed("Right"):
		move_dir -= 1.5
	else:
		pass
	lerp_angle(Player.rotation.y, -deg_to_rad(move_dir), 1)
	move(move_forward)
	var desired_cam_rot_rad = deg_to_rad(clamp(Player.position.y*-20, cam_down_tilt, -12))
	camera.rotation.x = lerp_angle(camera.rotation.x, desired_cam_rot_rad, .05)
func move(bin):
	var new_position = Vector3(0,0,0)
	new_position.x = sin(deg_to_rad(move_dir))*(bin/5)+Player.position.x
	new_position.y = cos(deg_to_rad(move_dir))*(bin/5)+Player.position.z

	Player.position.x = lerp(Player.position.x, new_position.x, SPEED)
	Player.position.z = lerp(Player.position.z, new_position.y, SPEED)

	Model.rotation_set(move_dir)
	if !is_on_floor():
		Anim.play("freehand_fall")
	elif !(is_equal_approx(new_position.x, Player.position.x) and is_equal_approx(new_position.y, Player.position.z)):
		Anim.play("freehand_run")
	else:
		Anim.play("freehand_idle")
func increase_score(amount):
	PlayerStats.Score += amount
	Score_Gui.set_text("Score: "+ str(PlayerStats.Score))
	Jump_power += PlayerStats.Score/3
func take_damage(harm):
	if health == 1:
		$CanvasLayer/TextureRect.queue_free()
		health -= 1
	else:
		_game_over()
func _game_over():
	get_tree().change_scene_to_file("res://menu.tscn")
	PlayerStats.Score = 0
