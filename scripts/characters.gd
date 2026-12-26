class_name CharacterDB

const CHARACTERS := {
    "Astra": {
        "rarity": 6, "role": "Duelist", "color": Color("#75d9ff"),
        "hp": 145, "speed": 260.0, "attack": 28, "skill_cd": 4.0,
        "story": "A comet-born arena duelist who turns rhythm into momentum.",
        "skills": ["Starstep", "Comet Break"]
    },
    "Riven": {
        "rarity": 5, "role": "Berserker", "color": Color("#ff6f91"),
        "hp": 190, "speed": 205.0, "attack": 38, "skill_cd": 6.0,
        "story": "A fearless breaker who fights harder whenever the beat gets louder.",
        "skills": ["Overdrive", "Crimson Crash"]
    },
    "Mira": {
        "rarity": 5, "role": "Mage", "color": Color("#b58cff"),
        "hp": 120, "speed": 225.0, "attack": 24, "skill_cd": 5.0,
        "story": "A stage magician whose spectral notes become weapons.",
        "skills": ["Echo Orb", "Prism Rain"]
    },
    "Volt": {
        "rarity": 4, "role": "Ranger", "color": Color("#ffd45c"),
        "hp": 110, "speed": 285.0, "attack": 21, "skill_cd": 4.5,
        "story": "A lightning-fast scout who never misses the downbeat.",
        "skills": ["Pulse Shot", "Thunder Lane"]
    }
}

static func get_character(id: String) -> Dictionary:
    return CHARACTERS.get(id, CHARACTERS["Astra"]).duplicate(true)

static func ids() -> Array:
    return CHARACTERS.keys()
