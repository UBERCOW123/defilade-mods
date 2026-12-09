# Game hooks for blasts, vehicles and drones

Generated from the probe's script dumps (`mods/probe/out/scripts_boot/`, Defilade v0.1.212). Signatures and constants only: the game's source isn't available, so what a parameter means is inferred from its name. Check behaviour in a match with the probe's fight recorder (blast, veh_hit and drone events).

## Where things live

- `api.get_game()` is Main. `game.vehicles`, `game.drones` and `game.grenades` are the live lists; `game.cover` is the cover system.
- Soldiers: `api.get_soldiers()`; each has a `Brain` child (soldier_brain.gd).
- Squads: `brain.squad`; `game.command.selected_men` is the player's selection.

## Main (`game.gd`): blasts, smoke, effects, object lists

- `_pit_drone()` → Nil
- `spawn_trail_puff(at: Vector3, girth: float, tint: Color, linger: float)` → Nil
- `spawn_dust(at: Vector3, dir: Vector3, count: int, strength: float, linger: float, tint: Color)` → Nil
- `spawn_hull_parts(v: Object, at: Vector3, out: Vector3, through: float, zone: int)` → Nil
- `spawn_engine_smoke(at: Vector3)` → Nil
- `spawn_engineer_at(team: int, at: Vector3)` → Object
- `spawn_muzzle_blast(at: Vector3, dir: Vector3, scale: float, kind: StringName)` → bool
- `muzzle_blast_ready(kind: StringName)` → bool
- `_hull_gun_blast(cls: Object, from: Vector3, to: Vector3)` → Nil
- `spawn_impact_sparks(at: Vector3, incoming: Vector3, normal: Vector3, strength: float, deflected: Vector3)` → Nil
- `skip_gun_smoke(count: int)` → Nil
- `spawn_gun_smoke(at: Vector3, dir: Vector3, count: int, strength: float, speed: float, tint: Color)` → Nil
- `spawn_barrel_smoke(at: Vector3, dir: Vector3, scale: float)` → Nil
- `_run_blast_check()` → Nil
- `_run_drone_check()` → Nil
- `_run_drone_orders()` → Nil
- `_spawn_blast_test(o: Vector3)` → Nil
- `_tick_blast_demo(delta: float)` → Nil
- `_track_grenades()` → Nil
- `register_smoke(c: Object)` → Nil
- `smoke_blocks(a: Vector3, b: Vector3)` → bool
- `_smoke_verify(a: Vector3, b: Vector3, out: bool)` → Nil
- `_smoke_blocks_plain(a: Vector3, b: Vector3)` → bool
- `register_drone(d: Object)` → Nil
- `on_explosion(at: Vector3, _team: int, normal: Vector3, size: float, kind: int, sound_db: float, ground_shock: bool, air: bool, frag_seed: int, drone: bool, light_tint: Color, struck: bool)` → Nil
- `_damage_structures(at: Vector3, radius: float, power: float)` → Nil
- `apply_blast(at: Vector3, _team: int, source: Object, lethal: float, radius: float, max_damage: float, armour: float, skip: Object, fling: float, steel: bool)` → Nil
- `_frag_roll(s: Object, at: Vector3, d: float, radius: float, source: Object, space: Object, seen: bool, shelter: float)` → Nil
- `_frag_wound(s_obj: Nil, at: Vector3, source: Nil)` → Nil
- `_duck_from_blast(s: Object, at: Vector3, d: float, lethal: float, radius: float, reach: float, shelter: float)` → Nil
- `_fire_explolab()` → Nil
- `_explolab_step(dir: int)` → Nil
- `burning_smoke()` → Object
- `on_vehicle_shot(team: int, cls: Object, from: Vector3, to: Vector3, victim: Object, hit_normal: Vector3, did_hit: bool, tracer: bool, airframe: bool)` → Nil
- `_stamp_grenade_neighbours()` → Nil

## Vehicle (`vehicle.gd`): damage and spotting

