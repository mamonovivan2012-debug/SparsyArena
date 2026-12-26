# Sparsy Arena

PC-only Godot 4.x prototype: arena combat + Sparli currency + Sparsy gacha + character cards + animated sprite sheets + procedural music.

## Controls
- WASD / arrows — move
- Space — basic attack
- Q — skill
- G — gacha
- Enter — 1 pull in gacha
- F — 10 pulls in gacha
- C — character card
- 1 / 2 / 3 — switch owned characters
- Esc — close panels

## Current content
- Astra — 6★ Duelist
- Riven — 5★ Berserker
- Mira — 5★ Mage
- Volt — 4★ Ranger
- Sprite sheets: 4 animation frames per character
- Animated slime enemy sprite sheet
- 3★–6★ weapons and 4★–6★ characters
- Pity: 10 pulls guarantees 4★+, 60 guarantees 5★+, 90 guarantees 6★ character
- Procedural arena VFX and music

## Windows build
GitHub Actions includes `.github/workflows/windows-build.yml`. Push to `main` or run the workflow manually; the Windows `.zip` appears as a workflow artifact.

The local project itself is source code. To get the Windows build from GitHub Actions, download the `SparsyArena-Windows` artifact from the completed workflow run.
