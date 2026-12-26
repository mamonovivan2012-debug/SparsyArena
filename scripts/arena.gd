class_name ArenaController

extends Node2D

signal enemy_defeated(amount)

var player_pos := Vector2(640, 380)
var player_hp := 150.0
var active_character := "Astra"
var enemies: Array[Dictionary] = []
var particles: Array[Dictionary] = []
var attack_flash := 0.0
var skill_flash := 0.0
var time := 0.0
var spawn_timer := 0.0
var rng := RandomNumberGenerator.new()
var character_sprites := {
    "Astra": preload("res://assets/sprites/astra.svg"),
    "Riven": preload("res://assets/sprites/riven.svg"),
    "Mira": preload("res://assets/sprites/mira.svg"),
    "Volt": preload("res://assets/sprites/volt.svg")
}
var enemy_sprite = preload("res://assets/sprites/slime.svg")

func setup() -> void:
    rng.randomize()
    queue_redraw()

func set_character(id: String) -> void:
    active_character = id
    var c := CharacterDB.get_character(id)
    player_hp = c.hp
    queue_redraw()

func _process(delta: float) -> void:
    time += delta
    spawn_timer -= delta
    attack_flash = max(0.0, attack_flash - delta * 4.0)
    skill_flash = max(0.0, skill_flash - delta * 2.5)

    var c := CharacterDB.get_character(active_character)
    var input := Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
    if input.length() > 0.0:
        player_pos += input.normalized() * c.speed * delta
    player_pos.x = clamp(player_pos.x, 70.0, 1210.0)
    player_pos.y = clamp(player_pos.y, 150.0, 650.0)

    if spawn_timer <= 0.0 and enemies.size() < 9:
        _spawn_enemy()
        spawn_timer = 1.2

    for e in enemies:
        var dir: Vector2 = player_pos - e.pos
        if dir.length() > 55:
            e.pos += dir.normalized() * e.speed * delta
        else:
            e.hit_cd -= delta
            if e.hit_cd <= 0:
                player_hp = max(0.0, player_hp - 6.0)
                e.hit_cd = 1.1

    for p in particles:
        p.life -= delta
        p.pos += p.vel * delta
    particles = particles.filter(func(p): return p.life > 0)

    if Input.is_action_just_pressed("ui_accept"):
        basic_attack()
    if Input.is_key_pressed(KEY_Q):
        use_skill()

    queue_redraw()

func basic_attack() -> void:
    if attack_flash > 0: return
    attack_flash = 0.55
    var c := CharacterDB.get_character(active_character)
    var radius := 105.0 if active_character == "Riven" else 85.0
    for i in range(enemies.size() - 1, -1, -1):
        if player_pos.distance_to(enemies[i].pos) < radius:
            enemies[i].hp -= c.attack
            _burst(enemies[i].pos, c.color)
            if enemies[i].hp <= 0:
                var reward := rng.randi_range(12, 24)
                enemy_defeated.emit(reward)
                enemies.remove_at(i)

func use_skill() -> void:
    if skill_flash > 0: return
    skill_flash = 1.0
    var c := CharacterDB.get_character(active_character)
    var radius := 190.0 if active_character == "Mira" else 150.0
    for i in range(enemies.size() - 1, -1, -1):
        if player_pos.distance_to(enemies[i].pos) < radius:
            enemies[i].hp -= c.attack * 2.5
            _burst(enemies[i].pos, c.color, 18)
            if enemies[i].hp <= 0:
                enemy_defeated.emit(rng.randi_range(28, 48))
                enemies.remove_at(i)

func _spawn_enemy() -> void:
    var side := rng.randi_range(0, 3)
    var pos := Vector2.ZERO
    if side == 0: pos = Vector2(rng.randf_range(70,1210), 120)
    elif side == 1: pos = Vector2(rng.randf_range(70,1210), 670)
    elif side == 2: pos = Vector2(50, rng.randf_range(160,640))
    else: pos = Vector2(1230, rng.randf_range(160,640))
    enemies.append({"pos":pos, "hp":60.0 + rng.randi_range(0,40), "speed":rng.randf_range(55,85), "hit_cd":1.0})

func _burst(pos: Vector2, color: Color, amount := 10) -> void:
    for i in amount:
        var a := TAU * float(i) / float(amount)
        particles.append({"pos":pos, "vel":Vector2(cos(a),sin(a))*rng.randf_range(80,180), "life":0.55, "color":color})

func _draw() -> void:
    draw_rect(Rect2(0,0,1280,720), Color("#090b16"))
    for x in range(0, 1280, 64):
        draw_line(Vector2(x,120), Vector2(x,700), Color("#151b2d"), 1)
    for y in range(120, 701, 64):
        draw_line(Vector2(0,y), Vector2(1280,y), Color("#151b2d"), 1)
    draw_circle(Vector2(640,410), 245 + sin(time*2.0)*4, Color("#101a30"))
    draw_arc(Vector2(640,410), 245, 0, TAU, 96, Color("#2a6b87"), 3)

    for e in enemies:
        var enemy_frame := int(floor(time * 6.0)) % 4
        draw_texture_rect_region(enemy_sprite, Rect2(e.pos - Vector2(32,32), Vector2(64,64)), Rect2(enemy_frame * 64, 0, 64, 64))
        draw_rect(Rect2(e.pos + Vector2(-25,-38), Vector2(50,5)), Color("#25101a"))
        draw_rect(Rect2(e.pos + Vector2(-25,-38), Vector2(50*clamp(e.hp/100.0,0,1),5)), Color("#ff7d8f"))

    var c := CharacterDB.get_character(active_character)
    var frame := int(floor(time * 8.0)) % 4
    draw_texture_rect_region(character_sprites[active_character], Rect2(player_pos - Vector2(48,48), Vector2(96,96)), Rect2(frame * 96, 0, 96, 96))
    if attack_flash > 0:
        draw_arc(player_pos, 85 + (1.0-attack_flash)*25, -0.8, 0.8, 32, c.color, 8)
    if skill_flash > 0:
        draw_circle(player_pos, 145 + (1.0-skill_flash)*55, Color(c.color, 0.18), false, 8)

    for p in particles:
        draw_circle(p.pos, 4 + p.life*5, p.color)