- `_no_armour_first()` → bool
- `blast_rock(from: Vector3, peak: float)` → Nil
- `mark_seen(by_team: int, now: float)` → Nil
- `seen_t(by_team: int)` → float
- `seen_at(by_team: int)` → Vector3
- `_mg_air_acquire(sight: Vector3, delta: float)` → bool
- `_mg_air_in_envelope(v: Nil)` → bool
- `air_centre()` → Vector3
- `air_boxes()` → Array
- `airframe_strike(from_w: Vector3, at_w: Vector3)` → Vector3
- `airframe_distance(p: Vector3)` → float
- `max_hp()` → float
- `take_blast(amount: float, from: Vector3, glancing: bool, arrive: Vector3, glance_dir: Vector3)` → Nil
- `make_wreck()` → Nil
- `_pose_wreck(rng: Object)` → Nil
- `_coat_wreck()` → Nil
- `_shared_wreck_material()` → Object
- `_hit_at(at: Vector3, through: float, m: float)` → Nil
- `_hit_marks(world: Vector3, out: Vector3, through: float, zone: int)` → Nil
- `net_hit(surf: Vector3, zone: int, through: float)` → Nil
- `_tick_damage(delta: float)` → Nil
- `repair_gear()` → Nil
- `gear_damaged()` → bool
- `repair_time()` → float
- `repair_point(from: Vector3)` → Vector3
- `repair_cue(at: Vector3)` → Nil
- `net_damage()` → int
- `net_apply_damage(b: int)` → Nil
- `armour_multiplier(from: Vector3)` → float

