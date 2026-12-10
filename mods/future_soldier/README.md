# Future Infantry

*A Defilade mod (version 0.4) that adds a buyable US rifle squad from the
late 2020s: 6.8 mm weapons, smart rifle optics, and a networked AR helmet
display that shares one picture of the battlefield between every man.*

> Requires **DefiladeSE**. For single-player and agreed co-op. The mod
> switches itself off in online matches.

---

## What it is

The US Army is rebuilding the infantry squad around three ideas: a heavier
6.8 mm cartridge that hits harder and reaches further, rifle optics that work
out the shot for you, and helmets that link every soldier, drone and sensor
into one shared view. This mod puts that squad into Defilade.

It aims to be **realistic about what the kit can and can't do**. The squad is
deadlier and better informed than a standard rifle squad. It is not
superhuman: it moves at normal infantry speed, carries less ammunition, costs
far more, and can only show you enemies that someone or something has actually
detected.

---

## The squad

Nine men, deployed together as one squad.

| Role | Men | Weapon | Job |
| --- | --- | --- | --- |
| Automatic riflemen | 2 | **M250** | Covering fire. Keep the enemy's heads down on the main front; first onto overwatch posts. |
| Riflemen (pushers) | 3 | **M8 carbine** | Fight at close and medium range; the men who move forward. |
| Riflemen (long range) | 2 | **M7 rifle** | Precise, aimed fire at range; switch to full auto when the enemy gets close. |
| Grenadier | 1 | **PGS precision launcher + M18 pistol** | Airbursts over trenches and men kept behind cover, bursts inside buildings through the wall, breaches walls, shoots down helicopters and closing drones. 36 rounds in 3-round mags; see [The grenadier](#the-grenadier). |
| AT drone operator | 1 | **M8 carbine** | Three heat-homing anti-vehicle drones, launched from cover at vehicles the datalink has spotted (see below). |

Every weapon is suppressed (see [Suppressors](#suppressors)).

### Unit types

Each role is its own unit type, defined once in `balance.json` → `types` and
read by every part of the mod (`lib/types.gd`). A type gives:

| Type | Title / tag in the game UI | Built on (game kind) | Weapon | Gun model |
| --- | --- | --- | --- | --- |
| `gunner` | AUTORIFLEMAN / AR | gunner | M250 | `models/m250.json` |
| `pusher` | ASSAULTER / ASL | rifleman | M8 | `models/m8.json` (holo sight + magnifier) |
| `rifle` | SQD MARKSMAN / SDM | marksman | M7 | `models/m7.json` (M157 fire control) |
| `grenadier` | GRENADIER / GRN | rifleman | PGS + M18 | `models/pgs.json` |
| `at_drone` | AT DRONE OP / ATD | rifleman | M8 | `models/m8.json` |

The game decides a great deal by a soldier's kind (AI, animation, the buy
menu), so each type is built on one of the game's kinds. It is a clone of
that kind's class, not a new kind number the game has never heard of. On top
of that kind it has its own stats and weapon (`lib/boost.gd`), kit and gun
model (`lib/skin.gd`), and role in squad moves (`base_of_fire`, `rank` in
`lib/posture.gd`). It also has its own identity in the game's UI
(`lib/role_ui.gd`): its title and tag replace the kind's in the unit panel,
roster rows and squad pips, and its card is his photo. `squad.roles` lists
the nine men by type, and the kinds sent to the game come from it.

The gun models come from `tools/gun_mesh.py`. It takes image-to-3D meshes of
the real weapons (`art/reference/guns`), registers each one on its photo,
cuts away slings and bipod legs, aligns grip and bore to the game's gun, and
colours it from the photo. The cards come from `tools/type_cards.py`, which
draws the type's gun onto the stock card of its kind. Neither the models nor
the cards are in git (their sources are reference material and game art), so
run both tools after cloning.

**Cost:** 520 (a standard nine-man squad bought one rifleman at a time comes
to about 300). There is no limit on how many Future Infantry squads you
field (v0.14; `squad.max_active` in balance.json sets one, 0 = none).

### Buying them

**FUTURE INFANTRY** has its own card in the buy menu's **Infantry** tab.

- **Unlocking:** it unlocks the same way as the marksman: you need research
  and a barracks. While locked, the card shows the game's own reason.
- **Training:** buying starts a **45-second training** at the barracks. A
  progress bar on the card shows how long is left; then the squad walks out
  from your base. Training pauses if you lose the barracks or the research.
- **Queueing and cancelling:** you can queue several squads.
  **Right-click** the card to cancel the last one in the queue for a full
  refund.
- **On the card:** it looks and behaves like the game's own cards: price
  and squad size along the top, the name at the bottom, and the game's
  training clock while a squad trains. The card has its own art of the
  squad in their future kit. Hover over it to see how many squads you have
  out or in training; with a limit set it shows e.g. 1/3 and the card says
  so at the limit.
- **Ready to command:** the squad arrives formed, with its own callsign,
  like any squad you create yourself. You can disband, merge or regroup
  Future Infantry soldiers freely: each man keeps his datalink helmet, his
  weapon and his name whichever squad he is in.

### Names

Future Infantry soldiers get their own names, in the same style as the game's
soldiers (FIRST LAST), from name lists kept apart from the regular US troops.
That way you can tell them apart on squad cards, in the dossier and in radio
chatter.

- **The first squad's lead rifleman is REX** and its M250 gunner is
  **BRUCE**. (The game has no separate commander; REX is the first carbine
  rifleman.)
- Later squads get their own lead and gunner names (DUKE and HANK, then
  COLE and BUCK...). No two men share a surname in one match.
- Every man keeps the game's normal role icon (rifleman, marksman, gunner),
  so the squad cards read like any other squad.

---

## The weapons

All three fire the same **6.8×51 mm** cartridge, which replaces the
5.56 mm round US troops have used since the 1960s. It hits harder and keeps
its energy further out, but it kicks more, weighs more, and a soldier carries
fewer rounds of it.

| | Stock rifle (5.56 mm) | M8 carbine | M7 rifle | M250 |
| --- | --- | --- | --- | --- |
| Hit (damage) | 15 | 24 | 30 | 27 |
| Rate of fire | fast | a bit slower | slow, aimed (fast when close) | very fast |
| Magazine | 30 | 20 | 20 | 100-round belt |
| Preferred range | ~15 m | ~20 m | ~45 m | ~40 m |

- **M8 carbine.** A shorter, lighter version of the M7, made after soldiers
  said the full rifle was too long and heavy. It replaces the M4 carbine. In
  the mod it's the squad's main gun, and it prefers targets close in.
- **M7 rifle.** The full-length Next Generation Squad Weapon rifle. In the mod
  it fires slow, deliberate shots at range. When its target comes within about
  25 m, the shooter switches to full auto.
- **M250.** The belt-fed automatic rifle replacing the M249 SAW. In the mod
  it's the squad's base of fire: long bursts, heavy suppression, and it stays
  on the main threat instead of being pulled onto side targets.

### Range and accuracy from real-world data

Two real-world effects are kept apart.

**The gun.** Each 6.8 mm weapon's effective range is compared with the real
5.56 mm weapon the game's stock soldier stands for. If the gun reaches 1.5
times as far, its aim spread is two-thirds of the stock spread, so it has the
same hit odds at 1.5 times the distance.

| | 6.8 mm effective range | 5.56 mm counterpart | Gun ratio |
| --- | --- | --- | --- |
| **M8** (10.5 in) | 250–600 m (425 m) | Stock rifleman = M4A1, 350–500 m (425 m). Against the Mk18 CQBR (100–300 m) the M8 is ×2.1, but the Mk18 itself is ×0.47 of an M4. | ×1.0 |
| **M7** (13 in) | 600–700 m (650 m) | M4A1, 350–500 m (425 m) | ×1.53 |
| **M250** (17.5 in) | 800–1,000 m (900 m) | M249 SAW, 600–800 m (700 m) | ×1.29 |

**The optic.** Every weapon carries the **M157 fire control** (Vortex). Its
laser rangefinder is rated to 1,000 m, while an ACOG is reliable to about
600 m (800 m at most, and very hard). So spotting range is **×1.67** the
stock. The ballistic computer removes range-estimation misses, so aim spread
is a further **×0.7**. That figure is an estimate: no published number exists.

| | Spotting range | Aim spread |
| --- | --- | --- |
| M8 | 107 m (stock rifleman 64 m) | 0.70 (stock 1.0) |
| M7 | 107 m | 0.46 |
| M250 | 173 m (stock gunner 104 m) | 1.01 (stock 1.85) |

The game's distances are compressed (the stock rifleman spots at about 64 m),
so these are ratios, not real metres. Maximum ballistic range (about
×1.0–1.3) isn't used: the game models aim spread and spotting, not bullet
drop. The figures live in `balance.json` under each weapon's `_real` block
and `boost.optic`. Set `boost.use_real_ranges` to `false` to turn them off.

### Smart optic (XM157 fire control)

The M157's range and accuracy effects are in the tables above. On top of
that, training and the optic **settle onto a target faster** and **halve
felt recoil**.

---

## The datalink

Every man in the squad wears an AR combat helmet linked to a shared network.
What one soldier sees, the whole squad knows.

**How enemies get onto the datalink:**
- **Eyes.** Any squad member with a clear line of sight to an enemy within
  about 90 m. The helmet's sensors look all the way round, so this includes
  enemies to the sides and rear.
- **Drones.** Any friendly drone in the air (for example your recon team's
  drone) reports enemies within its view that it has a clear line of sight
  to. It cannot see through roofs or under thick cover.
- **Squad reports.** Anything the squad's own soldiers have spotted and
  called out the normal way.

**Live pings and last known positions.** A track is **live** while
something has seen the enemy within the last second. That allows for a man
peeking out and ducking back. After that it becomes a **last known
position**: the network knows where he was, not where he is now. If nothing
sees him again for about six seconds, the track is dropped. The network
cannot see through walls by itself.

**The squad acts on it.** Everything on the datalink is passed straight to
the squad, so soldiers react to enemies they personally haven't seen yet.

**Vehicles.** Enemy vehicles and helicopters go onto the datalink the same
way: a squad member's clear line to the hull within about 150 m, or a
friendly drone's view. A spotted vehicle gets a red box through walls. The
box is faint when the track is old and orange while a strike drone is homing
on it. The track lasts about 20 seconds after the last sighting.

## The AT drone operator

The AT drone operator gives the squad reach against vehicles without exposing
anyone. He is a rifleman with the **M8 carbine** and fights like one. On top
of the rifle he carries **three** small anti-vehicle drones that home on a
vehicle's heat. They are the mod's own drones, not the game's FPV operator
(whose unlimited drones fly at infantry) and not a recon team's scout drone.

- **Only at a spotted vehicle.** He can only launch at an enemy vehicle or
  helicopter that is on the datalink and was seen in the last 10 seconds,
  within 250 m. A vehicle the datalink can't see is out of reach.
- **Only from cover.** Something solid has to stand between him and the
  target close to him: a wall, a ridge, a cover post or a roof. No tracked
  enemy may have a clear shot at him.
- **Three per operator, no resupply.** He flies one drone at a time.
  In **Auto** he picks the vehicle that matters most: helicopters and armour
  before light vehicles, armed before unarmed, close to the squad before far
  away. He never spends a drone on an unarmed truck and never sends two
  drones at one vehicle.
- **Your call.** Press **F7** with the cursor on an enemy vehicle to order a
  strike on it. The order waits up to 12 seconds for the rules to be met (for
  example, for him to reach cover), then lapses and says why.
- **Flight.** The drone climbs off his position, cruises about 20 m up at
  about 80 km/h, and leads a moving target. From about 45 m out it makes a
  steep top-attack dive onto the engine deck, or into a helicopter's
  airframe. Once launched it homes on the vehicle's heat and does not need
  the datalink. If the vehicle is destroyed first, it switches to another
  spotted vehicle within 40 m, or self-destructs. Its battery lasts 60 s.
- **Warhead.** Hits go through the game's own vehicle-damage entry
  (`take_blast`), so the game's armour model decides the result. The warhead
  is 150, scaled from the game's RPG-7 (100) by real penetration: a
  Javelin-class charge (~750 mm) against the PG-7VL (~500 mm). Men within a
  few metres of the blast are hurt too.

The tactics panel shows each operator's count and his next target, or why he
is holding: "not on Eagle Eye", "operator not in cover" or "out of reach".
The setting **AT drone operator** chooses Auto, Player orders only (F7) or
Off. **AT drone test mode** skips the spotted, cover and reach rules, for
trying the drone out.

## The Thunder UAV

A tilt-rotor VTOL drone that is the datalink's eye in the sky. It is the
mod's own aircraft (`lib/thunder.gd`, `lib/thunder_body.gd`), not one of the
game's helicopters, so no game AI flies or retargets it.

- **Buying:** a **THUNDER UAV** card in the buy menu's **Vehicles** tab
  (900, 40 s to prepare, up to 2, same unlock as the Apache). Right click
  cancels for a full refund. It parks at your nearest helipad, else at a base
  building.
- **Flying:** **F5** with the cursor on the ground sends the nearest
  airborne Thunder there, or launches a parked one. It lifts off with its
  props pointing up, tilts them forward as it speeds up, then flies a banked
  70 m orbit 30 m above that point (lower than the game camera's closest zoom, ~61 m, so it never vanishes when you zoom in). **F4** brings every Thunder home: it
  slows, tilts the props back up and lands vertically. It also comes home by
  itself when fuel runs low, and refuels on the ground.
- **Eagle Eye:** while airborne it is a UAV on the datalink with a 220 m
  camera. Enemies and vehicles it has a clear line down to go onto every
  Future Infantry man's display (green proof lines in the F8 view). Roofs and
  walls still block it.
- **Hellfires:** four in internal bays, two a side. In Auto it fires at the
  enemy vehicle that matters most within 45–235 m that it can see, or that is
  live on Eagle Eye. It needs a clear line to the target, because it guides
  the missile with its own laser: if it loses the line, the missile flies on
  to the last point it lased. **F3** orders a Hellfire on the vehicle under
  the cursor. One missile in the air per Thunder, 2.4 s between shots, and it
  rearms in 30 s on the ground. Flight and armour numbers are the game's own
  Hellfire's (armour 330 into the game's vehicle damage).
  It only fires once it has settled in its orbit (6 s), and auto never fires
  in the first 20 s after take-off. The belly door for the next round swings
  down while the laser is laid, and shuts after the missile drops.
  Auto Hellfires and auto AT drones don't double up: neither picks a vehicle
  the other already has a missile or drone on (orders still can), and the
  Eagle Eye vehicle mark shows "homing" for both.
- **Returning to station:** after an auto rearm or a damage run home it goes
  back to the point it was on. A player order cancels that: F4 / RECALL keeps
  it on the ground, and a new orbit point replaces the old one.
- **Without a squad:** a Thunder works on its own (own camera, own Hellfires)
  and its HUD line shows even with no Future Infantry in the field.
- **Selecting:** each Thunder gets a tile in the unit roster, after your
  vehicles, drawn like the game's own tiles: its silhouette, the number of
  Hellfires left, and a hull bar (an orange line under it when fuel runs
  low). The icon is `art/thunder_mark.png`, made by `tools/thunder_mark.py`
  from the model. The DATALINK text moves down under the roster. Click to
  select it (shift adds,
  double-click looks at it). While selected, right click on an enemy vehicle
  fires a Hellfire; right click anywhere else sends it there to orbit. Left
  click elsewhere, Esc, or picking a game unit deselects it.
- **Enemy fire:** enemies that see it shoot at it. MANPADS gunners fire
  homing SAMs (2 each, between 26 and 160 m, after a 2.4 s lock), rocket men
  fire RPGs when it's within 150 m, AA vehicles put flak round it, and MGs
  chip at it. The SAM flies like the game's own MANPADS (same boost,
  top speed, seeker cone and damage). It has 100 hp (a SAM does about 72,
  sometimes a one-shot crit; an RPG 60), smokes below half, heads home below
  40%, and crashes and blows up at 0. Settings → "Enemies shoot at the
  Thunder" turns this off.
- **Flares:** like the game's helicopters, it pops a salvo of 8 flares when
  an inbound SAM is 1.7 s out. Each flare in the missile's seeker cone has a
  one-in-three chance to pull it off, so a salvo usually saves it. 2 salvos a
  sortie (the HUD line shows `FL`), refilled on the ground with the Hellfires.

The model comes from `tools/thunder_mesh.py`, which orients an image-to-3D
mesh (`art/reference/vehicles/thunder.glb`) by its mirror symmetry, cuts the
two props off their nacelles so they can spin and tilt, and reduces it to
about 10k triangles. Like the gun models, the result is not in git: run the
tool after cloning. Size, speeds, orbit and sight are in `balance.json` →
`thunder`.

## The AR display

With the overlay on (**F6**), you see what the helmets see, drawn **through
walls and cover**:

- **Grey boxes** around each soldier the datalink knows about. Pick the
  style in Settings: **L corners** (brackets on the box corners), **Camera
  panel** (a flat outlined panel facing you) or **Box (original)**.
- **Blue stick-figure skeletons** on friendly soldiers: your Future Soldier
  squads and, by default, other friendly troops near them.
- **Red skeletons** on enemies with a live ping.
- **Faint boxes with a red X** where tracked enemies went down.
- **Stale tracks**: with Original detail, a faint red square and post at the
  last known position. With the sensor levels, faint red corners and a post
  where he was last seen, fading out. If he was moving in the open, a short
  line shows his last heading.
- **How long a stale track lasts** depends on where he was last seen: 6 s
  in the open, 20 s if he was still and right next to cover (a man behind a
  tree has nowhere else to go), 45 s inside a building, trench or post.
- **Orange spot reports** from the game's own friendly squads. Their
  riflemen have no Eagle Eye kit, so they only pass on *presence*. An
  occupied building, trench, bunker, tower, nest or outpost gets an orange
  box and an outline on the ground for 60 s. An enemy vehicle they have
  seen but our men haven't gets a thin orange wedge pointing at it from the
  man who called it in, for 20 s. Enemies they see in the open are not
  passed on.
- Soldiers too small on screen get the box only, no skeleton.

**Overlay detail** (Settings) sets how much the picture is allowed to know:

| Level | What you see |
| --- | --- |
| Original | Every live track and friendly gets the full skeleton in real time. |
| Sensor-graded | Each track is drawn as well as its source can see it. A helmet camera gives a 14-point pose skeleton (what pose-estimation software outputs). A squad's own contact is a dimmer pose that updates 5 times a second, like a radio net, and is extrapolated in between. A drone looking down gives only a box and a movement line. Units the camera cannot see get dashed box edges and dimmer limbs. |
| Sensor-limited (default) | Each track is drawn only as well as its sensor could really see it. A helmet camera gives a full pose skeleton up to about 50 m from the soldier who sees him, the torso only up to about 75 m, then a box. A squad's own contact (a report, not a picture) and a drone looking down give a box and a movement line; the Thunder's sensor ball gives a torso within 80 m. Friendlies outside Future Infantry have no sensor suit, so they show as a box and movement line (blue-force position). |
- **Orange skeletons** on enemies moving round the squad's flank, with orange
  lines showing which men have turned to deal with them.
- **Red silhouettes** on live-tracked enemies who are hidden behind a wall or roof,
  so you can see their body shape. Enemies in plain view keep their normal
  look.
- **A status line** at the top left: squads, men, live and last-known
  tracks, what is seeing them (eyes, drone, squad), drones linked, and flank
  alerts.

Enemies nobody has detected **do not appear**.

---

## Fire control

The datalink also coordinates the squad's shooting. The one rule: **a soldier
is never ordered to shoot at someone he can't see.** Information turns into
readiness, not into men aiming at walls.

- **Threat ranking.** Four times a second, every enemy on the datalink gets a
  threat score. It starts from his weapon: a machine gunner or rocket man
  scores higher than a rifleman. It goes up if he is aiming at one of our
  men, has just fired, can see several of us, is close, or is closing in. It
  goes down if he is reloading, pinned, or was last seen a few seconds ago.
  The display shows the top threat, for example *"TOP: GUNNER 34m on REX,
  firing"*.
- **Target matching.** Each soldier is matched to the enemy that is best for
  him to shoot, from the ones he can see. The score weighs the threat, the
  range for his weapon (M7s far, M8 carbines near), whether the enemy has
  just seen him, and how many teammates already cover that enemy. The M250
  gunner picks first. A soldier already in a firefight is only switched if
  the new target is clearly more dangerous (30% higher score), and never
  more often than every 1.5 seconds. That way nobody flips between targets.
- **Ambush on the ping.** A soldier with nothing to shoot points his rifle at
  the most dangerous enemy on the datalink (live, or seen in the last 3
  seconds). The watchers spread out over the threats, so the worst ones get
  the most rifles. He holds his aim there. When the enemy steps out of cover, he is already aimed
  and fires almost at once, instead of finding, turning and settling first.
- **Flank cover.** If the datalink picks up enemies closing in from the side
  or rear (more than 60° off the squad's main direction of fire, within
  70 m), up to three men cover each one. They come from the squad's fire
  team on that side, so the squad splits into a front team and a flank team.
  Men who can see the flanker engage him at once; the rest of the team aims
  at his position and waits for him to show. Men already in a firefight are
  not pulled off it, and the M250 gunner stays on the main front. The orange
  lines on the display show who is covering which flanker. You get an
  on-screen alert such as *"Datalink: flank LEFT, 42 m. 3 men cover it."*
- **After-action report.** When a firefight goes quiet for 15 seconds, the mod
  writes a report to `mods/future_soldier/out/aar/` and shows a one-line
  summary. The report covers:
  - enemies seen and killed, and our own men downed
  - how long it took from an enemy first showing on the datalink to the
    squad's first shot at him
  - how many shots came from men who were already aimed (ambush shots)
  - rounds fired and time spent pinned
  - target switches and wall shots

  The JSON file also has a line for every man and every enemy.
- **Casualties.** An enemy who goes down (dead, or wounded on the ground)
  drops off the datalink at once, so nobody wastes rounds on him. The display
  marks where he fell with a faint box and red X for 20 seconds.

The squad's own AI still does everything else it normally does: moving
between cover, peeking, grenades, bounding and suppressing.

---

## The grenadier

**v0.13 loadout.** The PGS launcher is his main weapon. His only other gun is
an **M18 pistol** (9 mm, 17-round mags, `weapons.M18`) for close quarters:
with a live enemy inside 12 m (`cqb_m`, also inside the launcher's minimum
range) he leaves the launcher to the pistol. Beyond that range the pistol
only fires slow single aimed shots, so he doesn't empty it at range; within
15 m it fires quick pairs. Its range follows the same real-ratio rule as the
rifles: ~50 m effective against the M4's 425 m. It rides in a drop-leg
holster on his right thigh (`skin.props.holster`). The MCX Rattler PDW he
carried in v0.12 is gone.

The grenadier is the squad's answer to enemies it can see but can't hit.
Rifles lose to defilade: men lying in a trench, behind a wall or at a window
only show themselves briefly. His laser-ranged airburst launcher reaches
about as far as the rifles and acts on what the datalink knows instead of
waiting for a clear shot. He's a precision tool used sparingly, not a mortar.

**When he fires.** All of these must hold:

- The datalink has the enemy (seen within the last 4 s, or up to 12 s if he
  was last seen in cover or a structure and has stayed there).
- He is worth a round: he is pinning our men, our rifles have fired at him in
  the last 12 s, or **he has stayed hidden too long**: no Future Infantry man
  has had a line to him for 8 s (`hidden_s`) while he is still tracked.
- No Future Infantry man has a line to him right now. Exception: a man in a
  building or post gets a round even when he shows at a window.
- The fire computer finds a burst point that works (it simulates the
  fragments against every enemy the datalink knows).
- **No friendly of any squad within 10 m of the burst point**, the burst at
  least 10 m from the grenadier, and no live enemy inside 12 m of him
  (pistol range).

**The fuze follows where the enemy is** (`datalink.structure_of`):

- **Building, bunker, tower, nest or pit: penetrate.** The round goes through
  the first wall or window on its way to him and the delay fuze bursts it
  1.2 m inside (`pen_past_m`), so the room takes the fragments the wall would
  have stopped. It leaves a small hole where it went in. If the wall it would
  hit is more than 6 m in front of him (`pen_depth_m`), that wall isn't his
  room's and he doesn't try. The fuze error is along the line: a short round
  goes off in the wall, a long one deeper in the room.
- **Trench, or held behind cover / hidden too long: airburst only.** Bursts
  at 1.2, 2.2 and 3.2 m over him (the highest clears a tall wall); never a
  contact burst on the cover itself.
- **In the open but unseen:** the best of airburst and contact burst.
- **Breach:** if nothing reaches and he is close behind a solid wall, a breach
  round into the wall so the rifles get a line.
- **Air defence (first priority):** enemy helicopters within 106 m and enemy
  drones closing within 35 m get an airburst at their lead point.

**Ammunition.** 36 rounds in **3-round magazines**: 3 in the launcher, a
4 s magazine change when it runs dry, and a part-empty magazine is topped up
after 8 s without a shot and with nobody close. 3 rounds are kept back for
aircraft. At most 3 rounds (one magazine) at one enemy, then that enemy is left
alone for 20 s; 1.5 s between rounds on the same man. He stops and lases for
0.8 s before each round, so he won't fire on the move. The tactics panel shows
his magazine and rounds (`PGS 2/3, 26 rds`).

**Grounded in real numbers.** Ranges follow an XM25-class launcher: about
500 m against single men and 700 m against groups, on the same scale as the
rifles (76 and 106 game metres). Blast size follows 40 mm HE, which has the
M67 hand grenade's 5 m kill radius, scaled to how the game's own grenades
behave in the probe recordings: hurt within 3 m, rare light fragments to 9 m.
His edge over a hand grenade is where the burst goes, not a bigger blast.
Every round is logged in the after-action report (`grenadier_rounds`): mode,
range, burst point, and each man nearby with distance, cover, lying or not,
damage and downed.

Turn him off with **Grenadier launcher** in Settings; the grenadier then fights
as a rifleman.

**How he looks.** With the Scripted or V3 skin set, he carries a PGS
launcher model (`models/pgs.json`, built from a GLB by `tools/pgs_mesh.py`) in
place of the rifle mesh. He also wears a coyote rucksack (`skin.props.ruck`),
with the radio moved onto it (`skin.props.back.role_shift`), and has no
suppressor. In the unit panel his title reads GRENADIER, his tag reads GRN, and
he has his own card (`art/grenadier_card.png`, made by `tools/grenadier_card.py`
from the rifleman card). The panel change is the **Own unit types in the game
UI** setting, which covers every type (see [Unit types](#unit-types)).

## Squad tactics

Four times a second, each soldier works out which known enemies have a
**clear line of fire** to him and are a danger to him: aiming at him, or
just fired his way. The squad acts on that.

- **Get down.** A soldier under fire in the open drops prone at once, as
  the enemy does. He no longer stands half-crouched taking hits.
- **Pinned behind cover: stay down.** Suppression that keeps a man in real
  cover is left alone. He isn't sent running into bullets.
- **Pinned in the open: move.** A pinned man with no cover from the
  shooters crawls away from the fire.
- **Counter the suppression, then unpin.** The enemies pinning or hitting
  our men get counter-fire from up to three soldiers with a clear line of
  fire, M250 first. Once every shooter on the pinned man is suppressed,
  quiet, or under our fire, his pin lifts and he moves to cover that
  protects him.
- **Squad fire plan.** Every soldier with a clear line from where he is to
  *any* live datalink enemy within reach joins in, not just the one enemy
  his own AI picked. Four times a second, men are matched to targets by
  threat and hit chance (closer is likelier; prone targets are harder).
  Enemies pinning or hitting our men come first, and the M250 takes the
  biggest threats. No enemy gets more than 3 shooters (4 if he's pinning
  someone). Each man fires aimed bursts at a steady pace for his weapon,
  using real rounds. A man whose own AI is already shooting at what it sees
  is left to it. A man low on ammo only fires at enemies pinning his
  teammates.
- **Keep the gun in the fight.** While enemies are live, the M250 gunner
  doesn't go out on rescues. The squad hands the casualty to someone else.
  Win the firefight first.
- **Steadier morale.** Training, cohesion and armour: despair builds at half
  the normal rate, so men are less likely to break and surrender.
- **Casualty drill.** When one of ours goes down, everyone who could shoot
  him is countered for 15 seconds, and so is anyone firing at his rescuer.
  Men bunched around him who aren't rescuing move to other cover.
- **Spacing.** Two soldiers closer than 3.5 m in a fight split up. One moves
  to other cover that has a view of the enemy.
- **Fire positions.** A soldier who can't see an enemy for 4 seconds while
  enemies are within reach moves to cover with a view, such as a window or
  a wall edge.

The display's status line shows how many men are exposed, how many are
pinned in the open, how many are giving counter-fire, and how many are
firing on the fire plan. Turn it all off
with the **Squad tactics** setting.

---

## Squad posture and the tactics panel

Select a Future Infantry squad and the **EAGLE EYE** panel appears on the left
of the screen. Drag its header to move it. Settings belong to the game squad:
two squads can run different postures, and merging them in the game's squad
UI gives them one shared setting (a squad split off keeps its old setting).

| Switch | Default | What the squad does |
| --- | --- | --- |
| **AUTO** | On | The squad picks its own posture. With a hold order and a building in view of the enemy it garrisons. If you move them to a spot within 70 m of the enemy, they go in and only the gun team takes high posts. Otherwise the gun team takes high posts if any see the enemy, and the rest take standoff posts. If two or more enemies are already within 35 m, it leaves the close fight to the game's AI. Under a game SUPPRESS, FLANK or ASSAULT order, see below. A choice is kept for at least 20 s. The switches below light up to show what it picked. |
| **OVERWATCH** | Off | The gun team (both M250s and both M7s) takes roof, upper-floor and window posts that see the most known enemies, preferring posts outside the enemy rifle's reach. |
| **STANDOFF** | Off | Every man takes a post at least 70 m from the nearest known enemy, outside the 5.56 rifle's reach and inside ours. Good for pushing on and encircling trenches. |
| **GARRISON** | Off | The whole squad moves into the building that sees the most known enemies, guns at the best windows first, and keeps that building for 90 s. Good for holding a point. |
| **SMOKE MOVES** | On | The squad throws a smoke screen only when a move would cost men: the men are pinned or heavily suppressed, or the ground they must cross is seen by an enemy within 55 m. Only a pinned man waits for the smoke; everyone else keeps moving. At most one screen every 40 s. Also covers your own move orders. |

Clicking a posture switches AUTO off; clicking AUTO clears the manual ones.
A man keeps his post for at least 25 s and only moves for a clearly better one.

Why: in the 7 December fights, men the player put on a roof fired 41% more
rounds per minute and were lost at half the rate of men on the ground. Without
that, every man stayed at ground level and fought at 84 m, inside the enemy's
own range, while our optics reach 107–173 m.

You stay in charge. Posts are only picked within 45 m of the spot you ordered
the squad to, and giving the squad a new order cancels them. A man leaves his
post if the enemy gets within 35 m, or if he can't find a way there in 40 s.
Switching a posture off hands the men back to the game's own squad AI.
A man whose post hasn't given him sight of a live enemy for 12 s, while
live enemies are in range, leaves it for a better one.

### Assaults: every move is a play

In the game, every move order is a play from the ASSAULT row. **DEFAULT
ASSAULT** is the plain "go there": the men go where you click unless they
meet contact. **AUTO** picks the recommended play from the enemy and the
ground. The others are squad assault, pincer, frontal, smoke, trench, house,
bunker, infiltrate, assault through, support by fire, and round the left or
right.

A play runs in phases: win the firefight, smoke, round the flank, rushes,
grenades, assault through, the base comes through, and all-round watch. It
splits the squad into elements, sends its guns to a base of fire, and throws
its own smoke.

So the play moves the men, and Future Infantry helps them fight:

- **While a play is moving or fighting,** posture holds no posts and throws
  no smoke, and tactics doesn't move men to other cover or crawl them away.
  Tactics still drops men prone under fire. It still lifts a man's
  suppression once the enemy firing at him is countered, so the play's
  rushes can go. Fire control, the fire plan and the datalink keep working:
  that's our part of "win the firefight". The panel shows the play and its
  phase.
- **Once the play has taken the ground** (its all-round-watch phase), or no
  play is running, posture takes over. AUTO, overwatch, standoff and garrison
  place the men to hold what they took.

If the squad has an attack order with no play behind it, the gun team
(M250s and M7s) stays back as a base of fire when AUTO or OVERWATCH is on.
It never fires through its own assaulting men, and moves up once the assault
is 90 m ahead.

**Spot reports** (the orange markers) change where the men go:

- **Sight lines.** Posts that an occupied structure's windows or parapet can
  see score lower, less so if the post has cover facing it. Posts in a
  reported vehicle's sector score lower unless they have hard cover facing
  the vehicle. Crossings the structure can see get smoked like crossings a
  live enemy can see.
- **Clear before push.** If an occupied structure is within 40 m of the
  squad's way to its objective, it is cleared first. With no game play
  running, the assault element goes into it, while the base of fire takes
  posts that can see it. Once our men are inside, or looking into a trench
  or post, for 3 s with nobody live there, the report is cleared and they
  go back to the order. Under a game play, the squad smokes towards the
  structure, and the squad AI is told there's an enemy there, so the play
  can deal with it. The panel shows *occupied building ahead* or *clearing
  building ahead*.

Why: in the second push on 7 December, AUTO's standoff posts and smoke moves
ran on top of the play. Every step the play took looked like a new move
order, which released posts, threw smoke and posted men 70 m back. The
distance never got below about 75 m.

## Skin

Our men can wear their own textures. `lib/skin.gd` gives each Future
Infantry man a copy of his material with `textures/future_soldier_atlas.png`
in place of the stock US atlas. That covers body, helmet and plate carrier,
for all five US looks. `textures/future_rifle_atlas.png` likewise replaces
the rifle's texture. Other soldiers keep the stock look. Without the PNGs
nothing changes. You make the PNGs with `tools/skin_tiles.py` (see
`docs/texture-workflow.md`). They are derived from the game's art, so they
stay out of git. Turn the skin off with **Future Infantry skin** in Settings.

## Suppressors

A suppressor on a supersonic 6.8 mm rifle doesn't make it quiet. It removes
most of the muzzle flash and lowers the report, but the bullet's crack is
unchanged. People under fire still know they're being shot at; what they lose
is *where from*.

- **Flash:** muzzle flash energy is cut to 30% and its size to 40%.
- **Hearing:** when an enemy hears one of our men fire from more than 25 m
  away, he may fail to place him at all (more likely with range, up to 80%).
  Otherwise his bearing is off by up to 35°.
- **Crack:** our rounds still suppress and pin, but the direction the enemy
  thinks they came from is off by up to 20°.

The game's gunfire sound is unchanged. The after-action report counts how
often enemies heard, lost or misplaced our shooters.

## Shooting through cover

The 6.8 mm round penetrates light cover far better than 5.56 mm. When a
soldier has no clear shot of his own, he may fire **through a single thin
wall** at an enemy behind it, up to about 55 m away, **only while that enemy
has a live ping** (seen by someone or something within the last second).
Nobody fires at a wall where an enemy was a few seconds ago; a burst stops
as soon as the ping goes stale.

- Only **one thin obstacle** counts: a light wall, fence or partition. Thick
  walls, several walls, buildings and hills stop it.
- Shots through cover are **less likely to hit and do less damage** than a
  clear shot. They always **suppress** the target.
- The shooter uses his real ammunition, with tracer, sound and muzzle flash.

---

## Training and protection

- **Faster reactions** (about twice as quick to respond) and full fire
  discipline.
- **Steadier under fire:** incoming fire pins them about 30% less, and
  suppression wears off faster.
- **Patient:** with the datalink they hold and wait for pinged enemies to show
  rather than pushing into them.
- **Helmet sensors:** they hear gunfire from further away and spot close
  threats sooner.
- **Reliable weapons:** half the stock jam rate.
- **Better body armour:** 25% more health.
- **One extra grenade** each.
- **Normal movement speed.** The kit is heavy, so they move like any other
  infantry.

---

## What's real, and what's a stretch

The mod follows publicly reported programmes. Where the real thing is
unproven or limited, it says so here.

| In the mod | Real-world basis | Realism note |
| --- | --- | --- |
| M7 rifle, M250 | Type-classified in 2025 under the Next Generation Squad Weapon programme and issued to combat units. | Real. Testing raised concerns about weight, recoil and the ammunition load a soldier can carry. |
| M8 carbine | Shorter M7 variant. The Army accepted the first carbines in April 2026; fielding to units at Fort Bragg was scheduled for December 2026. | Real and brand new. Performance figures are game estimates. |
| Smart optic | XM157 fire control: rangefinder, ballistic computer, digital aim point. | Real. Army testing flagged reliability and usability problems on long missions. The mod gives the optic's ideal benefit. |
| Shared datalink and AR helmet | The Army's Soldier Borne Mission Command programme (formerly IVAS), with Anduril's EagleEye helmet as one prototype: shared teammate map, threat warnings, drone video. | **Prototype.** Early units were being tested in 2026. The earlier headset was not fielded after soldiers reported motion sickness. |
| Enemies shown through walls | Concept material shows enemies outlined behind cover from shared sensor data. | **Speculative.** Shown only as a concept. The mod limits it to enemies someone or something has actually detected, and tracks fade after a few seconds. |
| Drone feed | The Army ordered drones into every squad by the end of 2026, and helmet prototypes show live drone video. | Real direction of travel. The squad doesn't have its own drone yet (see roadmap). |
| Coordinated fire and flank alerts | Shared situational awareness and threat warnings are core goals of the helmet programme. | Plausible. Real squads coordinate this by voice and training; the mod automates it. |
| Shooting through thin walls | 6.8 mm is designed to defeat body armour and light barriers better than 5.56 mm. | Plausible against light cover. Accuracy through a wall without seeing the target is a game simplification. |

### Limitations the mod doesn't model yet

Real networked kit depends on **batteries, radios and drones**, and all three
can fail or be **jammed**. In v0.3 the datalink never goes down. Network
and jamming weaknesses are planned (see the roadmap) so the squad has real
counters.

---

## Controls

| Key | Action |
| --- | --- |
| **Insert** | Buy a Future Infantry squad (same as clicking the card) |
| **F6** | Datalink overlay on/off |
| **F7** | AT drone strike on the enemy vehicle under the cursor |
| **F3** | Thunder UAV: Hellfire on the enemy vehicle under the cursor |
| **F5** | Thunder UAV: orbit the point under the cursor (launches one if none is up) |
| **F4** | Thunder UAV: all return to base and land |
| **F8** | Eagle Eye proof view: a line from whoever sees each enemy right now (cyan: one of our men, green: a drone), and a countdown over every enemy the datalink only remembers (LOST 4s) |

With the squad selected, the Eagle Eye panel also has a **flank watch**. For
each flanker it lists his side, his distance, whether he is closing, which of
our men are on him and which are pre-aimed, waiting for him to show.

Insert and F6 are also in the DefiladeSE Mod Dock. In the buy menu, left-click the
FUTURE INFANTRY card to buy and right-click it to cancel training.

### Settings (F9 → Mods & Settings)

| Setting | Default | What it does |
| --- | --- | --- |
| Datalink overlay | On | Boxes, skeletons and status line |
| Overlay box style | L corners | L corners, camera-facing panel, or the original 3D box |
| Overlay detail | Sensor-limited | Original, Sensor-graded or Sensor-limited (see The AR display) |
| Overlay friendlies | Nearby friendlies | Which friendly troops get blue skeletons: Future Infantry only, nearby (60 m), or all |
| X-ray silhouettes | Behind cover only | Red silhouettes on hidden tracked enemies: behind cover only, always, or off |
| Shoot through thin walls | On | Through-cover fire at tracked enemies |
| Datalink fire control | On | Spread fire and flank refocus |
| Squad tactics | On | Prone, counter-fire, unpin, casualty drill, spacing, fire positions |
| Squad posture | On | Overwatch, standoff, garrison and smoke moves (switched per squad in the panel) |
| In-game tactics panel | On | Show the EAGLE EYE panel when a Future Infantry squad is selected |
| Suppressors: hearing | On | Enemies struggle to place our shooters by ear |
| Deploy at | Base | Squad walks in from your base, or appears at the camera centre |
| Free deploy (testing) | Off | No cost, research or training: the squad appears at once |

---

## Release build

This folder is the **dev mod**: every setting, the F8 proof view, after-action
reports in `out/aar`, the research skin sets. The release is built from it,
never edited by hand:

```
python tools/build_release.py
```

It writes `dist/future_infantry/` and `dist/future_infantry-<version>.zip`:
the runtime files only (no `out/`, only the V3 skin, no unused scripts) with
`release/future_infantry/` laid over them. That overlay holds the player
README, the release `mod.json` and `release.json`, which `main.gd`
(`_load_release`) reads: the settings it lists are fixed and hidden (dev / test
switches and the research A/B toggles), F8 is not bound, AAR files are off and
the AAR notice is one line, the HUD is the compact one, and its `balance` block
is merged over `balance.json`. Same code as the dev mod, so they can't drift.

The release's mod id is **`future_infantry`** (the dev mod stays
`future_soldier`), so both show in the Mods menu with their own settings.
Only one copy runs: the first to load claims the `future_infantry_owner`
Engine meta and the other stands down with a warning. Both have priority 120,
so the loader's id order runs the release first; disable it in the Mods menu
to go back to the dev mod. `python tools/build_release.py --install` rebuilds
and copies it to `<game>/mods/future_infantry`, where players install it.

DefiladeSE is a requirement but can't go in `depends`: the loader skips its
own folder when it lists mods, so a dependency on it reads as missing and the
mod is refused. The release `mod.json` states it in `requires` (ignored by the
loader) and the README. Bump the version in both `mod.json` files together
(the script warns if they differ).

## Compatibility

- Needs **DefiladeSE**. Supports reloading mods mid-match (F9 → Reload Mods).
- **Single-player and agreed co-op only.** Off in live online matches.
- Doesn't replace or edit any game files. Turning the mod off returns every
  soldier to normal.

## Known issues (v0.12)

- **AT drones are new and untested in a match.** The flight, homing and
  warhead use only stable hooks (`vehicle.take_blast`, `Main.apply_blast`,
  `Main.on_explosion`), but the damage, the explosion effect's look and the
  dive against a moving helicopter haven't been seen in play yet. Try them
  with **AT drone test mode**; the probe's fight recording (PgDn) records
  each drone and every vehicle hit.
- **Enemies can't shoot the AT drone down yet.** It isn't one of the game's
  drones, so the game's anti-drone fire doesn't see it. It has no sound of
  its own yet either.
- **Fixed in v0.12:** every "has he just fired?" check used the wrong clock.
  The game stamps shots and hearing on its own clock (about 150 s ahead of
  the match timer), not the engine's. So the tactics layer never saw an enemy
  as just having fired. Every shooter counted as "countered" when deciding
  whether to unpin. The threat model never gave the "firing" bonus. The
  suppressor matched no shots (heard = 0). The mod now learns the game's
  clock from the shots themselves.
- **Fixed in v0.12:** too many men on one enemy. Fire control compared a new
  target against how many men the plan had put on the current one, not how
  many were really on him, so 8–11 men could stay on one enemy. Men now
  answer the enemy aiming at them first. A fire-plan burst prefers the man's
  own target, and if his own target is out of sight he takes the burst's
  target as his new one. That means less swinging back and forth.
- **Fixed in v0.12:** smoke at every move, and posture and tactics fighting
  the game's assault plays (see above). The probe's fight recording now logs
  the running play, its phase and what it is waiting for.

- **Fixed in v0.11:** friendlies showing red or orange on the datalink and
  being shot by their own side. A friendly got into a squad's contact list
  and the datalink shared it with every squad. Every contact is now
  team-checked, friendlies are removed from the squads' contact lists, and
  the log names any friendly it refuses.
- **Fixed in v0.11:** men in garrison running back and forth between posts.

- **New in v0.13, not yet tested in a match:** spot reports, expiry by
  cover and clear before push. The game's building lookup is compiled, so
  the mod reads its answer defensively. The log says once what it returned
  (`datalink spot reports: building_at -> ...`). If building outlines come
  out as plain 12 m squares, the mod didn't understand the game's building
  data and fell back to a default square. A vehicle the game spotted
  but our men haven't seen is now only a bearing. Before this, the AT drone
  operator could strike it.
- **New in v0.10, not yet tested in a match:** the posture layer, the panel,
  the suppressor hearing effect and the new squad layout. The after-action
  report and the probe's fight recording (role and post per man) will show
  whether they work. If the suppressor's "heard" count stays at 0, the hearing
  hook isn't matching the game's data.
- Grenadier: the launcher's breach power on buildings, its explosion look (`grenadier.fx`) and its damage to helicopters and enemy drones haven't been seen in a match yet. Check `grenadier_rounds` and `breach_opened` in the after-action report.
- Grenadier looks: the GRENADIER title and card in the unit panel, the PGS model (which way it faces, whether its faces show, where it sits in his hands), where the rucksack sits, and the muzzle flash haven't been seen in game yet. The panel change swaps the panel's script at runtime. If the panel misbehaves, turn off **Own roles in the unit panel**.

- The squad uses the game's standard US soldier and rifle models for now.
  Custom M7, M8 and M250 models, helmets and textures are in progress.
- The M7 riflemen use the game's marksman soldier as a base. Their full-auto
  fire at close range may look or sound slightly odd.
- Skeleton overlays line up with the models in nearly all cases. Very distant
  soldiers may lag a little.

## Roadmap

- **Squad posture, part 2.** The squad falls back or splits into teams when it
  is being surrounded, and uses the game's bounding and ambush orders on its own.
- **Rescue under cover.** Smoke and a covered route before a rescuer goes out.

- **Squad drone.** The squad launches its own small reconnaissance drone that
  feeds the datalink.
- **MQ-9 Reaper overwatch.** A high-altitude drone that tracks a wide area and
  can be called for a Hellfire strike.
- **Counter-drone.** The squad's optics help it shoot down small enemy drones.
- **Jamming and network loss.** Enemy electronic warfare can blind the
  datalink.
- **Custom art.** New models and textures for the soldiers, helmets and
  weapons.

## Credits and disclaimer

Made by UBERCOW123 with DefiladeSE. Defilade belongs to its developers.

This is a fan mod. It isn't affiliated with or endorsed by the US Army, the
US Department of Defense, SIG Sauer, Anduril or Meta. In-game kit uses
generic names and no real logos or trademarks. Weapon and equipment
performance is a game interpretation of public reporting, not official data.

## Sources

- [US Army: first delivery of the XM8 carbine](https://www.army.mil/article/291602/us_army_accepts_first_delivery_of_xm8_carbine)
- [Military Times: M8 fielding to begin in December](https://www.militarytimes.com/industry/techwatch/2026/10/06/its-official-us-armys-improved-m8-rifle-to-begin-fielding-in-december/)
- [Army Recognition: the M8 compared with the M7 and M4A1](https://www.armyrecognition.com/focus-analysis-conflicts/army/analysis-defense-and-security-industry/inside-the-u-s-armys-new-xm8-6-8mm-carbine-what-changes-from-the-m7-and-m4a1)
- [Wikipedia: M7 rifle](https://en.wikipedia.org/wiki/M7_rifle)
- [Army Recognition: M7 deployment, 2026](https://www.armyrecognition.com/news/army-news/2026/u-s-army-officially-deploys-m7-6-8mm-rifle-to-replace-m4a1-in-combat-units)
- [Defence Blog: XM7 and XM157 reliability](https://defence-blog.com/us-next-gen-rifle-shows-reliability-issues-in-combat-simulation/)
- [Defense Daily: Anduril EagleEye and the SBMC programme](https://www.defensedaily.com/anduril-unveils-eagleeye-ai-powered-headsets-building-variant-for-armys-sbmc-program/army/)
- [National Defense: the Army's second try at mixed-reality headsets](https://www.nationaldefensemagazine.org/articles/2025/11/19/army-takes-second-shot-at-fielding-mixed-reality-headsets)
- [Road to VR: EagleEye capabilities](https://roadtovr.com/anduril-first-look-eagleeye-military-xr-headset/)
- [Tech Times: GAO on the IVAS headsets](https://www.techtimes.com/articles/320165/20260711/army-ar-goggles-gao-confirms-18b-spent-headsets-too-sick-field.htm)
- [Military.com: Ukraine's drone war and Army doctrine](https://www.military.com/feature/2025/10/19/how-ukraines-drone-war-forcing-us-army-rewrite-its-battle-doctrine.html)
