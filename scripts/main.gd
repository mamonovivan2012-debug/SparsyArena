extends Node2D

var arena: ArenaController
var gacha: GachaSystem
var music: ArenaMusic
var title_font: Font
var message := ""
var message_time := 0.0
var show_gacha := false
var show_card := false
var results: Array = []
var owned := ["Astra", "Riven", "Mira"]
var active_index := 0
var ui := {}
var character_sprites := {
    "Astra": preload("res://assets/sprites/astra.svg"),
    "Riven": preload("res://assets/sprites/riven.svg"),
    "Mira": preload("res://assets/sprites/mira.svg"),
    "Volt": preload("res://assets/sprites/volt.svg")
}

func _ready() -> void:
    gacha = GachaSystem.new()
    arena = ArenaController.new()
    add_child(arena)
    arena.setup()
    arena.set_character(owned[0])
    arena.enemy_defeated.connect(_on_enemy_defeated)
    music = ArenaMusic.new()
    add_child(music)
    music.setup(self)
    queue_redraw()

func _process(delta: float) -> void:
    message_time = max(0.0, message_time-delta)
    if Input.is_key_pressed(KEY_G): show_gacha = true
    if Input.is_key_pressed(KEY_C): show_card = true
    if Input.is_key_pressed(KEY_ESCAPE):
        show_gacha = false
        show_card = false
    if Input.is_key_pressed(KEY_1): _switch_character(0)
    if Input.is_key_pressed(KEY_2): _switch_character(1)
    if Input.is_key_pressed(KEY_3): _switch_character(2)
    if Input.is_key_pressed(KEY_ENTER) and show_gacha:
        _pull(1)
    if Input.is_key_pressed(KEY_F) and show_gacha:
        _pull(10)
    queue_redraw()

func _on_enemy_defeated(amount: int) -> void:
    gacha.add_sparli(amount)
    message = "+%d Sparli" % amount
    message_time = 1.0

func _switch_character(i: int) -> void:
    if i < owned.size():
        active_index = i
        arena.set_character(owned[i])
        show_card = true

func _pull(count: int) -> void:
    if not gacha.can_pull(count):
        message = "Not enough Sparli!"
        message_time = 1.5
        return
    results = gacha.pull(count)
    for r in results:
        if r.type == "Character" and not owned.has(r.name):
            owned.append(r.name)
    message = "SPARSY x%d — %d result(s)" % [count, results.size()]
    message_time = 2.0

func _draw() -> void:
    draw_rect(Rect2(0,0,1280,92), Color("#0c1020"))
    draw_string(ThemeDB.fallback_font, Vector2(32,42), "SPARSY ARENA", HORIZONTAL_ALIGNMENT_LEFT, -1, 28, Color("#e9f4ff"))
    draw_string(ThemeDB.fallback_font, Vector2(32,70), "WASD • SPACE attack • Q skill • G gacha • C card", HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color("#8da2bf"))
    draw_string(ThemeDB.fallback_font, Vector2(1030,45), "SPARLI  %d" % gacha.sparli, HORIZONTAL_ALIGNMENT_LEFT, -1, 20, Color("#ffd45c"))
    draw_string(ThemeDB.fallback_font, Vector2(1030,70), "Pity 4★ %d/10 • 5★ %d/60 • 6★ %d/90" % [gacha.pity_4,gacha.pity_5,gacha.pity_6_character], HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color("#9cb2d1"))

    if message_time > 0:
        draw_string(ThemeDB.fallback_font, Vector2(520,115), message, HORIZONTAL_ALIGNMENT_CENTER, 260, 20, Color("#ffffff"))

    if show_gacha:
        _draw_panel(Rect2(300,145,680,500), "SPARSY • GACHA")
        draw_string(ThemeDB.fallback_font, Vector2(335,205), "ENTER = 1 spin (100 Sparli)    F = 10 spins", HORIZONTAL_ALIGNMENT_LEFT,-1,18,Color("#d9e7ff"))
        draw_string(ThemeDB.fallback_font, Vector2(335,240), "Guaranteed: 4★ every 10 pulls • 5★ every 60 • 6★ character every 90", HORIZONTAL_ALIGNMENT_LEFT,-1,14,Color("#91a9c8"))
        var y := 285.0
        for r in results.slice(max(0,results.size()-8), results.size()):
            var col := Color("#ffd45c") if r.rarity >= 5 else Color("#b6c8dd")
            draw_string(ThemeDB.fallback_font, Vector2(350,y), "%d★  %s  — %s" % [r.rarity,r.type,r.name], HORIZONTAL_ALIGNMENT_LEFT,-1,18,col)
            y += 38

    if show_card:
        var c := CharacterDB.get_character(owned[active_index])
        _draw_panel(Rect2(835,160,400,430), "CHARACTER CARD")
        draw_texture_rect_region(character_sprites[owned[active_index]], Rect2(973,183,124,124), Rect2(0,0,96,96))
        draw_string(ThemeDB.fallback_font, Vector2(920,340), "%d★ %s" % [c.rarity,owned[active_index]], HORIZONTAL_ALIGNMENT_LEFT,-1,26,c.color)
        draw_string(ThemeDB.fallback_font, Vector2(920,370), c.role, HORIZONTAL_ALIGNMENT_LEFT,-1,16,Color("#b7c8e3"))
        draw_string(ThemeDB.fallback_font, Vector2(865,410), c.story, HORIZONTAL_ALIGNMENT_LEFT,340,15,Color("#e0e8f5"))
        draw_string(ThemeDB.fallback_font, Vector2(865,480), "Skills:", HORIZONTAL_ALIGNMENT_LEFT,-1,16,Color("#ffffff"))
        draw_string(ThemeDB.fallback_font, Vector2(865,510), "• %s" % c.skills[0], HORIZONTAL_ALIGNMENT_LEFT,-1,15,c.color)
        draw_string(ThemeDB.fallback_font, Vector2(865,540), "• %s" % c.skills[1], HORIZONTAL_ALIGNMENT_LEFT,-1,15,c.color)
        draw_string(ThemeDB.fallback_font, Vector2(865,570), "1/2/3 switch • C close", HORIZONTAL_ALIGNMENT_LEFT,-1,13,Color("#8196b5"))

func _draw_panel(rect: Rect2, heading: String) -> void:
    draw_rect(rect, Color("#11182b",0.97), true)
    draw_rect(rect, Color("#3b577e"), false, 2)
    draw_string(ThemeDB.fallback_font, rect.position+Vector2(28,42), heading, HORIZONTAL_ALIGNMENT_LEFT,-1,26,Color("#eef6ff"))
