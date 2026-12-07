# Texture workflow: editing the rifleman with AI image tools

## How the game textures a US soldier

The material is `ShaderMaterial` with `res://shaders/soldier_blood.gdshader`:
- `albedo_tex` = **`west_mc_atlas.png`** (2048×2560): the only colour texture.
- `detail_mask_tex` = `west_mc_squad_tape_worn.png`: where squad-colour tape
  goes, tinted by `detail_albedo_tex`.
- No normal map (`use_normal = false`), flat roughness 0.78, metallic 0.

So **one PNG decides the look**. The game doesn't need recompiling: our mod
duplicates the material on *our* squad's soldiers and sets
`albedo_tex = api.load_texture("textures/future_soldier_atlas.png")`.
Normal riflemen are untouched.

The rifle (`blue_ac`) uses `blue_ac_atlas.png` (2048×1024) the same way.

## Files (`art/reference/`, git-ignored game assets)

| File | Use |
|---|---|
| `textures/west_mc_atlas.png` | the image you edit (keep an untouched copy) |
| `uv/us_body_regions.png` | atlas with islands tinted by body part (head, hands, arms, torso, legs, boots) |
| `uv/us_body_wire.png` | atlas with the UV wireframe: shows island edges you must not cross |
| `uv/us_body_mask_<part>.png` | white-on-black masks per body part: use as **inpainting masks** |
| `uv/us_rifle_wire.png` | rifle UV wireframe over `blue_ac_atlas.png` |

Regenerate for any model with
`python -I tools/uv_layout.py <model.glb> <mesh_index> <atlas.png> <out_prefix>`.

## Atlas layout (US body `mc_3`)

The atlas packs **all five US looks** (`mc_1..mc_5`) in tiles. A given
look uses only some of the tiles; the rest belong to other looks.

- **Top row:** shirt and sleeves (arms), faces, trousers (legs, large tile
  at right).
- **Middle row:** vest and pouch gear tiles in colour variants; the
  yellow-tinted tile is helmet and head gear.
- **Lower rows:** more gear colour variants (tan, grey, green, black).

Edit the tiles your look uses (see `us_body_regions.png`). Because looks
share the atlas, you can either re-skin one look or give every look the
same treatment.

## The method (AI inpainting that won't break in game)

1. **Crop a tile**, e.g. the 512×512 vest tile, from `west_mc_atlas.png`,
   along with the same crop of the matching mask.
2. **Shrink the mask by ~6–8 px** so the edit stays inside UV islands. Edits
   that cross an island edge show up as seams on the 3D model.
3. **Inpaint** with an image model that supports masks: Flux Fill, SDXL
   inpainting, Photoshop Generative Fill, or ChatGPT/Gemini image edit with
   the mask described. Prompt for *flat, unlit, top-down texture, no
   shadows, no perspective*, and say what to add. Good small changes:
   - an IR US flag patch or unit patch on the shoulder tile
   - a coyote/ranger-green plate carrier recolour
   - an M7-era pouch colour scheme
   - IR glint tape, cable runs, or a battery-pack panel on the vest
4. **Paste the crop back** at the exact pixel offset with no resizing. Keep
   the full atlas at 2048×2560.
5. **Check in 3D** before the game: in Blender, import
   `us_rifleman_rigged.glb`, swap the image for your edited atlas, and
   orbit the model. Look for seams, stretched decals, mirrored text (UV
   islands may be mirrored, so text patches can come out backwards), and
   detail too fine to read at ~45 px on screen.
6. **In game:** the mod loads the PNG at runtime, so hot-reload (F9 → Reload
   Mods) after each edit.

### Limits of texture-only edits
- **Textures can't change shape.** A visor, an M7 suppressor, a different
  helmet, antennas or the squad drone need **geometry**, made in Blender on
  the reference rig. AI can still texture those new parts afterwards.
- **No lighting in the image.** AI tends to paint shadows and highlights.
  The game lights the model itself, so baked lighting looks wrong; ask for
  flat albedo.
- **Fine detail disappears.** At normal zoom a soldier is ~45 px tall, so
  favour bold colour blocks, high-contrast tape and patches.

## Distribution note
These atlases are the developer's work. Editing them for personal use is
fine. Before publishing a modified atlas on Nexus, check RBGames' modding
stance or the Nexus page rules. Many games allow it for mods; some don't.
Making our own model and texture (Phase 5 of the plan) avoids the issue
entirely.
