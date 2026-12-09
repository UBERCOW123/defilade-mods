# Thunder: what the real aircraft looks like (model research)

The source for the Thunder model in `mods/future_soldier`. The model itself is the image-to-3D GLB (`art/reference/vehicles/thunder.glb`) run through `tools/thunder_mesh.py`. This research sets its doors, launchers, sensor ball, paint and markings.
Researched 2026-12-09.

## What it is

Anduril's **Thunder** is an autonomous attack tilt-rotor UAS developed with Archer Aviation:
- Archer provides the hybrid-electric drivetrain.
- Karem Aircraft provides the optimum-speed tilt-rotor technology.

It was unveiled as a full-scale mock-up on 20 July 2026 at the Farnborough Airshow. First flight is planned for 2027. Its role is a "loyal wingman" for the AH-64 Apache and MV-75. It is also listed as the "Anduril Thunder autonomous attack rotorcraft".

Sources:
- TWZ, *Anduril Brings The Thunder With Autonomous Tiltrotor Attack Drone Concept*: https://www.twz.com/news-features/anduril-brings-the-thunder-with-autonomous-tiltrotor-attack-drone-concept
- Sandboxx, *Deep-diving into Anduril's new Thunder tilt-rotor attack drone*: https://www.sandboxx.us/news/deep-diving-into-andurils-new-thunder-tilt-rotor-attack-drone/
- The Aviationist, *Anduril Reveals Thunder Autonomous Tiltrotor Concept*: https://theaviationist.com/2026/07/20/anduril-reveals-thunder-autonomous-tiltrotor-concept/
- Aviation Week, *Anduril Hopes To Reclaim Low Altitude With New Thunder* (paywalled; teaser only): https://aviationweek.com/defense/aircraft-propulsion/anduril-hopes-reclaim-low-altitude-new-thunder
- Interesting Engineering: https://interestingengineering.com/military/anduril-thunder-autonomous-tiltrotor
- Military Times: https://militarytimes.com/industry/techwatch/2026/07/20/thunderstruck-anduril-unveils-autonomous-attack-rotorcraft
- Anduril's own post, *Introducing Thunder: Autonomous Attack Rotorcraft for the Near-Surface Fight*: https://x.com/anduriltech/article/2079169933527933006 (mirrored at soldiersystems.net)

Images studied (all Anduril renders, as hosted by the articles):
- Front, rotors turning, weapons out: https://www.twz.com/wp-content/uploads/2026/07/Anduril-Thunder-tiltrotor-attack-drone-unveiled.jpg
- Front quarter, doors shut: https://www.twz.com/wp-content/uploads/2026/07/anduril-thunder-front-quarter-view.jpg. The same render is `art/reference/vehicles/thunder2.jpg`.
- Front quarter, weapons out: https://www.twz.com/wp-content/uploads/2026/07/thunder-front-quarter-weapons-out.jpg
- Head-on close-up of both bays and the nose bay open: https://www.twz.com/wp-content/uploads/2026/07/thunder-weapon-options.jpg
- The Aviationist lead image: https://theaviationist.com/wp-content/uploads/2026/07/2026-Thunder-GTM-Front_Main-2x3-1-scaled-e1784530914283-860x484.jpg

## Size

Anduril has not published span, length, rotor diameter or weights. Sandboxx says Anduril "would not disclose" size, payload or range. What is public:
- It is a Group 5 UAS, "smaller than the Apache" (TWZ).
- It fits a standard 40-foot container, about 12 m inside, with the wing taken off.
- Top speed and range are said to be in the MV-75's class.

Proportions measured off the head-on renders, as fractions of the distance between nacelle centres:

| Part | Fraction |
|---|---|
| rotor disc diameter | about 0.58 |
| fuselage width at the chine | about 0.16 |
| fuselage depth below the wing | about 0.30 |
| V-tail tip-to-tip | about 0.36 |
| V-tail height above the wing | about 0.12 |

The game keeps `span_m` 7.5 from `balance.json`. Where the GLB departs from the renders it is kept as it is:
- its proprotors sit inboard on the wing, not at the tips;
- its fuselage is a slimmer rounded box, about 0.9 m wide and 0.9 m deep.

## Shape

- **Wing (TWZ):** a "high-mounted, straight main wing on top of the fuselage". It is thin, untapered and unswept, with a slight anhedral look in the renders. The centre section is blended into a hump on the fuselage spine.
- **Nacelles (TWZ):** "a single tilting rotor pod at each tip". Each tip pod is faceted:
  - a long pointed spinner and a fat gearbox fairing that tilts;
  - a fixed lower fairing that hangs below and behind the wingtip.
  - Nav lights sit on the outboard faces: red on the left (port), green on the right.
- **Rotors:** three blades, large discs (rotor diameter about 0.58 of the nacelle spacing).
- **Tail (TWZ):** "It also has a V-tail." The two surfaces are swept and splayed wide, about 40° above horizontal, on the tail cone.
- **Fuselage:**
  - It is deep and narrow. In cross-section a broad, gently curved top meets **sharp chines** high on the sides. Below the chines the flanks slope in to a narrow, rounded **keel**, a "V/U" bottom.
  - The nose is a blunt chined wedge. A flat, dark, near-vertical front panel sits low on the nose, and a lighter square window sits below it.
  - The belly sweeps up aft into a slender tail cone.
  - In side view the spine rises from the nose to a hump under the wing, then falls to the tail.

## EO/IR sensor

No article names the turret. TWZ says only "its own built-in sensor suite" and "passive sensing". Both front renders show a **small round sensor ball at the very bottom of the nose (chin)**:
- `thunder-weapon-options.jpg`: bottom centre;
- `thunder2.jpg`: under the nose, just above the stand.

That matches the usual layout on Group 4/5 UAS. The model puts a small gimbal ball in a short chin fairing there.

## Weapon bays

- The **main bay** is in the centre fuselage, under the wing. TWZ: "reconfigurable payload bays in the nose and the center of the fuselage".
- It **opens to both sides**. Sandboxx: the bay "opens on either side of the airframe".
- The launchers "extend to either side from the main bay" (TWZ).
- In the head-on close-up each side has one long **flank door hinged along the chine at its top**. The door swings up and out to about horizontal and then shelters the launcher, like a gull wing.
- The launcher beam slides out under the door, carrying its stores below:
  - left side: Hellfires in two staggered rows (3 + 2);
  - right side: 4 launched-effect canisters and a 19-shot rocket pod.
- Loadouts:
  - main bay: up to 10 Hellfire / JAGM / Barracuda-100M; or 16 launched effects; or 4 × 19 70 mm rockets;
  - **nose bay**: door on top of the nose, about a dozen counter-drone interceptor tubes.
- **In game:** 4 Hellfires, 2 a side. Each side has one gull-wing flank door. The launcher slides out under it with the two rounds side by side (outer and inner), and each round drops from the extended launcher. Fire order: L-outer, R-outer, L-inner, R-inner.

## Paint and markings

- Under neutral light (`thunder2.jpg`, flanks) the airframe is a **light to medium neutral grey**. The green cast in every render is studio lighting.
- Details:
  - darker grey spinners and nacelle fairings;
  - a black nose panel;
  - white LED lights on the nose chines;
  - red and green nav lights on the nacelles.
- Markings are minimal:
  - **thin red outlined arrows** on the nose flank (a rescue/hazard stencil);
  - fine dark **panel lines**: nose bay, flank door outline, access panels, wing-root fairing;
  - a few small stencils.
- No national insignia shows.
