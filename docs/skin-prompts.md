# Future Infantry skin: tiles and AI prompts

All files are in `art/skin_work/` (git-ignored: they are cut from the game's
art). Make them with:

```
python -I tools/skin_tiles.py cut     # soldier tiles + view_body_stock.png
python -I tools/skin_tiles.py guns    # rifle tile + side views
```

## What to edit

| File | What it paints | Notes |
|---|---|---|
| `torso/torso_05.png` | the plate carrier, pouches, belt, shoulder pads | the main job; 1046×1320 |
| `helmet/helmet_02.png` | helmet shell, cover, NVG mount, comms cups | |
| `helmet/helmet_03.png` | the helmet on looks 3 and 5 (separate helmet model) | give it the same treatment as helmet_02 |
| `guns/rifle.png` | every US rifle: the carbine (our M8 and MCX Rattler) and the marksman rifle with scope (our M7) | one tile, but up to three different textures (below) |

Each tile has a **`_context.png`**: the tile, its UV layout and the 3D
view side by side. **Give the model the context sheet as a reference image
and the tile as the image to edit.** Image models do much better when they
can see that the tile is a texture atlas wrapped onto a soldier or gun.

The M250 needs no texture. It is drawn on the game's PKM model, which has
only flat colours, and the mod already recolours it (`skin.recolor` in
`balance.json`): coyote polymer furniture and a black ammo pouch. It needs a
model of its own to look like an M250.

## Saving and checking

| Save as | Becomes |
|---|---|
| `torso/torso_05_edit.png`, `helmet/helmet_02_edit.png`, ... | `textures/future_soldier_atlas.png`: every man's body |
| `guns/rifle_edit.png` | `textures/future_rifle_atlas.png`: every rifle of ours |
| `guns/rifle_M8_edit.png` / `rifle_M7_edit.png` / `rifle_MCX_edit.png` | one weapon only (wins over `rifle_edit.png`) |

Keep each edit **exactly the size of the tile**. Then run:

```
python -I tools/skin_tiles.py paste        # soldier
python -I tools/skin_tiles.py paste_guns   # rifles
```

Open `view_body_edit.png` and `guns/view_<weapon>_edit.png` to see the
result on the model before starting the game. In game, F9 → Reload Mods
picks up the new files.

**There is a test edit in place:** `torso/torso_05_edit.png` is a green tint
over the plate carrier. Buy a squad: if their vests are green, the skin
works. Then replace that file with your real edit.

## Which tool

- **Changing colour or material** (coyote, ranger green, black): a plain
  colour adjustment inside the mask (Photoshop Hue/Saturation or Colour
  Balance, with the `_mask.png` as a selection) is faster and keeps the
  detail. AI tends to redraw what it recolours.
- **Adding things** (IR flag and unit patches, cable runs, a battery pack,
  helmet tape, rail covers, two-tone paint): inpainting with the mask
  (Photoshop Generative Fill, Flux Fill, SDXL inpainting), or ChatGPT / Gemini
  image edit with the context sheet attached.
- Things wider than about 10 px on the tile still read in game. A soldier
  is about 45 px tall on screen, so think bold blocks, not small print.

## Prompts

Start every prompt with this block, then add one of the specific ones:

> This image is a **UV texture atlas** for a low-poly game model (see the
> reference sheet: the tile, its UV layout, and the model it wraps). Edit it
> **as a texture**: keep every shape, edge, seam and position exactly where
> it is, same size, flat and evenly lit, **no shadows, no highlights, no
> perspective, no new objects drawn in 3D**. Change only colours, materials
> and printed detail, inside the existing shapes.

**Plate carrier** (`torso_05`)
> Re-texture the plate carrier, pouches and belt as a 2030s US Army
> soldier's kit: a slim plate carrier in Ranger Green (#4B5320 to #5A5E3A)
> with laser-cut MOLLE slots, coyote-brown (#81613C) pouches, black buckles
> and cable runs, a small IR US flag patch (subdued, reversed field) on the
> front and a grey unit patch. Matte nylon, slightly worn edges, no dirt
> splashes. Keep the OCP/MultiCam uniform areas unchanged.

**Helmet** (`helmet_02`, `helmet_03`)
> Re-texture the helmet as a next-generation US Army ballistic helmet: a
> smooth coyote-tan (#8B7355) shell with a matte finish, a black NVG
> mounting shroud on the front, black side rails, a grey-green comms headset
> cup, a small IR identification square patch on the back, and a black
> battery-pack pouch at the rear. Thin black edge trim. No helmet cover
> netting.

**M7 rifle** (`rifle_M7_edit.png`: the marksman model)
> Re-texture as a SIG M7 rifle: coyote-tan / flat dark earth (#9C8461)
> receiver, handguard and stock, a black barrel and black muzzle area (a
> suppressor will be fitted there), a black optic with a coyote-tan body
> (XM157 fire control), black grip and magazine with tan witness marks.
> Clean matte Cerakote, light edge wear in silver.

**M8 carbine** (`rifle_M8_edit.png`: the carbine model)
> Re-texture as a short 6.8 mm carbine in two-tone: flat-dark-earth
> (#9C8461) handguard and stock, black receiver, black barrel and muzzle,
> black magazine. Matte Cerakote, light silver edge wear.

**MCX Rattler** (`rifle_MCX_edit.png`: the carbine model)
> Re-texture as a compact SIG MCX Rattler PDW: all black anodised aluminium
> with a slightly blue-grey sheen, black polymer grip and folded-stock
> areas, a black muzzle, and a small red-dot optic. Clean, very little wear.

Exact colours (Ranger Green, coyote, OCP) differ in sunlight. Keep them a
little lighter than real life, because the game's lighting darkens
everything.

## Beyond textures

Textures can only recolour the game's two rifle models (an M4 carbine and
an M4 with scope) and the PKM. Real M7, M250, Rattler and PGS shapes need
models of their own. The gear dump (PgUp) showed how weapons are carried: a
`Rifle` node on the skeleton, placed each frame by the game's pose script,
with the gun model and `Butt`, `GripC`, `GripL`, `GripR`, `GripF` and
`Muzzle` markers under it. A new model can replace the mesh under that node
and keep the markers, so the hands and muzzle flash still line up.
