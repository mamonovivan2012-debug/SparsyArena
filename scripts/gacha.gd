class_name GachaSystem

var sparli: int = 1200
var pity_4 := 0
var pity_5 := 0
var pity_6_character := 0
var rng := RandomNumberGenerator.new()

const COST := 100

func _init() -> void:
    rng.randomize()

func can_pull(count: int) -> bool:
    return sparli >= COST * count

func pull(count: int) -> Array:
    if not can_pull(count):
        return []
    sparli -= COST * count
    var results: Array = []
    for i in count:
        results.append(_single_pull())
    return results

func _single_pull() -> Dictionary:
    pity_4 += 1
    pity_5 += 1
    pity_6_character += 1

    var rarity := 3
    var kind := "Weapon"

    if pity_6_character >= 90:
        rarity = 6
        kind = "Character"
    elif pity_5 >= 60:
        rarity = 5
        kind = "Character" if rng.randf() < 0.65 else "Weapon"
    elif pity_4 >= 10:
        rarity = 4
        kind = "Character" if rng.randf() < 0.70 else "Weapon"
    else:
        var roll := rng.randf()
        if roll < 0.02:
            rarity = 6
            kind = "Character"
        elif roll < 0.08:
            rarity = 5
            kind = "Character" if rng.randf() < 0.65 else "Weapon"
        elif roll < 0.28:
            rarity = 4
            kind = "Character" if rng.randf() < 0.70 else "Weapon"

    if rarity >= 5:
        pity_5 = 0
    if rarity >= 4:
        pity_4 = 0
    if rarity == 6 and kind == "Character":
        pity_6_character = 0

    if kind == "Character":
        var ids := CharacterDB.ids()
        var id: String = ids[rng.randi_range(0, ids.size() - 1)]
        return {"type":"Character", "rarity":rarity, "name":id}
    return {"type":"Weapon", "rarity":rarity, "name":"Weapon Core %s★" % rarity}

func add_sparli(amount: int) -> void:
    sparli += amount