Properties: `_attack_closing: bool`, `kind: int`, `_deflections: int`, `team: int`, `force: int`, `hp: float`, `dead: bool`, `wreck_boxed: bool`, `wreck_box_id: int`, `dressing: bool`, `avoid_inv: Transform3D`, `avoid_at: Vector3`, `avoid_basis: Basis`, `tracks_dead: bool`, `_flank_damage: float`, `skin_meshes: Array`, `skin_mats: Array`, `_scar_next: Dictionary`, `_coat_loss: float`, `_coat_sent: float`, `_net_recoil_prev: float`, `_shake_t: float`, `_shake_at: Vector3`, `_shake_n: float`, `_shake_reach: float`, `mobility: float`, `fuel_dry: bool`, `_shed_side: int`, `_shed_chain: Object`, `track_gone: Array`, `chains: Array`, `tyres_gone: Array`, `_flat_slots: int`, `_engine_smoke: float`, `_engine_puff: float`, `hits_taken: int`, `last_zone: int`, `_last_hit_side: int`, `crew: Object`, `foliage: Object`, `damage_fx: Object`, `era_spent: int`, `men_paid: int`, `hit_by: Object`, `hit_by_ms: int`, `crew_grade: int`, `player: bool`, `bay: Object`, `launcher: Object`, `heli: Object`, `lod_stride: int`, `point_ride: bool`, `_pt_left: float`, `_pt_n: int`, `lb_want: int`, `lb_step: int`, `_lb_body: Nil`, `_lb_acc: float`, `net_cid: int`, `net_xf: Transform3D`, `_lod_acc: float`, `_lod_n: int`, `_lod_k: int`, `ammo: Object`, `radar: Object`, `bridger: Object`, `aad: Object`, `crates: Object`, `utility: Object`, `hull_ammo: Nil`, `game: Object`, `map: Object`, `cover: Object`, `_ray_query: Object`, `_ray_exclude: Array`, `dest: Vector3`, `_route: PackedVector3Array`, `_leg: int`, `_reversing: bool`, `_road_route: PackedVector3Array`, `_speed: float`, `_road_k: float`, `_road_t: float`, `_yaw_rate: float`, `_steer_lock: float`, `_corner_t: float`, `_corner_v: float`, `_touch_t: float`, `_kturn: int`, `_kturn_t: float`, `kturns: int`, `_creep_cool: int`, `_turn_blocker: Object`, `_short_tries: int`, `_short_ms: int`, `last_want: float`, `_turn_block_t: float`, `_wide: bool`, `_floor_from: Vector3`, `_floor_t: float`, `_move_speed: float`, `contacts: int`, `slid: float`, `crept: float`, `turn_blocks: int`, `_factory_exit: Vector3`, `_factory_gate: Object`, `_factory_after: Vector3`, `_factory_floor_z: float`, `_factory_base_y: float`, `_factory_collision_mask: int`, `_hold_t: float`, `_round_t: float`, `_stall_t: float`, `_shuffle_t: float`, `_shuffle_dir: float`, `_snag_t: float`, `_stall_n: int`, `_replan_t: float`, `_yield_t: float`, `railed: bool`, `_mask_was: int`, `off_run: bool`, `_back_issuing: bool`, `_uturn_t: float`, `_uturn_dir: float`, `pit: Object`, `pit_state: int`, `_pit_after: Vector3`, `pit_tow: Object`, `_pit_next: Object`, `_pit_ride_q: int`, `_pit_out_t: float`, `_pit_step: int`, `_pit_step_t: float`, `_pit_join: Vector3`, `_pit_joining: bool`, `_pit_stage_tries: int`, `_pit_evict_t: float`, `_pose_model: Object`, `_pose_rest: Transform3D`, `_pose_xf: Transform3D`, `_pose_x: Vector2`, `_pose_v: Vector2`, `_pose_want: Vector2`, `_pose_live: bool`, `_pose_lean: int`, `pit_pose_peak: float`, `pit_thumps: int`, `_pose_at: Vector3`, `_pose_seated: bool`, `pit_puffs: int`, `ride_y: float`, `_rock_y: float`, `_rock_ramp: bool`, `_on_bridge: bool`, `_crush_acc: float`, `_ram_t: float`, `_bulldozing: bool`, `face_dir: Vector3`, `_then: Vector3`, `_then_tries: int`, `route_queue: Array`, `_rq_popping: bool`, `_stale_n: int`, `odometer: float`, `_track_acc: float`, `_dust_acc: float`, `_dust_side: float`, `_jams: Array`, `shuffles: int`, `gave_up: int`, `arrivals: int`, `_turret: Object`, `_muzzle: Object`, `gun_lay: Object`, `aerials: Object`, `_turret_yaw: float`, `_turret_idle_t: float`, `_turret_rest_pos: Vector3`, `_target: Object`, `_target_t: float`, `_target_candidates: Array`, `_target_ranked: Array`, `_target_scores: Array`, `_pick_cd: float`, `_target_pos: PackedVector3Array`, `_target_cluster: PackedInt32Array`, `_auto_hull: Object`, `_hull_pick_cd: float`, `_auto_struct: Nil`, `_struct_cd: float`, `armour_first_off: bool`, `dodge_t: float`, `dodge_dir: float`, `men_watch: Vector3`, `men_watch_t: float`, `way_back: Nil`, `trail: PackedVector3Array`, `hull_direct: Nil`, `attack_man: Object`, `attack_hull: Object`, `attack_wall: Nil`, `_forced_aim: Vector3`, `_attack_drive: float`, `_attack_issuing: bool`, `_laid_t: float`, `_reload_t: float`, `_recoil: float`, `tactics: Object`, `_tactics_issuing: bool`, `carrier_drive: Nil`, `reverse_reach: float`, `_seen: Dictionary`, `_bracket_on: Object`, `_bracket_at: Vector3`, `_bracket_n: int`, `_smoke_clear_on: Object`, `_smoke_clear_at: int`, `_mg: Object`, `_mg_barrel: Object`, `_mg_barrel_rest_z: float`, `_mg_muzzle: Object`, `_mg_yaw: float`, `_mg_cls: Object`, `_mg_target: Object`, `_mg_air: Nil`, `mg_ugv: Nil`, `mg_ugv_look: float`, `_mg_pitch: float`, `_mg_iv: float`, `_mg_rl: float`, `_mg_hold_s: float`, `_mg_trav: float`, `_mg_lay_e: float`, `_mg_burst_n: Array`, `_mg_gap_t: Array`, `_mg_kick: float`, `_mg_reach: float`, `_mg_cap: int`, `_mg_air_t: float`, `air_rounds: int`, `air_hits: int`, `_mg_hold: float`, `_mg_cd: float`, `_mg_left: int`, `_mg_belt: int`, `_mg_reload: float`, `_mg_flash: float`, `_mg_rounds: int`, `_coax_muzzle: Object`, `_technical_feed: Object`, `_technical_eject: Object`, `_technical_gunner: Object`, `zu: Object`, `hatch: Object`, `digger_rig: Object`, `digger: Object`, `jeep: Object`, `ugv: Object`, `apc_gun: Object`, `bmp_guns: Object`, `mg_wild: float`, `_ifv_hull: Object`, `_ifv_rest: Vector3`, `_ifv_laid: float`, `_tow_t: float`, `tows_fired: int`, `_gear: Object`, `_gear_primed: bool`, `_gear_pos: Vector3`, `_gear_yaw: float`, `_travel_l: float`, `_travel_r: float`, `_gear_sent: Vector4`, `_ride_body: Object`, `_ride_k: float`, `_model_k: float`, `_ride_axles: Array`, `_ride_half: float`, `_ride_base: float`, `_ride_pivot: Vector3`, `_ride_roll_y: float`, `_rs: Dictionary`, `_ride_x: Vector3`, `_ride_xd: Vector3`, `_ride_u: Vector3`, `_ride_primed: bool`, `_ride_still: bool`, `_ride_pos: Vector3`, `_ride_fwd: Vector3`, `_ride_v: float`, `_ride_a: float`, `_lift_spec: Dictionary`, `_lift_model: Object`, `_lift_rest: Transform3D`, `_lift_live: bool`, `_lift_a: float`, `_lift_w: float`, `_lift_dir: Vector3`, `_lift_pivot: Vector3`, `_lift_landed: bool`, `fire_lifts: int`, `lift_peak: float`, `lift_slams: int`, `hull_walk: Nil`, `_slots: Array`, `_slots_attached: bool`, `_slot_local: Array`, `_slot_prev: Array`, `_slot_xf: Transform3D`, `_slot_xf_ok: bool`, `_shape: Object`, `_smoke: Object`, `_glow: Object`, `_flicker: float`, `_soot: Object`, `_turret_flying: bool`, `_turret_vel: Vector3`, `_turret_spin: Vector3`, `net_puppet: bool`, `variant: int`, `_net_prev: Vector3`, `net_aboard: int`, `net_orders: bool`, `net_to: Vector3`, `_turret_rest: float`, `_turret_settle: float`, `_turret_from: Quaternion`, `_turret_to: Quaternion`, `_turret_scale: Vector3`, `_cook_left: float`, `_cook_gap: float`, `_cook_burn: float`, `_cook_emit: float`, `_cook_dir: Vector3`, `_cook_seat: Vector3`, `_cook_axis: Vector3`, `_cook_jets: int`, `_mark_plates: Array`, `_still_cover_t: float`, `_parked_hung: bool`, `_pose_us: PackedFloat32Array`, `_pose_hs: PackedFloat32Array`, `_tall_net_on: int`, `_net_held: Nil`, `plan_owed: bool`, `_owed_frame: int`, `_factory_ghost: Vector3`, `_factory_ghosted: float`, `_factory_wait: float`, `_factory_join: int`, `_factory_after_own: Vector3`, `dust_laid: int`, `dust_fogged: int`, `_ghosts: Dictionary`, `_avoid_steer: float`, `_ahead_hull_v: float`, `_box_v: float`, `_box_n: int`, `_nd: bool`, `fired_at: float`, `_steer_base: float`, `_steer: float`, `_steer_sent: float`, `cooked: bool`, `lost_whole: bool`, `_burn_t: float`

