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
| `guns/rifle_M8.png` | **the M8 with its XM157 optic**, drawn on the game's scoped rifle model | the one to do first; 1029×1018 |
| `guns/rifle.png` | the same tile, for an edit shared by every rifle of ours | only if you want one texture for all |

The M8 now uses the game's **scoped** rifle model in place of the bare
carbine (`skin.model_swap` in `balance.json`), so its optic is a real 3D
scope. The MCX keeps the carbine model.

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

Your `helmet_02` and `torso_05` edits are in. The image tool changed their
proportions slightly, so `paste` was preceded by an alignment step (the
edits were scaled and shifted to match the tile's edges). If a new edit
comes back a different shape, send it over and it gets the same treatment.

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

**M8 with optic** (`rifle_M8_edit.png`)

Some image tools refuse anything that names or shows a firearm. Give them
`guns/rifle_M8_context_plain.png` (tile + UV layout only, no 3D view) as the
reference, `guns/rifle_M8.png` as the image to edit, and this wording:

> This is a flat texture sheet for a low-poly video game prop (a piece of
> equipment). Recolour it only: keep every shape, edge and position exactly
> where it is, same size, no shadows or lighting, nothing new drawn in 3D.
> Make the long main body and the rear section a matte sand / flat dark
> earth colour (#9C8461), with the long thin front tube and its tip matte
> black. The small rectangular box on top (the sight unit) is a tan housing
> (#8F7A5A) with black end caps and a dark blue-grey glass lens. The hand
> grip and the curved box underneath are black polymer with a faint tan
> stripe. Smooth ceramic-paint finish with light silver wear only on the
> sharpest edges. Keep the palette strips (thin bars of solid colour) as
> solid colours, just shifted to the new scheme.

If that still gets refused, do it by hand: open `rifle_M8.png` with
`rifle_M8_mask.png` as the selection and use Colour Balance / Hue-Saturation
towards #9C8461. That is 5 minutes and looks the same at game distance.

The MCX can share it (`rifle_edit.png`) or get an all-black version later
(`rifle_MCX_edit.png`, same wording with "all matte black anodised").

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
