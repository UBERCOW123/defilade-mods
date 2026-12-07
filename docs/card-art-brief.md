# Card art brief: FUTURE INFANTRY buy card

The buy-menu card shows the stock rifleman picture until a custom image exists.
Drop the finished PNG at:

```
mods/future_soldier/art/future_infantry_card.png
```

Then press F9 → Reload Mods. The card picks the image up automatically
(`balance.json` → `squad.card_art`).

## 1. Get the source images

1. Launch a skirmish with the mod on and open the buy menu once.
2. The mod saves the game's own infantry card pictures to:

   ```
   mods/future_soldier/out/cards/
   ```

   - `shown_rifleman_card.png`: the exact image the rifleman card shows (best
     base)
   - `Assets_UI_cards_..._rifleman.png`, `..._gunner.png`,
     `..._marksman.png`: the faction card set
   - `Assets_UI_cards_..._sq_rifles.png`: the rifle-squad card, if this build
     has it (good base for a squad card)
   - `icon_infantry.png`: the small infantry icon

3. Note the source image's pixel size and keep the output **exactly the same
   size and aspect ratio**. The card is scaled to fit, but a matching size
   keeps it crisp.

The `out/` folder is git-ignored: these are game assets for reference only.

## 2. Image-edit prompt (subtle redesign)

Use an image-edit model (inpainting or image-to-image) with
`shown_rifleman_card.png` as the input. Keep changes subtle: the card must
still sit naturally next to the game's other cards.

**Prompt**

> Subtly edit this video-game unit card. Keep the exact composition, framing,
> camera angle, pose, silhouette, art style, brush texture, line weight,
> lighting and colour grading of the original illustration. Keep the
> background unchanged. Only update the soldier's equipment to a 2026 US Army
> next-generation infantryman:
> - Replace the rifle with a modern 6.8 mm rifle in coyote tan: flat-top
>   receiver, long slotted handguard, a tan cylindrical suppressor, a short
>   straight 20-round magazine, and a boxy digital fire-control scope on top.
> - Give the helmet a slim augmented-reality display: a thin dark visor or
>   eyepiece module at the brow with a faint cool-blue glint, a small
>   battery pack on the back of the helmet, and a short antenna.
> - Coyote-brown plate carrier; uniform in US OCP camouflage.
>
> Realistic, grounded military kit, not science fiction. Same resolution and
> aspect ratio as the input.

**Negative prompt**

> text, letters, numbers, logos, brand names, insignia, flags, watermark,
> extra people, extra limbs, changed pose, changed background, new scenery,
> sci-fi armour, power armour, neon, cyberpunk glow, holograms, photoreal
> render (if the original is painted), blurry, low detail

**Settings that usually work**
- Inpaint mask over **the rifle and the helmet only** (and the chest if the
  carrier changes). Leave the face, hands and background unmasked.
- Denoise / strength **0.35–0.5**. Higher values drift from the game's style.
- Make 4–8 variants and pick the one closest to the original's look.
- If the model adds text or a logo, mask that spot and inpaint again with
  "plain fabric" or "plain metal".

**Optional variant for a squad card** (from the `sq_rifles` image, if
present): use the same prompt, but say "update every soldier's equipment the
same way" and add "one soldier on the right carries a belt-fed light machine
gun with a short barrel, bipod and tan suppressor".

## 3. Checks before you use it

- It reads at card size (shrink it to ~140 px wide and look).
- Weapon shape: the M7/M8 has a magazine well with a short straight
  magazine, not a curved AK magazine or a drum.
- No readable text, logos or trademarks (SIG, Anduril and the like). The mod
  uses generic names.

## 4. Publishing note

An AI edit of the game's own card art is a derivative of the developer's
artwork. That's fine for personal use. Before publishing it on Nexus, check
the game's modding terms or ask the developer, or paint the card from
scratch using the exported image only as a size and style reference.