## Scout drone (`scout_drone.gd`)

Constants: `ACCEL` = 7.0, `ALT` = 35.0, `BATTERY` = 180.0, `CLIMB` = 4.5, `CLOSE_HALVING` = 45.0, `CROSS_HALVING` = 10.0, `HEAR_R` = 90.0, `HIDDEN_R` = 25.0, `LAND_R` = 4.0, `LEAN_K` = 0.045, `LOOK_EVERY` = 0.25, `LOW` = 0.22, `MAX_LEAN` = 0.42, `NONE` = {"$dict": 0}, `ORBIT_R` = 24.0, `ORBIT_SPEED` = 7.0, `RIFLE_REACH` = 196.0, `ROUND_KILL` = 0.09, `ROUND_RANGE_HALVING` = 22.0, `SHOT_R` = 75.0, `SIGHT` = 100.0, `SPARE` = 90.0, `SPEED` = 14.0, `STATE_NAME` = {"$array": 7, "items": ["STOWED", "LAUNCH", "GO", "ORBIT", "HOME", ..., `SWAP` = 40.0, `State` = {"$dict": 7, "items": {"DOWN": 6, "GO": 2, "HOME": 4, "LAND": 5, "L...

- `make(g: Object, p: Nil, puppet: bool)` → Object
- `_enter_tree()` → Nil
- `_exit_tree()` → Nil
- `eyes_of(for_team: int)` → Array
- `any_up(for_team: int)` → bool
- `_refresh_up()` → Nil
- `far_seen(body: Object)` → Dictionary
- `add_far(body: Object, reach: float, far: Dictionary, out: Array)` → Nil
- `can_go()` → bool
- `flying()` → bool
- `go(at: Vector3)` → bool
- `recall()` → bool
- `_home()` → Nil
- `word()` → String
- `_operator_ok()` → bool
- `_go_state(s: int)` → Nil
- `_seat(on: bool)` → Nil
- `_physics_process(delta: float)` → Nil
- `_fly(delta: float)` → Nil
- `_home_point()` → Vector3
- `_pack()` → Nil
- `_pose(acc: Vector3, delta: float)` → Nil
- `_ground_here()` → float
- `_look()` → Nil
- `_publish()` → Nil
- `_alert_ground()` → Nil
- `velocity_now()` → Vector3
- `diving_near(_p: Vector3, _r: float)` → bool
- `take_round(from: Object)` → Nil
- `flak_hit(vel: Vector3)` → Nil
- `_shot_down(by: Object, dir: Vector3, why: String)` → Nil
- `_fall(delta: float)` → Nil
- `_puppet_tick(delta: float)` → Nil
- `net_apply(at: Vector3, yaw: float, s: int, batt: float)` → Nil
- `_build()` → Nil
- `report()` → String

Properties: `game: Object`, `pair: Nil`, `operator: Object`, `team: int`, `state: int`, `sight_r: float`, `airborne: bool`, `live: bool`, `shoot_model: bool`, `net_puppet: bool`, `battery: float`, `ready_in: float`, `target: Vector3`, `launch_at: Vector3`, `jammed: bool`, `seen: Dictionary`, `flights: int`, `looks: int`, `rounds_at: int`, `lost: int`, `ended_by: String`, `odds_sum: float`, `shot_by: Object`, `_vel: Vector3`, `_yaw: float`, `_orbit_a: float`, `_ground: float`, `_look_t: float`, `_tumble: Vector3`, `_hull: Object`, `_props: Array`, `_light: Object`, `_q: Object`, `_near_buf: Array`, `net_pos: Vector3`, `net_yaw: float`

## Recon team (`recon_team.gd`): how the game runs its drone

Constants: `DRONE_EVERY` = 6.0, `DRONE_LOOK` = 150.0, `DRONE_REACH` = 340.0

- `the_drone(make: bool)` → Nil
- `drone_go(at: Vector3)` → bool
- `drone_home()` → bool
- `drone_word()` → String
- `drone_up()` → bool
- `drone_can_go()` → bool
- `scope_aim(at: Vector3, delta: float)` → Nil
- `_ai_pick(b: Nil)` → Object
- `_ai_drone()` → Nil
- `_ai_break(b: Nil, now: float)` → bool

## Placed walls (`wall_net.gd`)

Constants: `HITS` = 3, `HIT_GAP` = 0.35, `HIT_HEAVY` = 4.0, `HIT_MIN` = 1.8

- `take_blast(at: Vector3, radius: float, power: float)` → Rect2
- `_crumble(c: Vector2i)` → Nil
- `hits_on(c: Vector2i)` → int
- `demolish(c: Vector2i)` → bool

## Soldier (`soldier.gd`): aiming, firing, throwing, damage

- `throw_clips()` → Dictionary
- `rope_throw(to: Object, aim: Vector3)` → Nil
- `_advance_throw(delta: float)` → Nil
- `_leave_throwback()` → Nil
- `start_throw(at: Vector3, returning: Object, smoke: bool)` → bool
- `throw_is_smoke()` → bool
- `predict_throw(at: Vector3, cap: float)` → Vector3
- `throw_hand_point(at: Vector3)` → Vector3
- `nades_all()` → int
- `nades_ready()` → int
- `take_nades(n: int)` → int
- `can_throw_to(at: Vector3)` → bool
- `grenade_hand_position()` → Vector3
- `_release_grenade()` → Nil
- `throw_release_point(at: Vector3)` → Vector3
- `_throw_spin(twist: float)` → Vector3
- `_throw_flail()` → float
- `_send_throw(twist: float)` → Nil
- `thrown_off_hull(vel: Vector3, g: float)` → Nil
- `rig_throwing()` → bool
- `lying_chest()` → Vector3
- `_take_hit(amount: float, from: Object)` → Nil
- `_throw_spoil()` → Nil
- `_nade_going_down(t: Object)` → bool
- `chest_position()` → Vector3
- `muzzle_origin(toward: Vector3)` → Vector3
- `hold_aim(at: Vector3, delta: float)` → Nil
- `can_fire()` → bool
- `fire_at(at: Vector3, wildness: float, reach: float)` → Nil
- `take_damage(amount: float, from: Object)` → Nil

## Far fire (`far_fire.gd`): how soldiers react to incoming rounds

Constants: `AGAIN_EVERY` = 1.5, `AT_HIM` = 0.8, `CRACK_R` = 6.0, `DOUBT` = 10.0, `DUCK` = 0.35, `FIRM` = 0.5, `KEEP` = 20.0, `KEEP_DEAL` = 8.0, `NEWS_R` = 20.0, `PLAYER_HOLD` = 6.0, `PROXY` = 80.0, `RUN_MAX` = 18.0, `SECTION_R` = 55.0, `SEEN_SLOT` = 5.0, `SMEAR` = 4.0, `SMEAR_MAX` = 14.0, `SMEAR_PER_M` = 0.02

- `round_in(g: Nil, shooter: Object, from: Vector3, at: Vector3, victim: Nil)` → Nil
- `_listens(s: Nil, shooter: Object)` → bool
- `_unfix(b: Nil, shooter: Object, src: Vector3)` → Nil
- `_tell(b: Nil, dir: Vector3, now: float, d: float)` → Nil
- `_take_cover(b: Nil, hold: float)` → bool
- `keep_of(b: Nil)` → float
- `fresh(b: Nil)` → bool
- `proxy(b: Nil)` → Vector3
- `doubt_points(b: Nil)` → Array
- `hides(b: Nil, p: Object)` → bool
- `again(b: Nil)` → bool
- `holds(b: Nil)` → bool
- `section_fresh(sq: Nil)` → bool
- `report()` → String

## What the probe records for this

- `blast` events: every grenade that leaves `game.grenades`, with everyone within 20 m: distance, whether the blast point had a clear line to his chest, lying or not, damage taken, downed, dead; and vehicles in range with hp before/after. Read 0.6 s after the blast.
- `veh_hit` events: every vehicle hp drop, with the nearest blast in the last 3 s.
- `drone_seen` / `drone_state` events and per-second drone state (team, state, flying, battery, jammed, contacts, operator).
- Per-second vehicles: team, kind, hp, dead, helicopter, position, `seen_t` for both sides.
- `objects.json`: every field of the first grenade, drone and vehicle seen.

## Helicopters, rockets and the camera (air probe, 2026-12-08)

From `mods/probe/out/air_2026-12-08T15-26-44` (zoom) and `..._15-26-58`
(Apache firing rockets). Probe: ScrollLock (`mods/probe/lib/air_probe.gd`).

### Camera: why high fliers vanish on zoom
- `CamPivot` camera: **near = 8 m**, fov 75, far 210–415 m (far shrinks as
  you zoom in), cull mask 655359.
- Zoomed fully in, the camera is still **~61 m** above the ground (zoomed out
  ~121 m), looking down at about 35°.
- So anything flying at ~50 m or above ends up level with the camera, or
  behind or inside its near plane, when you zoom in. The Thunder at 60 m did
  exactly that (depth went 11 → −3 m). The Apache cruises at 19 m
  (`CRUISE_ALT`) and never does. Keep mod aircraft at ≤ ~35 m.

### `helicopter.gd` (the `vehicle.heli` object)
- Script paths it names: `HELLFIRE_PATH` = `res://scripts/weapons/hellfire.gd`,
  `AIRFRAME_PATH` = `res://scripts/vehicles/heli_airframe.gd`,
  `DOOR_GUN_PATH` = `res://scripts/vehicles/door_gun.gd`.
- Hellfire: `HF_MIN` 45 m, `HF_MAX` 235 m, `HF_STANDOFF` 165 m, `HF_ARC`
  0.349 rad, `HF_GAP` 2.4 s, `HF_LAY` 0.9 s. Fired only at hulls
  (`target_hull`); `_tick_hellfire(delta)`, `_sight_clear(v)`, `next_rail()`,
  `_fire_hellfire(v, d)`; state `hellfires` / `hellfires_max` (8),
  `hellfires_fired`, `_hf_live`, `_hf_t`, `_hf_lay`.
  Rails are the model's `Hellfire0..7` MeshInstance3Ds (meshes in
  `res://Assets/Helicopter/apache/apache.gltf`), hidden as they fire.
- Rockets: `ROCKETS` 16 per pass, `rockets_max` 38, `ROCKET_MIN` 26 m,
  `ROCKET_MAX` 145 m, `RIPPLE` 0.115 s, `ROCKET_SPREAD` 0.034; pods
  `Model/PodL|PodR` with `Tube0..18`; `_tick_rockets`, `_begin_burst(at, d)`,
  `_fire_rocket()`.
- Cannon: `CANNON_RANGE` 96 m, burst 6, rate 0.24 s.
- Orders: `order_to(at)`, `attack(who)`, `can_attack(who)`, `stop()`,
  `land(at)`, `airborne()`; threats: `missile_warning(m)`, `fire_flares()`.
- `vehicle.launcher` is null on the Apache (that slot is for ground launchers).

### `heli_rocket.gd` (Hydra-style rocket, a Node3D child of Main)
- `launch(g, by, in_team, from, dir, expect)`. Unguided: `SPEED` 82 →
  `MAX_SPEED` 168 m/s (`ACCEL` 145), `GRAVITY` 1.9, `MAX_LIFE` 6 s,
  `ARMOUR` 52, plus blast factors `BLAST_F` / `DAMAGE_F` / `LETHAL_F`.
- Built from shared meshes (dark body 0.55 m, glowing flame sphere,
  OmniLight), with a smoke trail via `_lay_trail`.

### Air defence and flares (`manpads_gunner.gd`, `sam_missile.gd`, `heli_flares.gd`)
- `manpads_gunner.gd`: `REACH` 160 m (190 before a patch), `MIN_RANGE` 26 m,
  `MISSILES` 2, `AIM` 2.4 s to lock (`AIM_FIRE` 1.95), `PAIR_GAP` 2.2 s,
  `REST` 2.5 s, `LOOK_EVERY` 0.6 s, `ROOF_BONUS` 1.3.
- `sam_missile.gd` `launch(g, by, in_team, t, from, dir, at, tracker)`; SPEC 0
  is the MANPADS (9M336): eject 22 m/s for 0.24 s, boost 90 m/s² for 0.85 s,
  sustain 14.5 m/s² for 2.4 s, `v_max` 96, drag 0.0016, nav 4.0 (proportional
  navigation), `g_lim` 16, seeker `fov` 0.6632 rad and `reach` 190 m,
  `seduce` 0.33, fuse 4 m, lethal 2.4 m, damage 0.72 (fraction of the
  aircraft's hp), crit 0.22 × `CRIT_K` 1.55, life 8 s. `FLARE_FUSE` 3.2 m.
  End reasons: NONE, HIT, NEAR, FLARE, LOST, GROUND, SELF. `_offer_flares()`
  gives each flare in the seeker cone one seduction roll. SPEC 1 is the KUB
  (3M9).
- `heli_flares.gd` `fire(g, hind, s)`, `hottest(eye, look, fov, reach)`:
  `COUNT` 8, `GAP` 0.085 s, `EJECT` (0.78, -0.52, 0.34) in the aircraft
  frame, `EJECT_V` 18, `EJECT_SPREAD` 0.22, `DRAG` 0.85, `GRAV` 9.81,
  `TERMINAL` 12, `BURN` 4.2 s, `HEAT` 6.0.
- `helicopter.gd`: `FLARE_SALVOS` 2, `FLARE_TTG` 1.7 s; `missile_warning(m)`
  fires a salvo when the missile's time to go falls under that. Evasion is
  `air_evade.gd` (NONE, JINK, BREAK, MASK, OUT).
- The future_soldier Thunder copies all of this in its own scripts
  (`lib/thunder_incoming.gd`, `lib/thunder_flares.gd`): the game's missile
  and flares read helicopter state, so they can't be pointed at a mod aircraft.

### Still to capture
- `hellfire.gd` methods (the launch signature): no Hellfire was fired during
  the recording. The probe now loads every script another script names by
  path, so any air dump will include it.
