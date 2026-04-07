extends CharacterBody2D

@export_range(0,160,0.1) var walk_speed: float = 100.0
const JUMP_VELOCITY = -400.0

var atacando := false
var esta_congelado := false

func _physics_process(delta: float) -> void:
	actualizar_direccion()
	aplicar_gravedad(delta)
	saltar()
	atacar()
	cabezazo()
	mover()

	limitar_velocidad()
	actualizar_animacion()

	move_and_slide()

# -------------------------
#  no se si juntar mover y actualizar direcion , 
#lo deje separado para controlar direcion de saltos en paredes y ver si las animaciones se lockean en direccion que se ejecutaron
# -------------------------

func actualizar_direccion():
	if atacando:
		return

	var direction := Input.get_axis("move_left", "move_right")
	if direction != 0:
		$AnimatedSprite2D.flip_h = direction < 0
func aplicar_gravedad(delta):
	if esta_congelado:
		return

	if not is_on_floor():
		var gravedad = get_gravity().y
		if velocity.y < 0:
			gravedad *= 0.6
		else:
			gravedad *= 1.3
		velocity.y += gravedad * delta

func saltar():
	if Input.is_action_just_pressed("Jump") and is_on_floor() and not atacando:
		velocity.y = JUMP_VELOCITY

func atacar():
	if Input.is_action_just_pressed("Puño") and Input.is_action_pressed("up") and not atacando:
		atacando = true
		esta_congelado = false
		
		velocity.y = -490
		
		var direccion = -1 if $AnimatedSprite2D.flip_h else 1
		velocity.x = direccion * 200
		
		cambiar_animacion("punchUP")

func cabezazo():
	if Input.is_action_just_pressed("Puño") and (Input.is_action_pressed("move_left") or Input.is_action_pressed("move_right")) and not atacando:
		atacando = true
		esta_congelado = true
		#ancla al pejota 0 X 0 Y , SI NO LO HAGO EN MOVEMIENTOS  EN"Y"SI NO LO HAGO SIGUE CON INERCIA SI NO HAY GRAVEDAD
		velocity = Vector2.ZERO
		
		cambiar_animacion("headHit")

func mover():
	var direction := Input.get_axis("move_left", "move_right")

	if atacando:
		velocity.x = move_toward(velocity.x, 0, 500)
		return

	if direction != 0:
		velocity.x = direction * walk_speed
	else:
		velocity.x = 0

func limitar_velocidad():
	velocity.y = clamp(velocity.y, -600, 900)

#gestor de animaciones

func actualizar_animacion():
	if atacando:
		return

	if not is_on_floor():
		if velocity.y < 0:
			cambiar_animacion("Jump")
		else:
			cambiar_animacion("fall")
		return

	if abs(velocity.x) > 1:
		cambiar_animacion("walk")
	else:
		cambiar_animacion("idle")

func cambiar_animacion(nombre):
	if $AnimatedSprite2D.animation != nombre:
		$AnimatedSprite2D.play(nombre)


#reproductor de animaciones por señal
func _on_animated_sprite_2d_animation_finished() -> void:
	if $AnimatedSprite2D.animation == "punchUP" or $AnimatedSprite2D.animation == "headHit":
		atacando = false
		esta_congelado = false
