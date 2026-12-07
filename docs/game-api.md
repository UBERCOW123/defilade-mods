# Defilade game API (generated)

From `defilade_api_dump.json` dumped 2026-12-07T12:05:34 · Godot 4.7.1-stable (defilade_mt7v) · DefiladeSE 1.1.0. Regenerate with `tools/dump_to_md.py`.

Read/write with `api.get_game_prop(name)` / `api.set_game_prop(name, value)`, call methods with `api.get_game().call("name", args...)`.

## Main (`game.gd`) by topic

### Economy (supply, manpower, tickets)

| property | type | value at dump |
|---|---|---|
| `supply` | Object | `<null>` |
| `frame_pose_cost_us` | float | `40.0` |

Methods: `_ai_budget_us()`

### Soldiers & squads

| property | type | value at dump |
|---|---|---|
| `squads` | Array | `Array[0]` |
| `soldiers` | Array | `Array[0]` |
| `squad_talk` | Object | `<RefCounted>` |
| `tester_menu` | Object | `<CanvasLayer>` |
| `pause_menu` | Object | `<null>` |
| `_menu_backdrop` | bool | `false` |
| `_menu_town_centre` | Vector3 | `(inf, inf, inf)` |
| `_menu_pan_t` | float | `0.0` |
| `loadout_menu` | Object | `<null>` |
| `force_menu` | Object | `<null>` |
| `army_menu` | Object | `<null>` |
| `_menu_in_match` | bool | `false` |
| `_drowned_men` | int | `0` |
| `_skip_menu` | bool | `false` |
| `_force_menu` | bool | `false` |
| `soldier_px` | float | `100.0` |
| `_hind_door_men` | Array | `Array[0]` |
| `_medictest` | bool | `false` |
| `_medic_mode` | String | `` |
| `_medic_t` | float | `0.0` |
| `_medic_tent` | Object | `<null>` |
| `_medic_cas` | Array | `Array[0]` |
| `_medic_shot` | bool | `false` |
| `_medic_log_t` | float | `0.0` |
| `_medic_pick` | int | `0` |
| `_medic_pin` | Vector3 | `(inf, inf, inf)` |
| `_medic_down_at` | float | `1.5` |
| `_dump_men` | Array | `Array[0]` |
| `_nav_men` | Array | `Array[0]` |
| `_pt_medic` | Array | `Array[0]` |
| `soldier_ui` | bool | `true` |
| `_hind_drop_men` | Array | `Array[0]` |
| `_ammo_men` | Array | `Array[0]` |
| `_tunnel_aid_men0` | int | `0` |
| `_crew_squads` | Dictionary | `Dict[0]` |

Methods: `_update_soldier_px()`, `_open_tester_menu(reveal)`, `_tick_menu_pan(delta)`, `_open_pause_menu()`, `_quit_to_tester_menu()`, `set_soldier_ui(on)`, `_reroute_men(r)`, `studio_remove_soldier(s)`, `_medic_test()`, `_medic_test_versus()`, `_medic_base_site(near, team)`, `_medic_ring_spot(base, tent, pick)`, `_medic_open_ground(p)`, `_medic_tent_site(base, team)`, `_medic_trench_spot(tent, p)`, `_medic_cover_spot(tent, pick)`, `_medic_finish(cell, site)`, `_tick_medic_test(delta)`, `_medic_at(m)`, `_crew_squad(team)`, `spawn_aid_post_men(post)`, `spawn_rts_infantry(team, at, kind)`, `spawn_squad_card(team, at, tool, rally)`, `_under_strength_squad(team, at)`, `unhook_soldier(p)`, `_spawn_squad(team, index, from, kinds, records)`, `_spawn_squad_begin(team, index, from, kinds, records)`, `_spawn_squad_man(st, i)`, `_spawn_squad_end(st)`, `_make_soldier(team, id, at, facing, in_class, leader)`, `_tick_medic_demo(delta)`, `_on_soldier_died(who)`, `_drown_men(delta)`, `_drown_men_old(delta)`, `_frag_wound(s_obj, at, source)`, `_suppress_round(team, cls, shooter, from, to, victim)`, `_soldiers_near_segment(from, to, radius)`

### Vehicles

| property | type | value at dump |
|---|---|---|
| `vehicles` | Array | `Array[0]` |
| `_backdrop_team_hulls` | Array | `Array[0]` |
| `helipad` | Object | `<null>` |
| `_cannon_blasts` | Object | `<Node3D>` |
| `_hind_armour_tanks` | Array | `Array[0]` |
| `_hind_lift_hull` | Object | `<null>` |
| `_ridetest_hull` | Object | `<null>` |
| `_crush_hull` | Object | `<null>` |
| `_brew_hull` | Object | `<null>` |
| `_ric_hull` | Object | `<null>` |
| `_bay_test_apc` | Object | `<null>` |
| `_no_turret_plume` | bool | `false` |
| `_hind_drop_hulls` | Array | `Array[0]` |
| `_struct_hull` | Object | `<null>` |
| `_pit_hull` | Object | `<null>` |
| `hull_parts` | int | `0` |
| `_below_track` | Dictionary | `Dict[0]` |

Methods: `_backdrop_hulls(small)`, `spawn_hull_parts(v, at, out, through, zone)`, `spawn_turret_plume(at, dir, scale, draw)`, `_hull_gun_blast(cls, from, to)`, `_free_vehicle_spot(p, taken)`, `rts_hull_kind(kind, team, nth, by_role)`, `spawn_rts_vehicle(team, at, want, factory)`, `_spawn_rts_vehicle(team, at, want, factory)`, `spawn_helicopter(team, at, facing, kind)`, `build_tank_pit(at, team, yaw)`, `_idle_tracks()`, `_arg_hulls(arg, name)`, `_track_crates()`, `_track_armour(delta)`, `_track_grenades()`, `heap_to_hulls(heap)`, `on_vehicle_shot(team, cls, from, to, victim, hit_normal, did_hit, tracer, airframe)`, `_stamp_hull_neighbours()`

### Strikes & artillery

| property | type | value at dump |
|---|---|---|
| `_mortar_blasts` | Object | `<Node3D>` |
| `_airstriketest` | bool | `false` |
| `_airstriketest_mode` | String | `` |
| `_bomber_down_at` | Vector3 | `(inf, inf, inf)` |
| `_airstrike_watch` | bool | `false` |
| `_airstrike_lane` | Array | `Array[0]` |
| `_airstrike_net_wait` | float | `0.0` |
| `_airstrike_t` | float | `0.0` |
| `_airstrike_impacts` | Array | `Array[0]` |
| `bombers` | Array | `Array[0]` |
| `_mortartest` | bool | `false` |
| `_mortartest_range` | float | `95.0` |
| `_mortartest_idle` | bool | `false` |
| `_mortarcam` | bool | `false` |
| `_striketest` | float | `-1.0` |
| `_striketest_t` | float | `0.0` |
| `_strike_face` | Vector3 | `(inf, inf, inf)` |
| `_strikes` | Object | `<Node3D>` |
| `_no_xg_strikes` | bool | `false` |
| `_nuke_cam` | bool | `false` |
| `_nuke_cam_to` | Vector3 | `(0.0, 0.0, 0.0)` |
| `_nuke_cam_back` | bool | `false` |
| `_nuke_rumble` | Dictionary | `Dict[0]` |
| `_nuke_glare` | Dictionary | `Dict[0]` |
| `_nuketest` | bool | `false` |
| `_nuketest_mode` | String | `` |
| `_nuketest_wait` | float | `0.0` |
| `mortars` | Array | `Array[0]` |
| `_nuke_fall_frame` | int | `-1` |
| `_nuke_falls` | int | `0` |
| `_nuke_spread` | bool | `false` |

Methods: `_mortar_test()`, `_follow_mortar()`, `_mortar_report()`, `_strike_test()`, `_spawn_strike_haze(at, normal)`, `spawn_bomber(team, from, to, seed, nuke)`, `retire_bomber(b)`, `call_airstrike(team, from, to)`, `free_strikes()`, `strikes_ready(team)`, `on_bomb_released(_b, _i)`, `on_bomber_down(b)`, `nuke_frame(gz)`, `_nuke_cam_off()`, `_tick_nuke_cam(delta)`, `call_nuke(team, at, heading, from)`, `spawn_nuke(team, at, seed_v, elapsed, auth, heading, plan, how, from)`, `nuke_glare(level, bloom, warm, who)`, `nuke_rumble(level, who)`, `nuke_burst(n)`, `nuke_ring(at, radius, power, trees)`, `nuke_trees(at, radius)`, `nuke_house(i, warn)`, `nuke_doom_house(i)`, `nuke_field(at, r0, r1, when)`, `_tick_nuke_zoom()`, `_nuke_test()`, `_nuke_test_joiner()`, `_airstrike_test()`, `_tick_airstrike_watch(delta)`, `_airstrike_report(b)`, `_pair_mortars(team)`, `_strike_picture(cls, to, along, hit_normal, skipped)`

### Fog of war & vision

| property | type | value at dump |
|---|---|---|
| `fog` | Object | `<null>` |
| `_radar_spot` | Vector3 | `(inf, inf, inf)` |
| `_ammo_spot` | Vector3 | `(inf, inf, inf)` |
| `_hind_drop_spots` | Array | `Array[0]` |
| `_fob_spot` | Vector3 | `(inf, inf, inf)` |

Methods: `studio_free_spot(p)`, `_medic_ring_spot(base, tent, pick)`, `_medic_trench_spot(tent, p)`, `_medic_cover_spot(tent, pick)`, `_free_vehicle_spot(p, taken)`, `_free_spot(p)`, `_set_tags_visible(v)`, `_combat_fx_visible(at)`, `_combat_trace_visible(from, to)`

### Camera

| property | type | value at dump |
|---|---|---|
| `cam_speed` | float | `1.0` |
| `cam_pitch` | float | `35.264` |
| `_pitch_c` | float | `0.8165` |
| `_pitch_s` | float | `0.5774` |
| `camera` | Object | `<Camera3D>` |
| `_cam_pivot` | Object | `<Node3D>` |
| `_cam_arm` | Object | `<Node3D>` |
| `_cam_yaw` | float | `45.0` |
| `_cam_zoom` | float | `33.0` |
| `_zoom_to` | float | `33.0` |
| `far_anim_zoom` | float | `0.0` |
| `_gradcam_impact` | bool | `false` |
| `_gradcam_grad` | bool | `false` |
| `_gradcam_bm13` | bool | `false` |
| `_cam_jolt` | Object | `<RefCounted>` |
| `_bench_cam_last` | Vector3 | `(inf, inf, inf)` |
| `_bench_cam_speeds` | 32 | `[]` |
| `_bench_cam_ierr` | 32 | `[]` |
| `_zoom_set` | bool | `false` |
| `_nuke_cam_to` | Vector3 | `(0.0, 0.0, 0.0)` |
| `_nuke_cam_back` | bool | `false` |
| `_no_cam_kick` | bool | `false` |
| `zoom_audio` | bool | `true` |
| `gun_pitch` | bool | `true` |
| `_intro_zoom_from` | float | `150.0` |

Methods: `set_cam_speed(s)`, `_setup_camera()`, `set_cam_pitch(deg)`, `camera_zoom()`, `camera_position()`, `studio_camera_tick(delta)`, `_cam_dt(delta)`, `studio_zoom(mult)`, `toggle_follow_camera(target)`, `follow_camera(target)`, `stop_follow_camera()`, `camera_following()`, `camera_follow_target()`, `_pan_takes_camera()`, `view_camera()`, `_tick_follow_camera(delta)`, `_camera_unit_target()`, `_apply_camera()`, `_cam_dist(sky)`, `zoom_max()`, `view_zoom()`, `_nuke_cam_off()`, `_tick_nuke_zoom()`, `kick_camera(at, power)`, `_tick_camera_kick(delta)`, `camera_focus()`

### Bases, FOBs & building

| property | type | value at dump |
|---|---|---|
| `trench` | Object | `<null>` |
| `trench_mode` | Object | `<null>` |
| `_slide_base` | Vector2 | `(0.0, 0.0)` |
| `_building_fire` | nil | `<Node3D>` |
| `_ammo_base` | Object | `<null>` |
| `_dump_fob` | Object | `<null>` |
| `_tunnel_fob` | Object | `<null>` |
| `_trenchfight` | bool | `false` |
| `_trenchfight_t` | float | `0.0` |
| `_fobtest` | bool | `false` |
| `_fob_t` | float | `0.0` |
| `_fob_stage` | int | `0` |
| `_fob_base` | Object | `<null>` |
| `_fob_shed` | Object | `<null>` |
| `_fob_spot` | Vector3 | `(inf, inf, inf)` |
| `_sun_blur_base` | float | `0.44999998807907` |
| `_glare_base` | Vector3 | `(-1.0, 0.0, 0.0)` |

Methods: `_build_world()`, `_build_view_layers()`, `rebuild_terrain()`, `_release_trench_slots()`, `_reseat_trench(seats)`, `rebuild_terrain_near(region, deck, owe)`, `rebuild_terrain_owed()`, `_old_rebuild_near()`, `_rebuild_terrain_near(region, deck, owe)`, `_build_shared_anims(target_path)`, `_fob_test()`, `_fob_site(near)`, `_medic_base_site(near, team)`, `_medic_trench_spot(tent, p)`, `_tunnel_trench(here)`, `_print_trench_status()`, `_seed_trench_fight()`, `build_tank_pit(at, team, yaw)`, `build_tower(at, team)`, `build_bunker(f, team)`, `fortify_building(b, team)`, `build_mg_nest(at, team, facing, out)`, `_dump_building(b, start, goal)`, `on_fob_captured(f, old_team)`, `_buildmask_due()`, `_idle_buildmask()`, `_condemn_building(i)`, `_collapse_building(i, sh)`, `net_build_match(c)`, `_build_tracers()`, `_rebuild_neighbours()`

### Flags & capture

| property | type | value at dump |
|---|---|---|
| `conquest` | Object | `<null>` |
| `_look_flag` | int | `0` |
| `_vsync_flag` | bool | `false` |
| `_map_seed_flag` | int | `-1` |

Methods: `default_objective(team, from)`, `on_fob_captured(f, old_team)`, `_tick_conquest(delta)`, `_window_flag_given()`

### Time & pause

| property | type | value at dump |
|---|---|---|
| `cam_speed` | float | `1.0` |
| `pause_menu` | Object | `<null>` |
| `_pausetest` | String | `` |
| `_bench_cam_speeds` | 32 | `[]` |

Methods: `_open_pause_menu()`, `_run_pausetest()`, `set_cam_speed(s)`

### Teams & factions

| property | type | value at dump |
|---|---|---|
| `player_team` | int | `0` |
| `_backdrop_team_hulls` | Array | `Array[0]` |
| `_danger_team` | int | `0` |
| `_team_armour` | int | `0` |

Methods: `faction_of(team)`, `apply_factions(fs)`, `_boot_steam()`, `human_team(team)`, `_team_threats(team)`, `_team_centre(team)`, `team_crate(team_id)`

### Match & menus

| property | type | value at dump |
|---|---|---|
| `menu` | Object | `<null>` |
| `tester_menu` | Object | `<CanvasLayer>` |
| `pause_menu` | Object | `<null>` |
| `_menu_backdrop` | bool | `false` |
| `_menu_town_centre` | Vector3 | `(inf, inf, inf)` |
| `_menu_pan_t` | float | `0.0` |
| `loadout_menu` | Object | `<null>` |
| `force_menu` | Object | `<null>` |
| `army_menu` | Object | `<null>` |
| `_menu_in_match` | bool | `false` |
| `sandbox` | Object | `<null>` |
| `match_over` | bool | `false` |
| `_skip_menu` | bool | `false` |
| `_force_menu` | bool | `false` |
| `_map_seed_flag` | int | `-1` |

Methods: `_release_match_sheets()`, `_open_tester_menu(reveal)`, `_tick_menu_pan(delta)`, `_open_pause_menu()`, `_quit_to_tester_menu()`, `restart_match()`, `leave_match()`, `_start_match(new_cfg)`, `_tick_skirmish(delta)`, `begin_sandbox_fight()`, `sandbox_deploy_side(team, hold, squads_out)`, `sandbox_hold(nodes, on)`, `_sandbox_command()`, `forfeit_match()`, `_print_sandbox_status()`, `net_build_match(c)`

### Multiplayer / net

| property | type | value at dump |
|---|---|---|
| `net_game` | Object | `<Node>` |
| `net_outline` | Object | `<Node>` |
| `_airstrike_net_wait` | float | `0.0` |
| `_vsync_flag` | bool | `false` |
| `_vsync_pref` | int | `1` |
| `_fp_sample_sync` | int | `0` |

Methods: `_boot_steam()`, `set_vsync(on)`, `pit_net_hit(a, b)`, `net_forfeit(win_team, reason)`, `net_shot(cls, shooter, from, to, hit_normal, did_hit, tracer, skipped, had_victim, airframe, landing)`, `net_build_match(c)`

### Weather & environment

| property | type | value at dump |
|---|---|---|
| `_ai_drain_pending` | bool | `false` |
| `_ai_drain_queued_us` | int | `0` |
| `snowfall` | Object | `<null>` |
| `_kept_snowfall` | Object | `<null>` |
| `_sun` | Object | `<DirectionalLight3D>` |
| `_env` | Object | `<Environment>` |
| `room_lights` | Object | `<Node3D>` |
| `_tracer_flight` | 32 | `[1.0, 1.0, 1.0, 1.0, 1.0, 1.0, 1.0, 1.0, 1.0, 1.0, 1.0, 1.0,` |
| `_lights` | Object | `<Node3D>` |
| `wind` | Object | `<Node>` |
| `_nosnowfall` | bool | `false` |
| `_sun_elev` | float | `-38.0` |
| `_sun_azim` | float | `-73.4` |
| `_sun_elev_set` | bool | `false` |
| `_sun_azim_set` | bool | `false` |
| `_sun_bias` | float | `0.048` |
| `_sun_nbias` | float | `0.035` |
| `_old_sun_bias` | bool | `false` |
| `_sun_dist` | float | `62.0` |
| `_sun_dist_set` | bool | `false` |
| `terrain_batch` | bool | `false` |
| `_terrain_owed` | Array | `Array[0]` |
| `_sun_shares` | Array | `Array[0]` |
| `_sun_blur_base` | float | `0.44999998807907` |
| `_no_sun_shadow` | bool | `false` |
| `_drain_first_tick` | int | `-1` |
| `window_keeper` | Object | `<Node>` |
| `_mouse_in_window` | bool | `true` |
| `_window_focused` | bool | `true` |

Methods: `rebuild_terrain()`, `rebuild_terrain_near(region, deck, owe)`, `rebuild_terrain_owed()`, `drop_terrain_owed()`, `_rebuild_terrain_near(region, deck, owe)`, `_setup_environment()`, `_push_water_sun()`, `_apply_villages_light(style)`, `_apply_style_light(style)`, `_set_light_angles(sun_elev, fill_elev, sun_azim, fill_azim)`, `_apply_sun_blur()`, `_apply_sun_bias()`, `_attach_brain(s, sq)`, `_sunk(n)`, `_drain_ai_between_physics(delta)`, `_damage_terrain(at, size, kind, power_k)`, `crush_terrain(at, radius, power, travel, min_breach_width, debris_throw)`, `_drain_geometry_updates()`, `flash_light(at, col, energy)`, `_ricochet_flight_time(distance)`, `_window_flag_given()`

## Main: all properties

| property | type | value at dump |
|---|---|---|
| `_barrel_smoke` | Object | `<MultiMeshInstance3D>` |
| `_barrel_smoke_below` | Object | `<MultiMeshInstance3D>` |
| `_barrel_rng` | Object | `<RandomNumberGenerator>` |
| `_barrel_tokens` | float | `45.0` |
| `_barrel_usec` | int | `0` |
| `_barrel_rate` | float | `90.0` |
| `_barrel_style` | int | `-1` |
| `cam_speed` | float | `1.0` |
| `cam_pitch` | float | `35.264` |
| `_pitch_c` | float | `0.8165` |
| `_pitch_s` | float | `0.5774` |
| `arena` | Object | `<null>` |
| `cover` | Object | `<null>` |
| `map` | Object | `<null>` |
| `_field_dirty` | bool | `false` |
| `_geometry_updates` | Array | `Array[0]` |
| `_blast_query` | Object | `<PhysicsRayQueryParameters3D>` |
| `squads` | Array | `Array[0]` |
| `soldiers` | Array | `Array[0]` |
| `melee` | Object | `<RefCounted>` |
| `_melee_test` | bool | `false` |
| `_melee_test_n` | int | `3` |
| `_escort_test` | bool | `false` |
| `_surrender_test` | bool | `false` |
| `_surrender_at` | float | `5.0` |
| `_surrender_t` | float | `0.0` |
| `_surrender_watch` | Object | `<null>` |
| `_surrender_forced` | bool | `false` |
| `_talk_test` | bool | `false` |
| `_talk_at` | float | `6.0` |
| `_talk_t` | float | `0.0` |
| `surrender` | Object | `<RefCounted>` |
| `interrogation` | Object | `<RefCounted>` |
| `squad_talk` | Object | `<RefCounted>` |
| `net_game` | Object | `<Node>` |
| `_escort_t` | float | `0.0` |
| `_escort_watch` | Object | `<null>` |
| `_melee_t` | float | `0.0` |
| `_melee_watch` | Vector3 | `(inf, inf, inf)` |
| `ai_scheduler` | Object | `<RefCounted>` |
| `_frame_ema_ms` | float | `6.95172848994722` |
| `_mass_steps` | int | `0` |
| `_mass_slides` | int | `0` |
| `_ai_drain_pending` | bool | `false` |
| `_ai_drain_queued_us` | int | `0` |
| `_ai_last_process_physics_frame` | int | `1846` |
| `_ai_active_population` | int | `0` |
| `vehicles` | Array | `Array[0]` |
| `cfg` | Object | `<RefCounted>` |
| `player_team` | int | `0` |
| `player_force` | int | `0` |
| `menu` | Object | `<null>` |
| `locked` | bool | `true` |
| `tester_menu` | Object | `<CanvasLayer>` |
| `tester_map` | int | `0` |
| `tester_gen` | String | `` |
| `tester_size` | int | `0` |
| `pause_menu` | Object | `<null>` |
| `_menu_backdrop` | bool | `false` |
| `_menu_town_centre` | Vector3 | `(inf, inf, inf)` |
| `_menu_pan_t` | float | `0.0` |
| `_backdrop_team_hulls` | Array | `Array[0]` |
| `_fullbackdrop` | bool | `false` |
| `_pausetest` | String | `` |
| `_no_bare_country` | bool | `false` |
| `_perf_t` | float | `0.76384` |
| `_perf_ticks0` | int | `1800` |
| `_perf_frames0` | int | `3887` |
| `music` | Object | `<Node>` |
| `_no_prefetch` | bool | `false` |
| `_prefetching` | 34 | `[]` |
| `loadout_menu` | Object | `<null>` |
| `force_menu` | Object | `<null>` |
| `army_menu` | Object | `<null>` |
| `_pending_cfg` | Object | `<null>` |
| `_menu_in_match` | bool | `false` |
| `conquest` | Object | `<null>` |
| `operation` | Object | `<null>` |
| `supply` | Object | `<null>` |
| `rts_commander` | Object | `<null>` |
| `fog` | Object | `<null>` |
| `shroud` | Object | `<null>` |
| `_noshroud` | bool | `false` |
| `roof_view` | Object | `<null>` |
| `collapse_fx` | Object | `<null>` |
| `_failing` | Array | `Array[0]` |
| `snowfall` | Object | `<null>` |
| `_kept_snowfall` | Object | `<null>` |
| `trench` | Object | `<null>` |
| `raise_owed` | Object | `<null>` |
| `rats` | nil | `<null>` |
| `tunnels` | Object | `<null>` |
| `view_below` | bool | `false` |
| `helipad` | Object | `<null>` |
| `walls` | Object | `<null>` |
| `_drowning` | Dictionary | `Dict[0]` |
| `_drowned` | int | `0` |
| `_drowned_men` | int | `0` |
| `_no_water` | bool | `false` |
| `_no_water_surface` | bool | `false` |
| `_water_depth_debug` | bool | `false` |
| `pits` | Array | `Array[0]` |
| `towers` | Array | `Array[0]` |
| `bunkers` | Array | `Array[0]` |
| `nests` | Array | `Array[0]` |
| `forts` | Array | `Array[0]` |
| `trench_mode` | Object | `<null>` |
| `sandbox` | Object | `<null>` |
| `survival` | Object | `<null>` |
| `royale` | Object | `<null>` |
| `hunt` | Object | `<null>` |
| `campaign` | Object | `<null>` |
| `studio` | Object | `<null>` |
| `studio_demo` | String | `` |
| `command` | Object | `<null>` |
| `dev_panel` | Object | `<CanvasLayer>` |
| `rts_panel` | Object | `<CanvasLayer>` |
| `expl_panel` | Object | `<CanvasLayer>` |
| `ui_panel` | Object | `<CanvasLayer>` |
| `_explpanel_on` | bool | `false` |
| `_explpanel` | String | `` |
| `match_over` | bool | `false` |
| `winner` | int | `-1` |
| `win_reason` | String | `` |
| `_rts_fielded` | Dictionary | `Dict[0]` |
| `_reinforce` | Array | `Array[0]` |
| `_corpse_at` | Dictionary | `Dict[0]` |
| `retired` | Array | `Array[0]` |
| `stretchers` | Array | `Array[0]` |
| `porter_kits` | Array | `Array[0]` |
| `cleanup_idx` | int | `2` |
| `_cleanup_force` | float | `-1.0` |
| `_retired_at` | Dictionary | `Dict[0]` |
| `_retired_head` | int | `0` |
| `_wreck_q` | Array | `Array[0]` |
| `_sinking` | Array | `Array[0]` |
| `_skip_menu` | bool | `false` |
| `_force_menu` | bool | `false` |
| `camera` | Object | `<Camera3D>` |
| `_sun` | Object | `<DirectionalLight3D>` |
| `_fill` | Object | `<DirectionalLight3D>` |
| `_env` | Object | `<Environment>` |
| `_listener` | Object | `<AudioListener3D>` |
| `_cam_pivot` | Object | `<Node3D>` |
| `_cam_arm` | Object | `<Node3D>` |
| `_cam_yaw` | float | `45.0` |
| `_turn` | Object | `<RefCounted>` |
| `_canopy_slide` | Vector2 | `(0.0, 0.0)` |
| `_slide_on` | bool | `false` |
| `_slide_at` | Vector2 | `(0.0, 0.0)` |
| `_slide_base` | Vector2 | `(0.0, 0.0)` |
| `_cam_zoom` | float | `33.0` |
| `_zoom_to` | float | `33.0` |
| `_pan_vel` | Vector3 | `(0.0, 0.0, 0.0)` |
| `_drag` | bool | `false` |
| `_follow_target` | Object | `<null>` |
| `_follow_armed` | bool | `false` |
| `_swipe_ms` | int | `-100000` |
| `_unit_cam` | Object | `<null>` |
| `debug_view` | bool | `false` |
| `anim_view` | bool | `false` |
| `score` | Array | `Array[2]` |
| `round_no` | int | `1` |
| `_model` | Object | `<PackedScene>` |
| `_anims` | Object | `<AnimationLibrary>` |
| `_danger_t` | float | `0.0` |
| `_danger_team` | int | `0` |
| `_bins` | Dictionary | `Dict[0]` |
| `quality` | Object | `<RefCounted>` |
| `frame_pacer` | Object | `<Node>` |
| `soldier_px` | float | `100.0` |
| `far_anim_zoom` | float | `0.0` |
| `_gfx_set` | bool | `false` |
| `_round_over_t` | float | `-1.0` |
| `_round_t` | float | `0.0` |
| `room_lights` | Object | `<Node3D>` |
| `_fx` | Object | `<Node3D>` |
| `_tracers` | Array | `Array[96]` |
| `_tracer_from` | Array | `Array[96]` |
| `_tracer_to` | Array | `Array[96]` |
| `_tracer_t` | Array | `Array[96]` |
| `_tracer_life` | Array | `Array[96]` |
| `_tracer_len` | Array | `Array[96]` |
| `_tracer_wide` | Array | `Array[96]` |
| `_tracer_active` | 29 | `[0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,` |
| `_tracer_ric` | 29 | `[0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,` |
| `_tracer_least` | 29 | `[0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,` |
| `_tracer_tail` | 29 | `[0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,` |
| `_tracer_streak` | bool | `true` |
| `_tracer_dir` | 36 | `[(0.0, 0.0, -1.0), (0.0, 0.0, -1.0), (0.0, 0.0, -1.0), (0.0,` |
| `_tracer_side` | 36 | `[(1.0, 0.0, 0.0), (1.0, 0.0, 0.0), (1.0, 0.0, 0.0), (1.0, 0.` |
| `_tracer_up` | 36 | `[(0.0, 1.0, 0.0), (0.0, 1.0, 0.0), (0.0, 1.0, 0.0), (0.0, 1.` |
| `_tracer_flight` | 32 | `[1.0, 1.0, 1.0, 1.0, 1.0, 1.0, 1.0, 1.0, 1.0, 1.0, 1.0, 1.0,` |
| `_tracer_val` | 32 | `[0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0,` |
| `_active_tracers` | Array | `Array[0]` |
| `_tracer_cap` | int | `48` |
| `_spark_cap` | int | `64` |
| `_puff_cap` | int | `64` |
| `_tracer_i` | int | `0` |
| `_shot_candidates` | Array | `Array[0]` |
| `_shot_sweep` | bool | `true` |
| `_shot_q_rounds` | int | `0` |
| `_shot_q_boxfall` | int | `0` |
| `_shot_q_cand` | int | `0` |
| `_shot_q_us` | int | `0` |
| `_shot_sweep_check` | bool | `false` |
| `_shot_check_rounds` | int | `0` |
| `_shot_check_bad` | int | `0` |
| `_impacts` | Object | `<Node3D>` |
| `_muzzles` | Object | `<Node3D>` |
| `_plumes` | Object | `<Node3D>` |
| `_muzzle_blasts` | Object | `<Node3D>` |
| `_cannon_blasts` | Object | `<Node3D>` |
| `_hmg_blasts` | Object | `<Node3D>` |
| `_rifle_blasts` | Object | `<Node3D>` |
| `_mortar_blasts` | Object | `<Node3D>` |
| `era_fx` | Object | `<Node3D>` |
| `_hmg_rounds` | int | `0` |
| `_building_fire` | nil | `<Node3D>` |
| `_collapse_dust_fx` | Object | `<Node3D>` |
| `_cookoffs` | Object | `<Node3D>` |
| `_ricochets` | Object | `<Node3D>` |
| `plate_hits` | int | `0` |
| `struck_blasts` | int | `0` |
| `struck_air_blasts` | int | `0` |
| `plate_deflects` | int | `0` |
| `_lights` | Object | `<Node3D>` |
| `audio` | Object | `<Node3D>` |
| `shouts` | nil | `<Node>` |
| `radio` | Object | `<Node>` |
| `crates` | Array | `Array[0]` |
| `_sparks` | Array | `Array[24]` |
| `_spark_active` | 29 | `[0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,` |
| `_active_sparks` | Array | `Array[0]` |
| `_spark_i` | int | `0` |
| `_puffs` | Object | `<MultiMeshInstance3D>` |
| `_puffs_below` | Object | `<MultiMeshInstance3D>` |
| `_debug_mesh` | Object | `<MeshInstance3D>` |
| `_explosions` | Object | `<Node3D>` |
| `_explosion_preset` | Object | `<Resource>` |
| `_shadow_flashes` | int | `0` |
| `_labels` | Array | `Array[0]` |
| `hud` | Object | `<CanvasLayer>` |
| `film` | Object | `<CanvasLayer>` |
| `bokeh` | Object | `<CanvasLayer>` |
| `turn_blur` | Object | `<CanvasLayer>` |
| `men_mask` | Object | `<Node>` |
| `net_outline` | Object | `<Node>` |
| `wind` | Object | `<Node>` |
| `meadow` | Object | `<Node>` |
| `tunnel_sound` | Object | `<Node>` |
| `_film_want` | int | `-1` |
| `_filmreel` | bool | `false` |
| `_noui` | bool | `false` |
| `_ui_want` | bool | `false` |
| `_clipcheck` | bool | `false` |
| `_clip_t` | float | `0.0` |
| `_clip_seen` | Dictionary | `Dict[0]` |
| `floor_view` | Object | `<Control>` |
| `_shot_dir` | String | `` |
| `_shot_every` | float | `2.0` |
| `_shot_t` | float | `0.0` |
| `_shot_n` | int | `0` |
| `_shot_from` | float | `0.0` |
| `_noinput` | bool | `false` |
| `_truckcam` | bool | `false` |
| `_gradcam` | bool | `false` |
| `_gradcam_impact` | bool | `false` |
| `_gradcam_grad` | bool | `false` |
| `_gradcam_bm13` | bool | `false` |
| `_gradtest` | bool | `false` |
| `_rangetest` | bool | `false` |
| `_hindtest` | bool | `false` |
| `_hindtest_mode` | String | `` |
| `_airstriketest` | bool | `false` |
| `_airstriketest_mode` | String | `` |
| `_bomber_down_at` | Vector3 | `(inf, inf, inf)` |
| `_airstrike_watch` | bool | `false` |
| `_airstrike_lane` | Array | `Array[0]` |
| `_airstrike_net_wait` | float | `0.0` |
| `_airstrike_t` | float | `0.0` |
| `_airstrike_impacts` | Array | `Array[0]` |
| `bombers` | Array | `Array[0]` |
| `_sky_keep` | float | `0.0` |
| `_sky_want` | float | `0.0` |
| `_no_sky_keep` | bool | `false` |
| `_skytest` | bool | `false` |
| `_skytest_t` | float | `0.0` |
| `_skytest_at` | Vector3 | `(inf, inf, inf)` |
| `_cam_jolt` | Object | `<RefCounted>` |
| `_hind_kill` | float | `0.0` |
| `_hind_armour_on` | bool | `false` |
| `_hind_armour_at` | Object | `<null>` |
| `_hind_armour_tanks` | Array | `Array[0]` |
| `_hind_armour_t` | float | `0.0` |
| `_hind_armour_say` | float | `0.0` |
| `_hind_door_on` | bool | `false` |
| `_hind_door_at` | Object | `<null>` |
| `_hind_door_men` | Array | `Array[0]` |
| `_hind_door_t` | float | `0.0` |
| `_hind_door_say` | float | `0.0` |
| `_hind_hits_left` | int | `0` |
| `_hind_hit_gap` | float | `9.0` |
| `_hind_lift_on` | bool | `false` |
| `_hind_lift_stage` | int | `0` |
| `_hind_lift_t` | float | `0.0` |
| `_hind_lift_hull` | Object | `<null>` |
| `_hind_lift_want` | int | `0` |
| `_hind_lift_crash` | bool | `false` |
| `_hind_lift_chaos` | bool | `false` |
| `_hind_chaos_t` | float | `0.0` |
| `_hind_leave` | bool | `false` |
| `_hind_leave_watch` | bool | `false` |
| `_hind_leave_at` | Vector3 | `(0.0, 0.0, 0.0)` |
| `_hind_leave_t` | float | `0.0` |
| `_hind_lift_max_ropes` | int | `0` |
| `_hind_lift_say` | float | `0.0` |
| `_hind_pair_on` | bool | `false` |
| `_hind_pair_t` | float | `0.0` |
| `_hind_pair_min` | float | `1000000000.0` |
| `_hind_pair_say` | float | `0.0` |
| `_hind_click` | float | `0.0` |
| `_hind_click_step` | int | `0` |
| `_hind_click_sent` | bool | `false` |
| `_hind_click_t` | float | `0.0` |
| `_hind_click_picked` | bool | `false` |
| `_hind_click_on` | bool | `false` |
| `_hindcam` | bool | `false` |
| `_mortartest` | bool | `false` |
| `_mortartest_range` | float | `95.0` |
| `_mortartest_idle` | bool | `false` |
| `_mortarcam` | bool | `false` |
| `_reqtest` | bool | `false` |
| `_armytest` | bool | `false` |
| `_showcase_arm` | bool | `false` |
| `_showcase_t` | float | `0.0` |
| `showcase` | Object | `<null>` |
| `_ringtest` | bool | `false` |
| `_devpanel` | String | `` |
| `_devpanel_on` | bool | `false` |
| `_rtspanel` | String | `` |
| `_rtspanel_on` | bool | `false` |
| `_devload` | String | `` |
| `_devload_on` | bool | `false` |
| `_devexport` | String | `` |
| `_devexport_on` | bool | `false` |
| `_roofcam` | bool | `false` |
| `_replaytest` | float | `0.0` |
| `_replay_t` | float | `0.0` |
| `_replay_step` | int | `0` |
| `_replay_round` | int | `0` |
| `_replay_modes` | bool | `false` |
| `_replay_cfg` | Object | `<null>` |
| `_replay_moved` | int | `0` |
| `_garrisontest` | bool | `false` |
| `_ridetest` | bool | `false` |
| `_ridetest_kind` | String | `` |
| `_ride_t` | float | `0.0` |
| `_ride_watch` | Vector3 | `(inf, inf, inf)` |
| `_ridetest_hull` | Object | `<null>` |
| `_ride_off_at` | float | `0.0` |
| `_ride_stage` | int | `0` |
| `_vaulttest` | bool | `false` |
| `_vaulttest_kind` | String | `` |
| `_vault_t` | float | `0.0` |
| `_vault_watch` | Vector3 | `(inf, inf, inf)` |
| `_badgetest` | bool | `false` |
| `_badge_t` | float | `0.0` |
| `_unitview` | String | `` |
| `_unitview_t` | float | `0.0` |
| `_unitview_step` | int | `0` |
| `_attacktest` | bool | `false` |
| `_attacktest_armour` | bool | `false` |
| `_attacktest_hind` | bool | `false` |
| `_attacktest_wall` | bool | `false` |
| `_attack_wall_target` | nil | `<null>` |
| `_attack_hind` | Object | `<null>` |
| `_attack_t` | float | `0.0` |
| `_attack_hover` | Object | `<null>` |
| `_attack_mark` | Object | `<null>` |
| `_attack_focus` | Vector3 | `(inf, inf, inf)` |
| `_attack_say` | float | `0.0` |
| `_walltest` | String | `` |
| `_wall_t` | float | `0.0` |
| `_wall_staked` | bool | `false` |
| `_wall_focus` | Vector3 | `(inf, inf, inf)` |
| `_pittest` | bool | `false` |
| `_pit_t` | float | `0.0` |
| `_pit_watch` | Object | `<null>` |
| `_pit_out_at` | float | `0.0` |
| `_pit_dig` | bool | `false` |
| `_pit_drone_at` | float | `0.0` |
| `_pit_swap_at` | float | `0.0` |
| `_pit_from` | Object | `<null>` |
| `_pit_swap_prev_y` | float | `inf` |
| `_pit_swap_jump` | float | `0.0` |
| `_pit_swap_left` | bool | `false` |
| `_crushtest` | bool | `false` |
| `_crush_t` | float | `0.0` |
| `_crush_hull` | Object | `<null>` |
| `_crushtest_kind` | int | `0` |
| `_crushtest_house` | bool | `false` |
| `_brewtest` | bool | `false` |
| `_brewtest_all` | bool | `false` |
| `_brew_t` | float | `0.0` |
| `_brew_hull` | Object | `<null>` |
| `_striketest` | float | `-1.0` |
| `_striketest_t` | float | `0.0` |
| `_strike_face` | Vector3 | `(inf, inf, inf)` |
| `_rictest` | float | `-1.0` |
| `_rictest_rpg` | bool | `false` |
| `_rictest_t` | float | `0.0` |
| `_ric_hull` | Object | `<null>` |
| `_ric_shots` | int | `0` |
| `_garrison_t` | float | `0.0` |
| `_garrison_target` | nil | `<null>` |
| `_mgtest` | bool | `false` |
| `_mg_t` | float | `0.0` |
| `_medictest` | bool | `false` |
| `_medic_mode` | String | `` |
| `_ammotest` | bool | `false` |
| `_ammo_mode` | String | `` |
| `_ammo_t` | float | `0.0` |
| `_aatest` | bool | `false` |
| `_aa_mode` | String | `both` |
| `_aa_t` | float | `0.0` |
| `_aa_hind` | Object | `<null>` |
| `_aa_tech` | Object | `<null>` |
| `_aa_log_t` | float | `0.0` |
| `_aa_said` | Dictionary | `Dict[0]` |
| `_aa_flinches` | int | `0` |
| `_aacam` | bool | `false` |
| `_samtest` | bool | `false` |
| `_sam_t` | float | `0.0` |
| `_ammo_truck` | Object | `<null>` |
| `_ammo_base` | Object | `<null>` |
| `_radartest` | bool | `false` |
| `_radar_mode` | String | `` |
| `_radar_t` | float | `0.0` |
| `_radar_truck` | Object | `<null>` |
| `_radar_spot` | Vector3 | `(inf, inf, inf)` |
| `_radar_done` | bool | `false` |
| `_radar_log_t` | float | `0.0` |
| `_ammo_spot` | Vector3 | `(inf, inf, inf)` |
| `_ammo_rocket_t` | float | `0.0` |
| `ammo_rockets_fired` | int | `0` |
| `_medic_t` | float | `0.0` |
| `_medic_tent` | Object | `<null>` |
| `_medic_cas` | Array | `Array[0]` |
| `_medic_shot` | bool | `false` |
| `_medic_log_t` | float | `0.0` |
| `_medic_pick` | int | `0` |
| `_medic_pin` | Vector3 | `(inf, inf, inf)` |
| `_medic_down_at` | float | `1.5` |
| `_towertest` | bool | `false` |
| `_tower_t` | float | `0.0` |
| `_bunkertest` | bool | `false` |
| `_bunker_t` | float | `0.0` |
| `_bunker_mode` | String | `` |
| `_bunker_watch` | nil | `<null>` |
| `_bunker_k` | int | `0` |
| `_tower_mode` | String | `` |
| `_tower_watch` | Object | `<null>` |
| `_tower_stage` | int | `0` |
| `_tunneltest` | bool | `false` |
| `_parltest` | bool | `false` |
| `_parl_mode` | String | `` |
| `_parl_t` | float | `0.0` |
| `_blocktest` | bool | `false` |
| `_block_mode` | String | `` |
| `_block_t` | float | `0.0` |
| `_dumptest` | bool | `false` |
| `_dump_mode` | String | `` |
| `_dump_t` | float | `0.0` |
| `_dump_stage` | int | `0` |
| `_dump_fix` | Object | `<null>` |
| `_dump_fob` | Object | `<null>` |
| `_dump_men` | Array | `Array[0]` |
| `_dump_drawer` | Object | `<null>` |
| `_dump_at` | Vector3 | `(inf, inf, inf)` |
| `_tunnel_clear_sq` | Array | `Array[0]` |
| `_tunnel_clear_shots` | int | `0` |
| `_tunnel_clear_t` | float | `0.0` |
| `_tunnel_mode` | String | `` |
| `_tunnel_t` | float | `0.0` |
| `_tunnel_stage` | int | `0` |
| `_tunnel_hatch` | Object | `<null>` |
| `_tunnel_cells` | Array | `Array[0]` |
| `_tunnel_view_t` | float | `0.0` |
| `_tunnel_fob` | Object | `<null>` |
| `_tunnel_fix` | Array | `Array[0]` |
| `_tunnel_foes` | Array | `Array[0]` |
| `_tunnel_foe_t` | float | `0.0` |
| `_tunnel_foe_i` | int | `0` |
| `_tunnel_calm` | Array | `Array[0]` |
| `_tunnel_war_t` | float | `0.0` |
| `_tunnel_war_shots` | int | `0` |
| `_tunnel_alert_peak` | int | `0` |
| `_tunnel_alert_secs` | int | `0` |
| `_tunnel_war_sq` | int | `-1` |
| `_nav_men` | Array | `Array[0]` |
| `_nav_t` | float | `0.0` |
| `_nav_inside` | int | `0` |
| `_nav_min_gap` | float | `inf` |
| `_nav_goal` | Vector3 | `(0.0, 0.0, 0.0)` |
| `_nav_routes` | Array | `Array[0]` |
| `_mg_target` | Object | `<null>` |
| `_roof_target` | nil | `<null>` |
| `_wallcam` | bool | `false` |
| `_wall_target` | nil | `<null>` |
| `_wall_i` | int | `0` |
| `_collapsetest` | float | `-1.0` |
| `_roofbreak` | float | `-1.0` |
| `_roofbreak_t` | float | `0.0` |
| `_collapse_t` | float | `0.0` |
| `_collapse_target` | nil | `<null>` |
| `_auto_quit` | float | `-1.0` |
| `_quit_backstop` | bool | `false` |
| `_combat_bench` | bool | `false` |
| `_combat_bench_started` | bool | `false` |
| `_combat_bench_contact_at` | float | `-1.0` |
| `_combat_bench_start_us` | int | `0` |
| `_combat_bench_ms` | 32 | `[]` |
| `_combat_bench_worst_ms` | float | `0.0` |
| `_combat_bench_ai_age_max_ms` | float | `0.0` |
| `_combat_bench_spikes` | Array | `Array[0]` |
| `_bench_prev_pos` | Dictionary | `Dict[0]` |
| `_bench_start_pos` | Dictionary | `Dict[0]` |
| `_bench_still_run` | Dictionary | `Dict[0]` |
| `_bench_still_s` | float | `0.0` |
| `_bench_move_s` | float | `0.0` |
| `_bench_hold_s` | float | `0.0` |
| `_bench_freeze_max` | float | `0.0` |
| `_bench_freeze_why` | String | `` |
| `_bench_probe_t` | float | `0.0` |
| `_bench_pan` | float | `0.0` |
| `_bench_pan_t` | float | `0.0` |
| `_bench_pan_dir` | Vector3 | `(0.0, 0.0, 0.0)` |
| `_bench_pan_settle` | float | `0.0` |
| `_bench_cam_last` | Vector3 | `(inf, inf, inf)` |
| `_bench_cam_speeds` | 32 | `[]` |
| `_bench_cam_ierr` | 32 | `[]` |
| `_bench_dt_prev` | float | `0.0` |
| `_bench_jit` | 32 | `[]` |
| `_bench_ticks` | 29 | `[]` |
| `_bench_last_phys_frame` | int | `0` |
| `_bench_dump` | String | `` |
| `_tick_gate` | Vector3 | `(-1.0, -1.0, -1.0)` |
| `_pending_at` | Vector3 | `(0.0, 0.0, 0.0)` |
| `_smoketest` | float | `-1.0` |
| `_smoketest_t` | float | `0.0` |
| `_bay_test_apc` | Object | `<null>` |
| `_bay_test_t` | float | `0.0` |
| `_fxtest` | float | `-1.0` |
| `_fxtest_t` | float | `0.0` |
| `_fxtest_kind` | int | `0` |
| `_fxtest_grad` | bool | `false` |
| `_fxtest_air` | bool | `false` |
| `_fxtest_size` | float | `1.0` |
| `_fxframe` | float | `0.0` |
| `_fxring` | float | `0.0` |
| `_fxring_n` | int | `0` |
| `_risetest` | float | `0.0` |
| `_risetest_t` | float | `0.0` |
| `_risetest_fling` | float | `1.0` |
| `_ducktest` | float | `0.0` |
| `_ducktest_t` | float | `0.0` |
| `_ducktest_n` | int | `0` |
| `_aidtest` | float | `0.0` |
| `_rpgtest` | float | `0.0` |
| `_rpgtest_t` | float | `0.0` |
| `_rpgtest_man` | Object | `<null>` |
| `_rpgtest_at` | Vector3 | `(inf, inf, inf)` |
| `_rpgtest_stage` | int | `-1` |
| `_rpgtest_follow` | int | `0` |
| `_explolab` | float | `-1.0` |
| `_explolab_t` | float | `0.0` |
| `_explolab_i` | int | `0` |
| `_explolab_scale` | float | `1.0` |
| `_explolab_salvo` | int | `1` |
| `_nosnowfall` | bool | `false` |
| `_no_craters` | bool | `false` |
| `_no_blast_smoke` | bool | `false` |
| `_no_turret_plume` | bool | `false` |
| `_no_cookoff_jet` | bool | `false` |
| `_no_ricochet` | bool | `false` |
| `_no_impact_fx` | bool | `false` |
| `_strikes` | Object | `<Node3D>` |
| `_no_xg_strikes` | bool | `false` |
| `shrapnel` | Object | `<Node>` |
| `_no_shrapnel` | bool | `false` |
| `frag_hits_on` | bool | `true` |
| `_frag_bursts` | bool | `false` |
| `frag_downs` | int | `0` |
| `_frag_nest` | int | `-1` |
| `_frag_kids` | int | `0` |
| `_rkttest` | float | `-1.0` |
| `_rkttest_t` | float | `0.0` |
| `_muztest` | float | `-1.0` |
| `_posetest` | bool | `false` |
| `_cartest` | bool | `false` |
| `_armourtest` | bool | `false` |
| `_armourcheck` | bool | `false` |
| `_drivecheck` | bool | `false` |
| `_digtest` | bool | `false` |
| `_staketest` | bool | `false` |
| `_wavetest` | bool | `false` |
| `_trenchfight` | bool | `false` |
| `_trenchfight_t` | float | `0.0` |
| `_animcheck` | bool | `false` |
| `_look_flag` | int | `0` |
| `_opcheck` | bool | `false` |
| `_upcheck` | bool | `false` |
| `_breachcheck` | bool | `false` |
| `_blastcheck` | bool | `false` |
| `_dronecheck` | bool | `false` |
| `_droneorders` | bool | `false` |
| `_check_tag` | String | `opcheck` |
| `_checks_failed` | int | `0` |
| `_zoom_set` | bool | `false` |
| `_pt_t` | float | `0.0` |
| `_pt_log` | float | `0.0` |
| `_pt_puff` | float | `0.0` |
| `_pt_drag` | Array | `Array[0]` |
| `_pt_drag_leg` | float | `1.0` |
| `_pt_medic` | Array | `Array[0]` |
| `_pt_signals` | Array | `Array[0]` |
| `_pt_flinch` | Array | `Array[0]` |
| `_pt_flinch_t` | float | `0.0` |
| `_pt_runners` | Array | `Array[0]` |
| `_pt_crawler` | Object | `<null>` |
| `_pt_blast` | Array | `Array[0]` |
| `_pt_blast_t` | float | `0.0` |
| `_probe_up` | int | `0` |
| `_probe_down` | int | `0` |
| `_pt_heal` | float | `0.0` |
| `_sun_elev` | float | `-38.0` |
| `_sun_azim` | float | `-73.4` |
| `_sun_elev_set` | bool | `false` |
| `_sun_azim_set` | bool | `false` |
| `_sun_bias` | float | `0.048` |
| `_sun_nbias` | float | `0.035` |
| `_old_sun_bias` | bool | `false` |
| `_compat_bias` | float | `24.0` |
| `_sun_dist` | float | `62.0` |
| `_sun_dist_set` | bool | `false` |
| `_trace` | bool | `false` |
| `_trace_prev` | Vector3 | `(inf, inf, inf)` |
| `_log` | bool | `false` |
| `_log_t` | float | `0.0` |
| `shots` | Array | `Array[2]` |
| `hits` | Array | `Array[2]` |
| `blind_shots` | Array | `Array[2]` |
| `hip_shots` | Array | `Array[2]` |
| `smoke_laid` | Array | `Array[2]` |
| `men_lifted` | int | `0` |
| `men_on_roof` | int | `0` |
| `_boot_ms` | Dictionary | `Dict[18]` |
| `_boot_us` | int | `46047184` |
| `_mapgen_page_shown` | bool | `false` |
| `_backdrop_turning` | bool | `false` |
| `unit_markers` | int | `2` |
| `unit_marks_opacity` | float | `0.8` |
| `soldier_ui` | bool | `true` |
| `water_reflect` | int | `-1` |
| `show_fps` | bool | `true` |
| `reports_on` | bool | `true` |
| `reports_name` | String | `` |
| `reports_asked` | bool | `true` |
| `save_every_report` | bool | `false` |
| `record_replays` | bool | `false` |
| `_vsync_flag` | bool | `false` |
| `_fps_pref` | int | `144` |
| `_vsync_pref` | int | `1` |
| `_reseated` | int | `0` |
| `_reseat_lost` | int | `0` |
| `terrain_batch` | bool | `false` |
| `_terrain_owed` | Array | `Array[0]` |
| `_reroute_owed` | Array | `Array[0]` |
| `_ambient_saved` | float | `-1.0` |
| `_background_saved` | Color | `(0.0, 0.0, 0.0, 1.0)` |
| `_below_lp_idx` | int | `-1` |
| `_hind_drop_on` | bool | `false` |
| `_hind_drop_t` | float | `0.0` |
| `_hind_drop_say` | float | `0.0` |
| `_hind_drop_at` | Vector3 | `(inf, inf, inf)` |
| `_hind_drop_hulls` | Array | `Array[0]` |
| `_hind_drop_spots` | Array | `Array[0]` |
| `_hind_drop_men` | Array | `Array[0]` |
| `_hind_drop_given` | bool | `false` |
| `_hind_drop_min` | float | `1000000000.0` |
| `_hind_drop_roped` | Array | `Array[2]` |
| `_structtest` | String | `` |
| `_struct_wait` | float | `0.0` |
| `_struct_hull` | Object | `<null>` |
| `_struct_target` | nil | `<null>` |
| `_struct_t` | float | `0.0` |
| `_struct_say` | float | `0.0` |
| `_struct_hp0` | float | `0.0` |
| `_wall_shots` | int | `0` |
| `_badge_target` | nil | `<null>` |
| `_fobtest` | bool | `false` |
| `_fob_t` | float | `0.0` |
| `_fob_stage` | int | `0` |
| `_fob_base` | Object | `<null>` |
| `_fob_shed` | Object | `<null>` |
| `_fob_spot` | Vector3 | `(inf, inf, inf)` |
| `_ammo_ordered_at` | float | `0.0` |
| `_ammo_last_state` | int | `-1` |
| `_ammo_last_issued` | int | `0` |
| `_ammo_men` | Array | `Array[0]` |
| `_ammo_dried` | Array | `Array[0]` |
| `_tunnel_aid_stage` | int | `0` |
| `_tunnel_aid_cas` | Array | `Array[0]` |
| `_tunnel_aid_t0` | float | `0.0` |
| `_tunnel_aid_men0` | int | `0` |
| `_tunnel_prisoner_v` | Object | `<null>` |
| `_tunnel_prisoner_t0` | float | `0.0` |
| `_tunnel_ai_exit` | Object | `<null>` |
| `_tunnel_ai_walk` | Object | `<null>` |
| `_tunnel_ai_shots` | int | `0` |
| `_tunnel_ai_dead` | Array | `Array[2]` |
| `_tunnel_enemy_stage` | int | `0` |
| `_tunnel_enemy_picket` | Object | `<null>` |
| `_tunnel_enemy_shots` | int | `0` |
| `_pit_hull` | Object | `<null>` |
| `_pit_seat_t` | float | `-1.0` |
| `_pit_log_t` | float | `0.0` |
| `_band_plants` | bool | `false` |
| `_band_belt` | bool | `false` |
| `_band_stones` | bool | `false` |
| `_band_shadow` | bool | `false` |
| `_far_plants_on` | bool | `false` |
| `_far_shadow_on` | bool | `false` |
| `_band_near` | bool | `false` |
| `_sun_shares` | Array | `Array[0]` |
| `_sun_blur_base` | float | `0.44999998807907` |
| `hull_parts` | int | `0` |
| `crewmen_spawned` | int | `0` |
| `_crew_squads` | Dictionary | `Dict[0]` |
| `_wreck_sections` | Dictionary | `Dict[0]` |
| `carriers_made` | Dictionary | `Dict[0]` |
| `_nuke_cam` | bool | `false` |
| `_nuke_cam_to` | Vector3 | `(0.0, 0.0, 0.0)` |
| `_nuke_cam_back` | bool | `false` |
| `_nuke_rumble` | Dictionary | `Dict[0]` |
| `_nuke_glare` | Dictionary | `Dict[0]` |
| `_glare_base` | Vector3 | `(-1.0, 0.0, 0.0)` |
| `_rumble_t` | float | `0.0` |
| `_nuketest` | bool | `false` |
| `_nuketest_mode` | String | `` |
| `_nuketest_wait` | float | `0.0` |
| `_fill_cam` | bool | `false` |
| `_engage` | float | `0.0` |
| `_no_flash_shadow` | bool | `false` |
| `no_rotor_bed` | bool | `false` |
| `no_jet_bed` | bool | `false` |
| `_no_cam_kick` | bool | `false` |
| `radio_chirp` | bool | `false` |
| `old_gun_sounds` | bool | `false` |
| `sound_delay` | bool | `true` |
| `gun_cracks` | bool | `true` |
| `zoom_audio` | bool | `true` |
| `gunfire_log` | bool | `false` |
| `crack_test` | bool | `false` |
| `gun_pitch` | bool | `true` |
| `far_crack` | bool | `true` |
| `far_shots` | bool | `true` |
| `far_delay` | bool | `true` |
| `far_db` | float | `0.0` |
| `land_even` | bool | `true` |
| `old_booms` | bool | `false` |
| `boom_test` | bool | `false` |
| `master_limiter` | bool | `true` |
| `old_drone_sound` | bool | `false` |
| `boom_test_drone` | bool | `false` |
| `_no_sun_shadow` | bool | `false` |
| `_no_hdr` | bool | `false` |
| `bunkers_owed` | bool | `false` |
| `_fort_t` | float | `0.0` |
| `_pit_reach` | 7 | `[P: (0.0, 0.0), S: (0.0, 0.0)]` |
| `_pit_reach_dirty` | bool | `true` |
| `pit_berm_asks` | int | `0` |
| `pit_berm_hits` | int | `0` |
| `_at_t` | float | `0.0` |
| `_at_step` | int | `0` |
| `_out_tucked` | bool | `false` |
| `_below_track` | Dictionary | `Dict[0]` |
| `_below_still_s` | Dictionary | `Dict[0]` |
| `_meshdump` | bool | `false` |
| `_prof` | Dictionary | `Dict[0]` |
| `_prof_frame` | Dictionary | `Dict[0]` |
| `_prof_on` | bool | `false` |
| `_prof_since` | int | `0` |
| `_phys_cb_start_us` | int | `0` |
| `_phys_cb_end_us` | int | `0` |
| `_proc_cb_end_us` | int | `0` |
| `_proc_marks` | Array | `Array[0]` |
| `_mark_us` | 31 | `[]` |
| `_mark_span` | 34 | `[]` |
| `_mark_spread_t` | int | `0` |
| `_win_top_seg` | String | `` |
| `_win_top_ms` | float | `0.0` |
| `_sig_end_us` | int | `82083944` |
| `_gp_start_us` | int | `82083950` |
| `_win_pre_ms` | float | `0.01` |
| `_gp_scope_us` | int | `82083957` |
| `_win_head_ms` | float | `0.008` |
| `_gp_end_us` | int | `82083994` |
| `_win_body_ms` | float | `0.053` |
| `_gp_cuts` | 31 | `[0, 0, 0, 0, 0, 0]` |
| `_win_gp` | 32 | `[]` |
| `_gp_rec` | int | `-1` |
| `_win_gp_rec` | int | `-1` |
| `_idle_top_name` | 21 | `` |
| `_idle_top_us` | int | `0` |
| `_idle_note_us` | int | `0` |
| `_win_idle_top` | String | `:0.0` |
| `_tick_end` | Object | `<null>` |
| `_spike_top_cb` | float | `0.0` |
| `_spike_top_eng` | float | `0.0` |
| `_spike_n` | int | `0` |
| `_spike_worst_ms` | float | `0.0` |
| `_spike_top_ms` | float | `0.0` |
| `_spike_top` | Dictionary | `Dict[0]` |
| `_spike_top_phys` | float | `0.0` |
| `_spike_top_proc` | float | `0.0` |
| `_measure_render` | bool | `false` |
| `_measure_armed` | bool | `false` |
| `_rscale_force` | float | `0.0` |
| `_frame_ms` | 32 | `[6.97700023651123, 6.90299987792969, 7.20900011062622, 6.659` |
| `_frame_i` | int | `156` |
| `_frame_last_us` | int | `0` |
| `_iter_hooked` | bool | `true` |
| `_it_open` | bool | `false` |
| `_it_start_us` | int | `82083908` |
| `_it_ticks` | int | `1` |
| `_last_start_us` | int | `82083908` |
| `_last_ticks` | int | `1` |
| `_last_proc_us` | int | `82083936` |
| `_last_cb_ms` | float | `0.0` |
| `_last_eng_ms` | float | `0.0` |
| `_last_phys_scopes` | Dictionary | `Dict[0]` |
| `_win_ready` | bool | `false` |
| `_win_ms` | float | `7.16` |
| `_win_ticks` | int | `0` |
| `_win_phys_ms` | float | `0.0` |
| `_win_proc_ms` | float | `7.16` |
| `_win_cb_ms` | float | `0.0` |
| `_win_eng_ms` | float | `0.0` |
| `_win_scopes` | Dictionary | `Dict[0]` |
| `_win_pcb_ms` | float | `0.0` |
| `_win_ptail_ms` | float | `0.0` |
| `_win_nodes` | int | `0` |
| `_last_nodes` | int | `0` |
| `_last_proc_scopes` | Dictionary | `Dict[0]` |
| `_danger_owed` | int | `0` |
| `idle_stats` | Dictionary | `Dict[0]` |
| `_idle_frame_had_tick` | bool | `true` |
| `_ticks_without_idle` | int | `1` |
| `_headless_run` | bool | `false` |
| `frame_pose_cost_us` | float | `40.0` |
| `frame_posed_n` | int | `0` |
| `frame_pose_eligible` | int | `0` |
| `_fp_ring2` | float | `inf` |
| `_fp_d2` | 32 | `[]` |
| `_fp_sample_k` | int | `3998` |
| `_fp_sample_sync` | int | `0` |
| `idle_wallet` | bool | `true` |
| `_idle_wallet_end` | int | `82091957` |
| `_idle_rota` | int | `0` |
| `_geom_waited` | int | `0` |
| `_drain_first_tick` | int | `-1` |
| `_adapt_scale` | float | `1.0` |
| `_adapt_t` | float | `0.0` |
| `_sim_target_off` | bool | `false` |
| `live_hz` | bool | `true` |
| `_live_hz_t` | int | `0` |
| `sim_time` | float | `0.0` |
| `heavy_queue` | bool | `true` |
| `grenades` | Array | `Array[0]` |
| `smokes` | Array | `Array[0]` |
| `_smoke_tally` | Dictionary | `Dict[0]` |
| `drones` | Array | `Array[0]` |
| `_washes` | Array | `Array[0]` |
| `mortars` | Array | `Array[0]` |
| `crushes` | int | `0` |
| `crush_kills` | int | `0` |
| `blast_kills` | int | `0` |
| `explosions` | int | `0` |
| `rockets_fired` | int | `0` |
| `shells_fired` | int | `0` |
| `_team_armour` | int | `0` |
| `_armour_t` | float | `0.0` |
| `_drive_t` | float | `0.0` |
| `_drive_leg` | int | `0` |
| `_drive_from` | Dictionary | `Dict[0]` |
| `_drive_made` | int | `0` |
| `_drive_sent` | int | `0` |
| `_drive_need` | float | `0.0` |
| `_drive_went` | float | `0.0` |
| `_drive_shuf` | int | `0` |
| `_drive_quit` | int | `0` |
| `_drive_lost` | int | `0` |
| `_log_queue` | Array | `Array[0]` |
| `_log_dust_frame` | int | `-1` |
| `_log_dust_n` | int | `0` |
| `_drownings` | int | `0` |
| `_xg_dark_lift_pin` | float | `-1.0` |
| `_xg_offs` | Dictionary | `Dict[0]` |
| `_plates_log_state` | int | `0` |
| `_car_chain` | int | `0` |
| `_room_blast_now` | bool | `false` |
| `_hand_blast_now` | bool | `false` |
| `_house_wall_now` | bool | `false` |
| `_house_plays` | int | `0` |
| `_nuke_fall_frame` | int | `-1` |
| `_nuke_falls` | int | `0` |
| `_nuke_spread` | bool | `false` |
| `_ring_last` | Dictionary | `Dict[0]` |
| `_roof_sv` | 33 | `[]` |
| `_roof_sv_for` | Object | `<null>` |
| `_roof_drops` | Array | `Array[0]` |
| `heap_freed` | int | `0` |
| `blast_in` | Vector3 | `(0.0, 0.0, 0.0)` |
| `blast_plate` | Object | `<null>` |
| `_cbins` | Array | `Array[0]` |
| `_sound_seen` | Dictionary | `Dict[0]` |
| `_sound_prune_t` | float | `8.0` |
| `_intro_t` | float | `-1.0` |
| `_intro_from` | Vector3 | `(0.0, 0.0, 0.0)` |
| `_intro_to` | Vector3 | `(0.0, 0.0, 0.0)` |
| `_intro_zoom_from` | float | `150.0` |
| `_nointro` | bool | `false` |
| `_nofullscreen` | bool | `false` |
| `perf_overlay` | Object | `<CanvasLayer>` |
| `window_keeper` | Object | `<Node>` |
| `_mouse_pos` | Vector2 | `(1349.167, 114.1667)` |
| `_mouse_seen` | bool | `true` |
| `_mouse_in_window` | bool | `true` |
| `_window_focused` | bool | `true` |
| `_noedgepan` | bool | `false` |
| `_edgepan_force` | bool | `false` |
| `_map_seed_flag` | int | `-1` |
| `_no_front` | bool | `false` |
| `_no_edge_spawn` | bool | `false` |
| `_dig_at` | Vector3 | `(inf, inf, inf)` |
| `_dig_dir` | 6 | `(0, 0)` |
| `_dig_len` | int | `6` |
| `_paint_at` | Vector3 | `(inf, inf, inf)` |
| `_paint_dir` | Vector2 | `(0.0, 0.0)` |
| `_paint_len` | float | `60.0` |
| `_paint_style` | String | `zig` |
| `_paint_kind` | String | `fire` |
| `_paint_stake` | bool | `false` |
| `_paint_at_spawn` | bool | `false` |

## Main: all methods

- `force_accent(team, force)`
- `faction_of(team)`
- `apply_factions(fs)`
- `model_for(team, look)`
- `anims_for(team, look)`
- `_update_soldier_px()`
- `_boot_steam()`
- `_ready()`
- `_on_start_requested(new_cfg)`
- `_open_survival_page(c)`
- `_on_deployed(bought)`
- `_expired()`
- `_expiry_label()`
- `_tick_perf_line(delta)`
- `_show_loading(text)`
- `_boot_locked()`
- `_settle_first_frames()`
- `_prefetch_fx(style)`
- `_prefetch_plate(into, path, data_default, flow_default, flow_if_starved)`
- `_prefetch_one(into, path)`
- `_boot_preset()`
- `_apply_fx_tier()`
- `_picture_village()`
- `_release_match_sheets()`
- `_release_fx_for_tier(preset)`
- `_await_prefetch()`
- `_boot_mark(k)`
- `_music()`
- `_open_tester_menu(reveal)`
- `_start_backdrop(still)`
- `_backdrop_hulls(small)`
- `_next_backdrop_round()`
- `_tick_menu_pan(delta)`
- `_on_tester_play(map)`
- `_on_tester_auto_battle(spectate)`
- `new_auto_battle()`
- `_open_pause_menu()`
- `_quit_to_tester_menu()`
- `restart_match()`
- `leave_match()`
- `_run_pausetest()`
- `set_graphics(preset)`
- `set_aa(mode)`
- `set_cam_speed(s)`
- `set_full_res(on)`
- `set_fps_cap(cap)`
- `set_vsync(on)`
- `set_cleanup(idx)`
- `set_unit_markers(idx)`
- `marks_opacity()`
- `set_marks_opacity(v)`
- `speech_bubbles()`
- `set_speech_bubbles(on)`
- `set_soldier_ui(on)`
- `blood_on()`
- `set_blood(on)`
- `water_reflections()`
- `set_water_reflections(on)`
- `voice_level()`
- `set_voice_level(v)`
- `_fps_line_on()`
- `set_show_fps(on)`
- `set_reports(on)`
- `set_save_every_report(on)`
- `set_record_replays(on)`
- `_replays_on_here()`
- `set_reports_name(name)`
- `set_reports_asked()`
- `master_level()`
- `effects_level()`
- `music_level()`
- `set_master_level(v)`
- `set_effects_level(v)`
- `set_hq_level(v)`
- `set_shouts_level(v)`
- `set_music_level(v)`
- `_music_on_level()`
- `_load_display_prefs()`
- `_save_display_pref(section, key, value)`
- `_tester_graphics()`
- `_tester_graphics_asked()`
- `_tester_save_graphics(preset)`
- `_show_expiry_screen(withdrawn)`
- `_check_revoked()`
- `_on_revoke_answer(result, code, _headers, body, req)`
- `_build_world()`
- `_build_view_layers()`
- `rebuild_terrain()`
- `_release_trench_slots()`
- `_reseat_trench(seats)`
- `rebuild_terrain_near(region, deck, owe)`
- `rebuild_terrain_owed()`
- `drop_terrain_owed()`
- `_old_rebuild_near()`
- `_rebuild_terrain_near(region, deck, owe)`
- `_reroute_through(region, men, hulls)`
- `_reroute_men(r)`
- `_nav_near(region)`
- `_clip_span(a, b, r)`
- `_owe_reroute(br)`
- `_pay_reroutes()`
- `_start_match(new_cfg)`
- `_build_shared_anims(target_path)`
- `_clip_travels(s, ms)`
- `_bake_hips(s, a, steps, own, frozen, root_rest, ms, rest)`
- `_setup_environment()`
- `_push_water_sun()`
- `_apply_villages_light(style)`
- `_apply_style_light(style)`
- `_set_light_angles(sun_elev, fill_elev, sun_azim, fill_azim)`
- `_setup_camera()`
- `_look_under(p)`
- `look_at_ground(p)`
- `set_showcase_view(zoom, yaw)`
- `set_cam_pitch(deg)`
- `camera_zoom()`
- `camera_position()`
- `studio_harness_tick(delta)`
- `studio_camera_tick(delta)`
- `_cam_dt(delta)`
- `studio_turn_key(e)`
- `_turn_quarter(left)`
- `studio_zoom(mult)`
- `studio_drag(rel)`
- `studio_gesture_pan(delta)`
- `studio_free_spot(p)`
- `_unquiet_frees()`
- `studio_remove_soldier(s)`
- `toggle_follow_camera(target)`
- `follow_camera(target)`
- `stop_follow_camera()`
- `camera_following()`
- `camera_follow_target()`
- `_follow_gone(t)`
- `_pan_takes_camera()`
- `cycle_unit_view(target)`
- `unit_view_mode()`
- `scope_view(t)`
- `scope_view_active()`
- `unit_view_active()`
- `view_camera()`
- `_surface_cull_mask()`
- `set_view_below(on)`
- `_set_below_lowpass(on)`
- `_tick_follow_camera(delta)`
- `_follow_truck()`
- `_follow_grad()`
- `_grad_view(v)`
- `_follow_hind()`
- `_hind_test()`
- `_hind_armour_begin(mine, half)`
- `_tick_hind_armour(delta)`
- `_hind_door_begin(mine, half)`
- `_tick_hind_door(delta)`
- `_tick_hind_kill(delta)`
- `_hind_lift_begin(mine)`
- `_hind_select_probe(h)`
- `_hind_say_leave()`
- `_nearer_centre(a, b)`
- `_tick_hind_lift(delta)`
- `_hind_drop_begin(mine)`
- `_tick_hind_drop(delta)`
- `_struct_test()`
- `_tick_struct_test(delta)`
- `_tick_hind_pair(delta)`
- `_tick_hind_click(delta)`
- `_grad_test()`
- `_range_test()`
- `_army_test()`
- `_req_test()`
- `_mortar_test()`
- `_follow_mortar()`
- `_hind_report()`
- `_aa_report()`
- `_mortar_report()`
- `_roof_cam()`
- `_wall_test(_delta)`
- `_enemy_bearing(team)`
- `_badge_test()`
- `_unit_view_test()`
- `_unit_view_clear(s)`
- `_camera_unit_target()`
- `_attack_test()`
- `_fob_test()`
- `_fob_site(near)`
- `_shed_site(base, kind)`
- `_attack_test_wall(sq)`
- `_attack_wall_hold()`
- `_attack_ready()`
- `_attack_test_hold()`
- `_fire_risetest()`
- `_fire_aidtest()`
- `_fire_ducktest()`
- `_melee_test_setup()`
- `_surrender_test_setup()`
- `_talk_test_setup()`
- `_escort_test_setup()`
- `_escort_test_watching()`
- `_ride_test()`
- `_tick_ride_test(delta)`
- `_vault_test()`
- `_vault_report()`
- `_garrison_test()`
- `_medic_test()`
- `_ammo_test()`
- `_radar_test()`
- `_tick_radar_test(delta)`
- `_aa_test()`
- `_tick_aa_test(delta)`
- `_tick_ammo_test(delta)`
- `_medic_test_versus()`
- `_medic_base_site(near, team)`
- `_medic_ring_spot(base, tent, pick)`
- `_medic_open_ground(p)`
- `_medic_tent_site(base, team)`
- `_medic_trench_spot(tent, p)`
- `_medic_cover_spot(tent, pick)`
- `_medic_finish(cell, site)`
- `_tick_medic_test(delta)`
- `_medic_at(m)`
- `_tower_test()`
- `_bunker_test()`
- `_tick_bunker_test(delta)`
- `_tick_tower_test(delta)`
- `_dump_test()`
- `_tick_dump_test(delta)`
- `_tunnel_test()`
- `_tunnel_trench(here)`
- `_tick_tunnel_test(delta)`
- `_tunnel_fixtures(men)`
- `_tunnel_fixtures_tick(men)`
- `_tunnel_war(men)`
- `_tunnel_war_tick(men)`
- `_tunnel_aid_tick(men, all_built)`
- `line_cell(i)`
- `_tunnel_prisoner(men)`
- `_tunnel_prisoner_tick(_men)`
- `_tunnel_ai_test()`
- `dead_count(team)`
- `_tunnel_ai_tick()`
- `_tunnel_clear(men)`
- `_tunnel_clear_tick(men)`
- `note_hatch_found(team, e, _now)`
- `_tunnel_enemy_test()`
- `_tunnel_enemy_tick(delta)`
- `_tower_nav_rects(t)`
- `_rect_gap(p, r)`
- `_nav_free(p)`
- `_tower_nav_static(t)`
- `_tower_nav_route(t, pair)`
- `_tower_nav_begin(t, men)`
- `_tick_tower_nav(delta)`
- `_tower_nav_cover_report(where)`
- `_mg_test()`
- `_pit_test()`
- `_pit_trace(delta)`
- `_crush_test()`
- `_brew_test()`
- `_ric_test()`
- `_pit_order_in()`
- `_pit_order_out()`
- `_pit_swap()`
- `_pit_swap_trace(v)`
- `_pit_drone()`
- `_clip_scan()`
- `_wall_cam()`
- `_strike_test()`
- `_wall_point()`
- `_roof_break(delta)`
- `_roof_break_point()`
- `_collapse_test(delta)`
- `_apply_camera()`
- `_apply_turn()`
- `_slide_canopy(turn)`
- `_canopy_turned(turn, p)`
- `_tick_turn(delta)`
- `_tick_far_view()`
- `_close_view()`
- `_apply_far_shadow()`
- `_apply_sun_blur()`
- `_ground_reach()`
- `_cam_dist(sky)`
- `_shadow_distance(sky)`
- `_apply_sun_bias()`
- `_setup_fx()`
- `_radial_texture()`
- `_puff_batch(at)`
- `spawn_trail_puff(at, girth, tint, linger)`
- `spawn_dust(at, dir, count, strength, linger, tint)`
- `ground_dust_tint()`
- `spawn_shake_off(v, amount, had, at, gun, blast)`
- `tick_shake_off(v, delta)`
- `_shake_puff(v, x, z)`
- `_shake_ground_kick(v, at, snow, coat)`
- `spawn_hull_parts(v, at, out, through, zone)`
- `_part_steel()`
- `_part_paint(team, burnt)`
- `_wheel_mesh()`
- `spawn_engine_smoke(at)`
- `spawn_crewman(team, at, v, rec)`
- `_crew_squad(team)`
- `_wreck_section(team, v, at)`
- `spawn_engineer_at(team, at)`
- `spawn_slide_dust(at, dir, count, strength, contact_side)`
- `rpg_launch_fx(from, venturi, dir, ground_y)`
- `_tick_rpgtest(delta)`
- `spawn_turret_plume(at, dir, scale, draw)`
- `spawn_muzzle_blast(at, dir, scale, kind)`
- `muzzle_blast_ready(kind)`
- `_hull_gun_blast(cls, from, to)`
- `spawn_cookoff_jet(at, axis, scale, life_scale)`
- `spawn_impact_sparks(at, incoming, normal, strength, deflected)`
- `ricochets_on()`
- `skip_gun_smoke(count)`
- `spawn_gun_smoke(at, dir, count, strength, speed, tint)`
- `spawn_barrel_smoke(at, dir, scale)`
- `_spawn_puff(at, normal)`
- `_spawn_strike_haze(at, normal)`
- `_spawn_round()`
- `_clear_munitions()`
- `owns(o)`
- `human_team(team)`
- `ai_sides()`
- `_loadout_for(team)`
- `_spawn_bought_aircraft(team, n, kind, from)`
- `_spawn_armour(team)`
- `_free_vehicle_spot(p, taken)`
- `send_to_rally(made, who, unit)`
- `rts_hull_kind(kind, team, nth, by_role)`
- `spawn_medevac(tent, at)`
- `spawn_porter(dump, i)`
- `spawn_aid_post_men(post)`
- `spawn_evac_body(dead, sq)`
- `remove_body(s)`
- `spawn_rts_infantry(team, at, kind)`
- `spawn_recon(team, at)`
- `spawn_squad_card(team, at, tool, rally)`
- `rts_class(kind)`
- `_spawn_rts_man(team, at, kind)`
- `_send_to_mates(brain, sq, from)`
- `_under_strength_squad(team, at)`
- `convert_prisoner(p, to_team, prefer)`
- `transfer_man(brain, to)`
- `unhook_soldier(p)`
- `spawn_rts_vehicle(team, at, want, factory)`
- `_note_carrier(v)`
- `carrier_turn(team)`
- `_spawn_rts_vehicle(team, at, want, factory)`
- `spawn_helicopter(team, at, facing, kind)`
- `spawn_bomber(team, from, to, seed, nuke)`
- `retire_bomber(b)`
- `call_airstrike(team, from, to)`
- `free_strikes()`
- `strikes_ready(team)`
- `on_bomb_released(_b, _i)`
- `cookoff_plates()`
- `on_bomber_down(b)`
- `zoom_max()`
- `view_zoom()`
- `view_reach(z)`
- `frame_tall()`
- `_on_screen_shape()`
- `nuke_frame(gz)`
- `_nuke_cam_off()`
- `_tick_nuke_cam(delta)`
- `call_nuke(team, at, heading, from)`
- `spawn_nuke(team, at, seed_v, elapsed, auth, heading, plan, how, from)`
- `_glare_reset()`
- `nuke_glare(level, bloom, warm, who)`
- `nuke_rumble(level, who)`
- `_rumble_offset(delta)`
- `nuke_burst(n)`
- `nuke_ring(at, radius, power, trees)`
- `nuke_trees(at, radius)`
- `nuke_house(i, warn)`
- `nuke_doom_house(i)`
- `nuke_field(at, r0, r1, when)`
- `_tick_nuke_zoom()`
- `_nuke_test()`
- `_nuke_test_joiner()`
- `inward_of(team)`
- `enemy_home(team)`
- `_sky_top()`
- `_tick_sky_keep(delta)`
- `sky_keep()`
- `view_up()`
- `kick_camera(at, power)`
- `_tick_camera_kick(delta)`
- `_airstrike_test()`
- `_tick_airstrike_watch(delta)`
- `_airstrike_report(b)`
- `_sky_test()`
- `_sky_test_pivot(ground)`
- `_tick_sky_test(delta)`
- `_spawn_squad(team, index, from, kinds, records)`
- `_recon_out(kinds, records)`
- `_spawn_squad_begin(team, index, from, kinds, records)`
- `_spawn_squad_man(st, i)`
- `_spawn_squad_end(st)`
- `_pair_mortars(team)`
- `_print_trench_status()`
- `_seed_trench_fight()`
- `_dig_test_pattern()`
- `_stake_test_pattern()`
- `_make_soldier(team, id, at, facing, in_class, leader)`
- `_attach_brain(s, sq)`
- `_home(team)`
- `_inward(team)`
- `_free_spot(p)`
- `default_objective(team, from)`
- `_opening_stand(team, lane)`
- `_on_work_finished(cell, meta)`
- `build_tank_pit(at, team, yaw)`
- `build_tower(at, team)`
- `tower_at(p, team, built_only)`
- `storey_at(p)`
- `ladder_for(a, b)`
- `clear_towers()`
- `_place_point_bunkers()`
- `build_bunker(f, team)`
- `bunker_at(p, team, built_only, grow)`
- `bunker_hit(a, b)`
- `roofed(feet)`
- `clear_bunkers()`
- `_bunker_line()`
- `_tower_line()`
- `fortify_building(b, team)`
- `_tick_forts(delta)`
- `clear_forts()`
- `build_mg_nest(at, team, facing, out)`
- `nest_at(p, team, reach)`
- `clear_nests()`
- `pit_at(p, team, built_only)`
- `pit_net_hit(a, b)`
- `pit_berm_hit(a, b)`
- `pit_hole_free(p)`
- `pit_crossed(a, b, pad)`
- `pit_ride_y(p)`
- `_on_operation_finished(w)`
- `_run_op_check()`
- `_run_anim_check()`
- `_check_storeys()`
- `_climb_probe(target)`
- `_check_storey_used()`
- `_finish_upcheck()`
- `_check_gait(s, speed, label, lo, hi)`
- `_baked_hip_drift(a)`
- `_settle(s, frames)`
- `_dump_building(b, start, goal)`
- `_free_point_in(r)`
- `_run_breach_check()`
- `_clear_ground(size)`
- `_check(what, value, lo, hi)`
- `_expect(ok, what, value, lo, hi)`
- `_spawn_car_test()`
- `_spawn_armour_test()`
- `_run_armour_check()`
- `_run_blast_check()`
- `_run_drone_check()`
- `_run_drone_orders()`
- `_operator_of(sq)`
- `_tick_armour_test(delta)`
- `_scale_man(id, at, sq, slot)`
- `_test_solid(centre, size)`
- `_spawn_pose_test()`
- `_spawn_signal_test(o)`
- `_spawn_run_test(o)`
- `_spawn_blast_test(o)`
- `_tick_signal_demo(delta)`
- `_tick_blast_demo(delta)`
- `_tick_run_demo(_delta)`
- `_test_box(base, size)`
- `_tick_pose_test(delta)`
- `_tick_drag_demo(delta)`
- `_tick_medic_demo(delta)`
- `_flat(from, to)`
- `_team_threats(team)`
- `_team_centre(team)`
- `_tick_skirmish(delta)`
- `begin_sandbox_fight()`
- `sandbox_deploy_side(team, hold, squads_out)`
- `sandbox_hold(nodes, on)`
- `_sandbox_command()`
- `_tick_rts(delta)`
- `can_forfeit()`
- `forfeit_match()`
- `can_end_battle()`
- `end_battle()`
- `end_battle_for(team)`
- `forfeit_side(team)`
- `net_forfeit(win_team, reason)`
- `rts_give_up(team, reason)`
- `on_side_out(team, _reason)`
- `_rts_alive(team)`
- `rts_side_out(had_base, bases, men, fielded)`
- `rts_defeat_reason(team)`
- `on_fob_captured(f, old_team)`
- `_tick_conquest(delta)`
- `_on_soldier_died(who)`
- `_reap_corpses()`
- `cleanup_seconds()`
- `_tick_cleanup()`
- `expire_wreck(v)`
- `_sink_and_free(n, depth, secs)`
- `_sunk(n)`
- `_reinforce_one(team)`
- `_missing_class(sq)`
- `_set_tags_visible(v)`
- `_alive(team)`
- `_standing(team)`
- `_auto_standing(team)`
- `auto_tally(team)`
- `large_battle_ai()`
- `schedule_ai_perception(brain)`
- `schedule_ai_think(brain)`
- `schedule_ai_path(brain)`
- `mass_ai_hz(job, preferred_hz)`
- `_physics_process(delta)`
- `_print_below_status()`
- `_below_wants(b)`
- `_storey_word(p)`
- `_armour_line()`
- `apply_rts_live(id, before)`
- `reissue_magazines(who)`
- `rescale_hp(list, before, now)`
- `_wall_line()`
- `_pit_line()`
- `_grad_line()`
- `_dump_meshes()`
- `_print_sandbox_status()`
- `_print_status()`
- `_perf_line()`
- `_idle_note(job)`
- `_tick_marks()`
- `_spread_marks()`
- `_top_mark_run()`
- `_spike_line()`
- `_prof_begin()`
- `_prof_end(key, t0)`
- `_prof_line()`
- `_record_frame(_delta)`
- `_fold_statics()`
- `_on_iter_physics()`
- `_on_iter_process()`
- `_tick_combat_bench_behaviour(delta)`
- `_bench_sample_pan(ms)`
- `_bench_split_stats()`
- `_bench_jit_ratio()`
- `_bench_deal_line()`
- `_bench_shots_line()`
- `_bench_split_line(sample_s)`
- `_census_paths(root)`
- `_census_subtree(root)`
- `_bench_pan_line()`
- `_start_combat_bench_sample()`
- `_finish_combat_bench()`
- `_render_time_line()`
- `_apply_render_overrides()`
- `_apply_scene_quality()`
- `_frame_ms_line()`
- `_apply_fx_quality()`
- `_count_idle(job, n)`
- `count_tick_fallback(job, n)`
- `_idle_frame_ok(_delta)`
- `_serve_animation(delta)`
- `_frame_pose_fit()`
- `_frame_pose_sampled()`
- `_frame_pose_ring(eligible, fit)`
- `_idle_spent()`
- `_idle_work(delta)`
- `_idle_job(i, delta)`
- `_idle_crawl()`
- `_idle_vehplan()`
- `_idle_dig()`
- `_idle_reroute()`
- `_idle_mind()`
- `_idle_talk(delta)`
- `_idle_shroud()`
- `_idle_tracks()`
- `_buildmask_due()`
- `_idle_buildmask()`
- `_idle_rats()`
- `_drain_ai_between_physics(delta)`
- `_tick_adaptive_scale(delta)`
- `_tick_replay_test(delta)`
- `_replay_enter()`
- `_sim_target_ms()`
- `heavy_roster()`
- `_live_hz_arg()`
- `_tick_live_hz()`
- `_ai_budget_us()`
- `_process(delta)`
- `_arg_int(arg, name, fallback)`
- `_arg_hulls(arg, name)`
- `_arg_force(arg, name, fallback)`
- `_arg_float(arg, name, fallback)`
- `_parse_args()`
- `_grab()`
- `_fade_streaks(delta, least, eye, back)`
- `_fade_fx(delta)`
- `give_crate(who)`
- `place_crate(who)`
- `take_crate(who, c)`
- `nearest_crate(who)`
- `team_crate(team_id)`
- `put_crate(team_id, at, yaw, depot)`
- `crate_at(at, reach)`
- `_track_crates()`
- `_tick_drive_check(delta)`
- `_score_drive_leg()`
- `_box_wrecks()`
- `_renav(region)`
- `_renav_near(region)`
- `_on_log(rec, what)`
- `_land_logs()`
- `_land_log(rec)`
- `_log_gone(rec)`
- `_log_dust(f)`
- `_evict_log(lg)`
- `_drown_check(delta)`
- `_drown_men(delta)`
- `on_drowning(s)`
- `on_drowned(_s)`
- `_drown_men_old(delta)`
- `_nav_carve()`
- `_docks_all()`
- `_docks_slots()`
- `_nav_block()`
- `bridge_ride_y(p)`
- `_on_roadway(p)`
- `on_bridge(p)`
- `_track_armour(delta)`
- `_armour_destination(v)`
- `_contact_centre(team)`
- `_track_grenades()`
- `register_smoke(c)`
- `smoke_blocks(a, b)`
- `_smoke_verify(a, b, out)`
- `_smoke_blocks_plain(a, b)`
- `register_drone(d)`
- `on_explosion(at, _team, normal, size, kind, sound_db, ground_shock, air, frag_seed, drone, light_tint, struck)`
- `_plates_log()`
- `_small_scar(kind, grad)`
- `_scar_ground(at, ground_y, size, scale)`
- `_car_brews_up(at)`
- `car_burst_seed()`
- `car_burst(at, spray)`
- `_damage_terrain(at, size, kind, power_k)`
- `crush_terrain(at, radius, power, travel, min_breach_width, debris_throw)`
- `_damage_structures(at, radius, power)`
- `_flat_gap(at, centre, half)`
- `_break_ground(at, radius, power, throw, ramming, min_breach_width, shake, trees, stamp)`
- `_breach_dust(at, opened, breach_r)`
- `_queue_geometry_spread(dirty, opened)`
- `_queue_geometry_update(dirty, opened)`
- `_poll_frames(at, radius, splits, crush_warning)`
- `_poll_roof_sections(b, fr)`
- `_roof_still_carried(fr, foot)`
- `_poll_roof_gables(b, fr)`
- `_gable_has_roof(b, strip)`
- `_roof_drop(b, n)`
- `_pump_roof_drops(budget_us)`
- `_drop_roof_section(b, n)`
- `_hand_back_roof_things(b)`
- `_roof_dependents(b, carriers)`
- `_foot(n)`
- `_bring_down_rest(b, gone, origin, reach, deck, held)`
- `_douse_chimney(n)`
- `_condemn_building(i)`
- `_evacuate(b)`
- `_tick_failing(delta)`
- `_distress(b, amount, shed)`
- `_collapse_building(i, sh)`
- `release_fallen(b)`
- `_announce_rubble(ids)`
- `heaps_came_down(ids)`
- `_heaps_later(rects)`
- `_free_from_heaps(rects)`
- `_evict_from(rects)`
- `_collapse_region(fr, origin, whole)`
- `_prop_in(n, region)`
- `_cut_roof(b, region)`
- `_outside(w, region)`
- `_forget_in(list, region)`
- `_wave_to(at, origin, reach)`
- `_wave_at(n, origin, reach)`
- `_stamp_collapse(field, w, origin, reach)`
- `_crush_occupants(b, region)`
- `_collapse_dust(w, origin, reach, h, deck)`
- `heap_to_hulls(heap)`
- `_after_geometry_change(dirty, opened)`
- `_drain_geometry_updates()`
- `apply_blast(at, _team, source, lethal, radius, max_damage, armour, skip, fling, steel)`
- `_frag_roll(s, at, d, radius, source, space, seen, shelter)`
- `_frag_wound(s_obj, at, source)`
- `_serve_shrapnel(delta)`
- `_serve_debris(delta)`
- `_duck_from_blast(s, at, d, lethal, radius, reach, shelter)`
- `dig_puff(at, facing)`
- `_rehearse_muzzles()`
- `_fire_explolab()`
- `_explolab_step(dir)`
- `_rehearse_rocket()`
- `camera_focus()`
- `_cloth_under(at)`
- `_deck_under(at)`
- `flash_light(at, col, energy)`
- `rotor_wash()`
- `burning_smoke()`
- `gun_flash(at, dir, scale, throw_sparks, shown)`
- `on_shot(shooter, from, to, victim, hit_normal, did_hit, tracer, airframe, flight)`
- `on_vehicle_shot(team, cls, from, to, victim, hit_normal, did_hit, tracer, airframe)`
- `_trace_shot(team, cls, shooter, from, to, victim, hit_normal, did_hit, tracer, airframe, flight)`
- `_trace_fx(cls, shooter, from, to, no_victim, hit_normal, did_hit, tracer, skip_in, airframe, landing)`
- `_strike_picture(cls, to, along, hit_normal, skipped)`
- `_suppress_round(team, cls, shooter, from, to, victim)`
- `net_shot(cls, shooter, from, to, hit_normal, did_hit, tracer, skipped, had_victim, airframe, landing)`
- `net_build_match(c)`
- `_physics_puppet(delta)`
- `_combat_fx_visible(at)`
- `_combat_trace_visible(from, to)`
- `_build_tracers()`
- `_lay_tracer(from, to, tail, wide, colour, life, skipped, least, tail_k)`
- `_lay_ricochet_tracer(at, along, normal, cls)`
- `_ricochet_travel(elapsed)`
- `_ricochet_flight_time(distance)`
- `_ricochet_curve_arg()`
- `_cone_dir(axis, half)`
- `_impact_dot(at, colour)`
- `_soldiers_near_segment(from, to, radius)`
- `_check_shot_sweep(cands, team, victim, wall, under, lo, hi, radius, from, to)`
- `_shot_targets(cands, team, victim, wall, under, lo, hi, radius, from, to)`
- `say(unit, act)`
- `on_sound(from, at, kind, hostile, db, boom_cls, boom_size, quiet)`
- `_stamp_grenade_neighbours()`
- `_stamp_hull_neighbours()`
- `_rebuild_neighbours()`
- `enemies_near(team, at, radius)`
- `enemies_near_into(team, at, radius, out)`
- `friends_near_into(team, at, radius, out)`
- `near_coarse(at, radius)`
- `_coarse_near(at, radius, skip_team)`
- `_coarse_near_into(at, radius, skip_team, out)`
- `near(at, radius)`
- `_point_seg_distance(p, a, b)`
- `_unhandled_input(e)`
- `_input(e)`
- `_notification(what)`
- `release_stuck_input()`
- `_begin_intro(fallback)`
- `_tick_intro(delta)`
- `_end_intro()`
- `_keeper()`
- `_apply_display_mode()`
- `toggle_fullscreen()`
- `is_fullscreen()`
- `display_choice()`
- `_display_pref_fullscreen()`
- `_window_flag_given()`
- `_is_fullscreen_chord(k)`
- `_edge_pan_dir()`
- `_typing_in_field()`
- `_pan(delta)`
- `_clamp_pivot()`
- `_draw_debug()`
- `_draw_anim_tags()`
- `_line(im, a, b, c)`
- `_place_front_defences()`
- `_stage_dig_at(p)`
- `_stage_paint_at(p)`
- `_place_front_round()`

## Other nodes

### /root/Main/TacticalPause
class `Node` · script `res://scripts/modes/tactical_pause.gd`  
9 properties · 22 methods · signals: none

<details><summary>properties</summary>

| property | type | value at dump |
|---|---|---|
| `game` | Object | `<Node3D>` |
| `held` | bool | `false` |
| `holds` | int | `0` |
| `lets` | int | `0` |
| `hands` | Object | `<RefCounted>` |
| `_layer` | Object | `<CanvasLayer>` |
| `_chip` | Object | `<Button>` |
| `_plate` | Object | `<MarginContainer>` |
| `_t` | float | `0.173616` |

</details>

<details><summary>methods</summary>

- `add_to(g)`
- `held_on(g)`
- `_ready()`
- `_exit_tree()`
- `serves()`
- `live()`
- `online()`
- `toggle()`
- `hold(on)`
- `_process(d)`
- `_input(e)`
- `_unhandled_input(e)`
- `hands_awake()`
- `_hands_now()`
- `_camera(e)`
- `_menu_up()`
- `_note_up()`
- `_help_up()`
- `_typing()`
- `_refresh()`
- `_place()`
- `_make_plate()`

</details>

### /root/Main/TacticalPause/PauseChip
class `CanvasLayer` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/TacticalPause/PauseChip/Pause
class `Button` · script `-`  
1 properties · 5 methods · signals: none

<details><summary>properties</summary>

| property | type | value at dump |
|---|---|---|
| `paused` | bool | `false` |

</details>

<details><summary>methods</summary>

- `_init()`
- `word()`
- `measure()`
- `set_paused(on)`
- `_draw()`

</details>

### /root/Main/TacticalPause/PauseChip/Paused
class `MarginContainer` · script `-`  
1 properties · 2 methods · signals: none

<details><summary>properties</summary>

| property | type | value at dump |
|---|---|---|
| `solid` | float | `0.62` |

</details>

<details><summary>methods</summary>

- `_ready()`
- `_draw()`

</details>

### /root/Main/TacticalPause/PauseChip/Paused/@VBoxContainer@1184
class `VBoxContainer` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/SteamLink
class `Node` · script `res://scripts/core/steam_link.gd`  
8 properties · 45 methods · signals: lobby_created, lobby_joined, lobby_match_list, lobby_chat_update, lobby_data_update, join_requested, lobby_invite, persona_state_change, lobby_message, get_ticket_for_web_api

<details><summary>properties</summary>

| property | type | value at dump |
|---|---|---|
| `api` | Object | `<Steam>` |
| `on` | bool | `true` |
| `my_id` | int | `76561198990431112` |
| `my_name` | String | `GetEmYahu` |
| `status` | int | `0` |
| `verbal` | String | `` |
| `launch_lobby` | int | `0` |
| `timeouts_set` | bool | `true` |

</details>

<details><summary>methods</summary>

- `app_id()`
- `extension_loaded()`
- `start()`
- `_set_timeouts()`
- `_read_launch_lobby()`
- `_process(_delta)`
- `name_of(steam_id)`
- `create_lobby(public, max_members)`
- `set_member_limit(lobby, n)`
- `join_lobby(lobby)`
- `leave_lobby(lobby)`
- `lobby_data(lobby, key)`
- `set_lobby_data(lobby, key, value)`
- `member_data(lobby, member, key)`
- `set_member_data(lobby, key, value)`
- `set_joinable(lobby, joinable)`
- `owner_of(lobby)`
- `members_of(lobby)`
- `request_lobbies()`
- `invite_dialog(lobby)`
- `say_in_lobby(lobby, text)`
- `ping_place()`
- `ping_between(a, b)`
- `_place_bytes(got)`
- `has_timeline()`
- `timeline_mode(m)`
- `timeline_pin(title, text, icon, priority, back_s, clip)`
- `phase_begin(id)`
- `phase_tag(tag, icon, group, priority)`
- `phase_fact(group, value, priority)`
- `phase_end()`
- `open_phase(id)`
- `open_overlay(kind)`
- `open_web(url, modal)`
- `web_ticket(identity)`
- `_re_lobby_created(result, lobby)`
- `_re_lobby_joined(lobby, permissions, locked, response)`
- `_re_lobby_match_list(lobbies)`
- `_re_lobby_chat_update(lobby, changed, maker, state)`
- `_re_lobby_data_update(success, lobby, member)`
- `_re_join_requested(lobby, friend)`
- `_re_lobby_invite(inviter, lobby, game)`
- `_re_persona_state_change(steam_id, flags)`
- `_re_lobby_message(lobby, user, message, chat_type)`
- `_re_get_ticket_for_web_api(auth_ticket, result, ticket_size, ticket_buffer)`

</details>

### /root/Main/NetLobby
class `Node` · script `res://scripts/core/net_lobby.gd`  
24 properties · 110 methods · signals: changed, list_changed, starting, ready_to_join, failed

<details><summary>properties</summary>

| property | type | value at dump |
|---|---|---|
| `link` | Object | `<Node>` |
| `lobby` | int | `0` |
| `owner_id` | int | `0` |
| `seats` | Dictionary | `Dict[36]` |
| `members` | Dictionary | `Dict[0]` |
| `colours` | Dictionary | `Dict[0]` |
| `state` | String | `open` |
| `host_id` | int | `0` |
| `games` | Array | `Array[0]` |
| `listing` | bool | `false` |
| `lines` | Array | `Array[0]` |
| `status` | String | `` |
| `public` | bool | `true` |
| `_list_t` | float | `0.0` |
| `_pending` | int | `0` |
| `_set_up` | bool | `true` |
| `hosting` | Dictionary | `Dict[0]` |
| `_honoured` | Dictionary | `Dict[0]` |
| `_match_seats` | Dictionary | `Dict[0]` |
| `seats_given_back` | int | `0` |
| `_words` | Dictionary | `Dict[0]` |
| `_words_of` | int | `0` |
| `_words_at` | int | `0` |
| `steam_asks` | int | `0` |

</details>

<details><summary>methods</summary>

- `_init()`
- `_ready()`
- `setup(with)`
- `on()`
- `in_lobby()`
- `i_am_owner()`
- `i_am_host()`
- `my_seat()`
- `seat_of(steam_id)`
- `side_of(seat)`
- `force_of(seat)`
- `royale_seats()`
- `seats_now()`
- `front_game()`
- `front_seats()`
- `step_front_seats()`
- `side_members(side)`
- `mode()`
- `name_of(steam_id)`
- `fog()`
- `set_fog(on_)`
- `conquest()`
- `set_conquest(on_)`
- `fog_level()`
- `black()`
- `step_fog()`
- `map_word()`
- `assault()`
- `set_assault(on_)`
- `soviet()`
- `set_soviet(on_)`
- `industrial()`
- `set_industrial(on_)`
- `capital()`
- `real_east()`
- `desert()`
- `desert_river()`
- `hunt()`
- `defend()`
- `hunt_layout()`
- `step_hunt_layout()`
- `step_hunt_teams()`
- `step_hunt_size()`
- `_set_layout(t, z)`
- `hunt_teams_in_play()`
- `ai_seats()`
- `ai_seat(seat)`
- `step_ai(side)`
- `ai_on(side)`
- `hunt_in_play(side)`
- `hunt_cap(seat)`
- `royale_desert()`
- `royale_river()`
- `step_royale_ground()`
- `hunt_ground()`
- `step_hunt_ground()`
- `army_of(steam_id)`
- `set_my_army(a)`
- `sandbox()`
- `royale()`
- `rts()`
- `rts_data(key)`
- `set_rts_data(key, value)`
- `next_map()`
- `set_map_word(nx, defaults)`
- `is_ready(steam_id)`
- `host(is_public)`
- `join(id)`
- `leave()`
- `take_seat(seat)`
- `set_ready(on_)`
- `start()`
- `ready_to_join_now()`
- `playing_now()`
- `joinable_now()`
- `can_start()`
- `s_id(id)`
- `reopen()`
- `invite()`
- `say(text)`
- `refresh_list()`
- `_on_created(result, id)`
- `_on_joined(id, _permissions, _locked, response)`
- `_on_list(ids)`
- `_on_chat_update(id, changed_id, _maker, chat_state)`
- `_on_data_update(_success, id, _member)`
- `_on_message(id, user, message, _type)`
- `_process(delta)`
- `_word(key)`
- `_put(key, value)`
- `_forget()`
- `_clear()`
- `_read_lobby()`
- `_parse_seats(text)`
- `_mode_from(text)`
- `_read_members()`
- `next_open(seat)`
- `_first_open_default()`
- `_arbitrate()`
- `_remember_seats()`
- `_seats_text()`
- `colours_offered()`
- `colour_at(seat)`
- `_deal()`
- `my_colour()`
- `step_my_colour(dir)`
- `_worn_but(seat)`
- `_ai_held()`
- `fit_members()`
- `_settle_colours()`

</details>

### /root/Main/NetGame
class `Node` · script `res://scripts/core/net_game.gd`  
203 properties · 161 methods · signals: none

<details><summary>properties</summary>

| property | type | value at dump |
|---|---|---|
| `game` | Object | `<Node3D>` |
| `mute` | int | `0` |
| `sent_shots` | int | `0` |
| `sent_blasts` | int | `0` |
| `sent_crushes` | int | `0` |
| `applied_shots` | int | `0` |
| `applied_blasts` | int | `0` |
| `applied_crushes` | int | `0` |
| `sent_struck` | int | `0` |
| `applied_struck` | int | `0` |
| `applied_world` | int | `0` |
| `snaps_read` | int | `0` |
| `snaps_misread` | int | `0` |
| `_misread_told` | bool | `false` |
| `_ids` | Dictionary | `Dict[0]` |
| `_force_sent` | Dictionary | `Dict[0]` |
| `_objs` | Dictionary | `Dict[0]` |
| `_next_id` | int | `1` |
| `_pending` | Array | `Array[0]` |
| `_log` | Array | `Array[0]` |
| `_fp_cache` | Dictionary | `Dict[0]` |
| `_tick_usec` | int | `0` |
| `_snap_acc` | float | `0.0` |
| `_snap_due` | bool | `false` |
| `_seq` | int | `0` |
| `_told_retired` | Dictionary | `Dict[0]` |
| `_told_sink` | Dictionary | `Dict[0]` |
| `_live` | bool | `false` |
| `_solo_stated` | bool | `false` |
| `_solo_started` | bool | `false` |
| `_rings` | Dictionary | `Dict[0]` |
| `_queue` | Array | `Array[0]` |
| `_last` | Dictionary | `Dict[0]` |
| `_last_mask` | Dictionary | `Dict[0]` |
| `_last_rt` | int | `0` |
| `_cls_cache` | Dictionary | `Dict[0]` |
| `_in_net_match` | bool | `false` |
| `_intro_due` | bool | `false` |
| `_menu_port` | int | `24650` |
| `_modetest` | bool | `false` |
| `_modetest_t` | float | `0.0` |
| `_modetest_step` | int | `0` |
| `_rematch` | bool | `false` |
| `_rematch_t` | float | `-1.0` |
| `_rematch_done` | bool | `false` |
| `_menu_note` | String | `` |
| `_menu_note_until` | int | `0` |
| `_schema_checked` | bool | `false` |
| `_menu` | Object | `<CanvasLayer>` |
| `_overlay_layer` | Object | `<null>` |
| `_status` | Object | `<null>` |
| `_overlay` | Object | `<null>` |
| `_overlay_t` | float | `0.0` |
| `_log_on` | bool | `false` |
| `_stat_t` | float | `0.0` |
| `_test_s` | float | `0.0` |
| `_test_child` | bool | `false` |
| `_test_pid` | int | `-1` |
| `_test_t0` | int | `-1` |
| `_test_hist` | Dictionary | `Dict[0]` |
| `_test_box` | Dictionary | `Dict[0]` |
| `_test_box_t` | Array | `Array[0]` |
| `_test_box_every` | int | `0` |
| `_test_pending` | Array | `Array[0]` |
| `_test_late` | float | `0.0` |
| `_test_slow_catchup` | float | `0.0` |
| `_test_tester` | bool | `false` |
| `_test_tester_map` | int | `0` |
| `_test_auto` | bool | `false` |
| `_test_hand` | bool | `false` |
| `_test_drown` | bool | `false` |
| `_test_drowned` | bool | `false` |
| `_test_free` | bool | `false` |
| `_test_freed` | bool | `false` |
| `_test_take` | bool | `false` |
| `_test_taken` | bool | `false` |
| `_test_drown_n` | int | `0` |
| `_test_handup` | bool | `false` |
| `_handup_staged` | bool | `false` |
| `_handup_n` | int | `0` |
| `_test_rope` | bool | `false` |
| `_rope_staged` | bool | `false` |
| `_rope_n` | int | `0` |
| `_test_pass` | bool | `false` |
| `_test_passed` | bool | `false` |
| `_pass_pairs` | int | `0` |
| `_test_prone` | bool | `false` |
| `_test_panic` | bool | `false` |
| `_test_jam` | bool | `false` |
| `_jam_staged` | bool | `false` |
| `_test_nestlip` | bool | `false` |
| `_nestlip_staged` | bool | `false` |
| `_nestlip_man` | Object | `<null>` |
| `_nestlip_why` | String | `` |
| `_nestlip_nest` | Object | `<null>` |
| `_nestlip_was_on` | bool | `false` |
| `_nestlip_freed` | bool | `false` |
| `_nestlip_back` | bool | `false` |
| `_nestlip_back_y` | float | `inf` |
| `_nestlip_said` | int | `0` |
| `_nestlip_say_at` | int | `0` |
| `_test_ktake` | bool | `false` |
| `_ktake_men` | Array | `Array[0]` |
| `_ktake_slots` | Array | `Array[0]` |
| `_ktake_staged` | bool | `false` |
| `_ktake_freed` | bool | `false` |
| `_prone_men` | Array | `Array[0]` |
| `_prone_stage` | int | `0` |
| `_hand_stage` | int | `0` |
| `_hand_at` | int | `0` |
| `_hand_men` | int | `0` |
| `_hand_yaws` | Dictionary | `Dict[0]` |
| `_test_byhand` | bool | `false` |
| `_byhand_grades` | int | `0` |
| `_byhand_drop_men` | int | `-1` |
| `_byhand_joiner_men` | int | `0` |
| `_byhand_preset` | Dictionary | `Dict[0]` |
| `_test_played` | bool | `false` |
| `_test_var_n` | int | `0` |
| `_test_var_ok` | int | `0` |
| `_test_var_said` | int | `0` |
| `_test_var_late` | Dictionary | `Dict[0]` |
| `_test_var_stuck` | int | `0` |
| `_follow_cam` | bool | `false` |
| `_cam_ring` | Array | `Array[0]` |
| `_cam_took` | bool | `false` |
| `_shots_dir` | String | `` |
| `_shot_t` | float | `0.0` |
| `_shot_seq` | int | `0` |
| `_shot_at` | Array | `Array[0]` |
| `_netmenu` | String | `` |
| `_menu_tick_t` | float | `0.0` |
| `_chattest` | bool | `false` |
| `_chattest_t` | float | `-1.0` |
| `_chattest_step` | int | `0` |
| `_chattest_pivot` | Vector3 | `(0.0, 0.0, 0.0)` |
| `_chattest_passed` | int | `0` |
| `_chattest_ran` | int | `0` |
| `_chat` | Object | `<null>` |
| `_roster` | Object | `<null>` |
| `_no_chat` | bool | `false` |
| `_test_chat` | Array | `Array[0]` |
| `_test_chat_sent` | bool | `false` |
| `_test_punch` | bool | `false` |
| `_test_return_written` | bool | `false` |
| `_test_let_in_ms` | int | `-1` |
| `_test_return_code` | String | `` |
| `_test_counts` | Array | `Array[0]` |
| `_test_err` | Array | `Array[0]` |
| `_test_err_walk` | Array | `Array[0]` |
| `_test_err_stand` | Array | `Array[0]` |
| `_test_stand_said` | int | `0` |
| `_test_lag_walk` | Array | `Array[0]` |
| `_test_err_aboard` | Array | `Array[0]` |
| `_test_err_afoot` | Array | `Array[0]` |
| `_test_reports` | int | `0` |
| `_test_report_t` | float | `0.0` |
| `_test_box_n` | int | `0` |
| `_test_box_ok` | int | `0` |
| `_test_box_pre_n` | int | `0` |
| `_test_box_pre_ok` | int | `0` |
| `_test_last` | Dictionary | `Dict[0]` |
| `_test_last_sent` | Array | `Array[0]` |
| `parts` | Array | `Array[72]` |
| `nuke` | Object | `<RefCounted>` |
| `vehicles_part` | Object | `<RefCounted>` |
| `works` | Object | `<RefCounted>` |
| `command` | Object | `<RefCounted>` |
| `medical` | Object | `<RefCounted>` |
| `tunnel` | Object | `<RefCounted>` |
| `blood` | Object | `<RefCounted>` |
| `helmet` | Object | `<RefCounted>` |
| `body` | Object | `<RefCounted>` |
| `_kind_part` | Dictionary | `Dict[52]` |
| `_soldier_iids` | Dictionary | `Dict[0]` |
| `campaign_part` | Object | `<RefCounted>` |
| `views_part` | Object | `<RefCounted>` |
| `_snap_seq_seen` | int | `0` |
| `smooth` | Object | `<RefCounted>` |
| `_test_box_said` | bool | `false` |
| `_lobby_host_pending` | bool | `false` |
| `_lobby_seats_wanted` | int | `0` |
| `_lobby_hold_t` | float | `0.0` |
| `_far_phase` | int | `0` |
| `flags_host_due` | bool | `false` |
| `_pk_men` | Array | `Array[0]` |
| `_pk_ids` | 30 | `[]` |
| `_catch` | Dictionary | `Dict[0]` |
| `catch_frames` | int | `0` |
| `catch_worst_ms` | int | `0` |
| `catch_secs` | float | `0.0` |
| `_cid_next` | int | `0` |
| `apply_checked` | int | `0` |
| `apply_diffs` | int | `0` |
| `rest_skips` | int | `0` |
| `rest_checked` | int | `0` |
| `rest_diffs` | int | `0` |
| `_rest_said` | int | `0` |
| `_lobby_paused` | bool | `false` |
| `_fl_len` | 32 | `[]` |
| `_fl_work` | 32 | `[]` |
| `_fl_last` | int | `0` |
| `_fl_reports` | int | `0` |

</details>

<details><summary>methods</summary>

- `setup(g)`
- `_start_from_flags(host, join, port)`
- `_check_schema()`
- `describe_match()`
- `_armies(c)`
- `fingerprint()`
- `refresh_spawn_print()`
- `_spawns_print(a)`
- `fingerprint_now()`
- `boxes_hash(a, upto)`
- `_statics()`
- `_apply_statics(d)`
- `_dump(o)`
- `_plain(v)`
- `_load(o, d)`
- `on_round_built()`
- `_reset_host()`
- `ev_shot(team, cls, shooter, from, to, had_victim, normal, did_hit, tracer, skipped, airframe, landing)`
- `ev_explosion(at, team, normal, size, kind, db, shock, air, spray, drone, struck, warm)`
- `ev_trap_seen(cell, team)`
- `ev_trap_spring(cell)`
- `ev_tunnel_collapse(cells, team)`
- `ev_crush(at, radius, power, travel, mbw, throw)`
- `ev_sound(from, at, kind, db)`
- `_rec(ev)`
- `_id_of(o)`
- `rec(ev)`
- `id_of(o)`
- `obj(id)`
- `assign_id(o)`
- `forget_id(id)`
- `bind(id, o)`
- `unbind(id)`
- `tick_usec()`
- `is_live()`
- `in_match()`
- `team_of_peer(id)`
- `force_of_peer(id)`
- `test_running()`
- `_physics_process(delta)`
- `_process(delta)`
- `_scan()`
- `_see(s, seen)`
- `_flush(except_id)`
- `_test_box_tick()`
- `_test_box_at(rt)`
- `_near_a_view(p, views)`
- `_send_snapshot()`
- `_on_client_live(id)`
- `solo_ended()`
- `_solo_physics(delta)`
- `_solo_process(delta)`
- `_solo_start()`
- `_is_world(k)`
- `_event_part(k)`
- `_v3(b, v)`
- `_gv3(b)`
- `_v3h(b, v)`
- `_gv3h(b)`
- `put_v3(b, v)`
- `get_v3(b)`
- `put_v3h(b, v)`
- `get_v3h(b)`
- `_put_event(b, ev)`
- `_get_event(b)`
- `_on_match_offered(desc)`
- `_on_match_ended(_reason)`
- `_on_closed(reason)`
- `left_match()`
- `_reset_client()`
- `_on_snap(_from, b)`
- `_misread(n, at, last_kind, bad_kind, b)`
- `_on_events(_from, b)`
- `_on_state(_from, b)`
- `_catch_done(nlog, nent, t0)`
- `catching_up()`
- `catch_share()`
- `_catch_step()`
- `_apply_world_silently(ev)`
- `_client_tick(delta)`
- `_note_jump(s, _id, a, bb, ring, ai, rt, stamp)`
- `_on_this_screen(p)`
- `_obj(id)`
- `_cls(kind)`
- `_apply_event(ev)`
- `_spawn_soldier(id, d)`
- `_retire(s)`
- `_despawn(id)`
- `_lobby_inputs()`
- `_lobby_able()`
- `_lobby_starting()`
- `_lobby_ready()`
- `_lobby_host_now()`
- `lobby_wait()`
- `lobby_cancel()`
- `lobby_waiting()`
- `_lobby_hold(delta)`
- `attach_menu(m)`
- `_refresh_menu()`
- `_tick_modetest(delta)`
- `_modetest_focus()`
- `_menu_host()`
- `_menu_join(addr)`
- `_menu_mode()`
- `_menu_copy_invite()`
- `_menu_let_in(code)`
- `_menu_copy_return()`
- `_chat_team(id)`
- `_on_chat_line(from_id, who, team, text)`
- `_tick_chattest(delta)`
- `_chat_came(text)`
- `_chat_shows(text)`
- `_chat_key(k, down)`
- `_chat_check(ok, what)`
- `_test_return_path(port)`
- `_note(t)`
- `_on_client_left(_id, who, was_live)`
- `_last_join()`
- `_save_join(addr)`
- `_tick_overlay(delta)`
- `_set_overlay(text)`
- `_status_line()`
- `_status_words()`
- `_tick_stats(delta)`
- `_follow(rt)`
- `ask_shot()`
- `_shots_due(now)`
- `_grab(path)`
- `_test_spawn_child(port)`
- `_test_record()`
- `_test_host_tick()`
- `_stage_nest_lip()`
- `_watch_nest_lip()`
- `_dig_front(team)`
- `_stage_pass()`
- `_stage_handup()`
- `_stage_rope()`
- `_open_round(p, r)`
- `_pass_man(at)`
- `_stage_drown()`
- `_stage_free()`
- `_stage_take()`
- `_stage_ktake(t)`
- `_stage_prone(t)`
- `_on_note(_from, b)`
- `_test_judge(r)`
- `rifle_tag(s)`
- `_hist_at(id, rt)`
- `_counts_at(rt)`
- `_test_hand_tick(now)`
- `_byhand_red_men()`
- `_byhand_bring()`
- `_test_hand_judge()`
- `_test_finish()`
- `_test_chat_finish()`
- `_test_check(ok, what)`
- `_test_leave_judge()`
- `_test_frame()`
- `_test_frame_line()`
- `_test_quit(code)`
- `_test_child_tick(delta)`

</details>

### /root/Main/NetGame/NetSession
class `Node` · script `res://scripts/core/net.gd`  
86 properties · 111 methods · signals: status, match_offered, match_ended, client_live, seated_late, peers_changed, client_left, refused, closed, chat

<details><summary>properties</summary>

| property | type | value at dump |
|---|---|---|
| `left_team` | int | `-1` |
| `left_force` | int | `0` |
| `hold_game` | bool | `false` |
| `_held_game` | Array | `Array[0]` |
| `held_most` | int | `0` |
| `describe_match` | 25 | `Node(NetGame)::describe_match` |
| `fingerprint` | 25 | `Node(NetGame)::fingerprint` |
| `team_of` | 25 | `Node(NetGame)::_chat_team` |
| `handlers` | Dictionary | `Dict[10]` |
| `stage` | int | `0` |
| `my_name` | String | `GEORGE-CLARK-PC` |
| `last_reason` | String | `` |
| `last_status` | String | `` |
| `host_name` | String | `` |
| `my_id` | int | `0` |
| `clients` | Dictionary | `Dict[0]` |
| `lan_hosts` | Dictionary | `Dict[0]` |
| `_mp` | Object | `<null>` |
| `_peer` | Object | `<null>` |
| `transport` | int | `0` |
| `my_team` | int | `-1` |
| `my_force` | int | `0` |
| `watching` | bool | `false` |
| `human_sides` | Array | `Array[0]` |
| `side_forces` | Array | `Array[0]` |
| `ai_forces` | Array | `Array[0]` |
| `seat_place` | Dictionary | `Dict[0]` |
| `_steam_join_t` | float | `0.0` |
| `_steam_retry_t` | float | `0.0` |
| `_steam_said_s` | int | `-1` |
| `_port` | int | `24650` |
| `_address` | String | `` |
| `_beacon` | Object | `<null>` |
| `_listen` | Object | `<null>` |
| `_beacon_t` | float | `0.0` |
| `_ping_t` | float | `0.0` |
| `_pings_sent` | int | `0` |
| `_clock_samples` | Array | `Array[0]` |
| `_offset_usec` | int | `0` |
| `rtt_ms` | float | `0.0` |
| `_sent` | Dictionary | `Dict[0]` |
| `_recv` | Dictionary | `Dict[0]` |
| `_stats_t` | float | `30.7690630000017` |
| `_heard` | Dictionary | `Dict[0]` |
| `_cut` | Dictionary | `Dict[0]` |
| `cuts` | int | `0` |
| `catchups` | Array | `Array[0]` |
| `_in_poll` | bool | `false` |
| `host_versus` | bool | `false` |
| `upnp_state` | String | `` |
| `upnp_why` | String | `` |
| `public_ip` | String | `` |
| `_upnp` | Object | `<null>` |
| `_upnp_thread` | Object | `<null>` |
| `_upnp_port` | int | `0` |
| `nat` | Object | `<null>` |
| `_opening` | bool | `false` |
| `_internet_asked` | bool | `false` |
| `_hold_for_let_in` | bool | `false` |
| `stun_ip` | String | `` |
| `stun_port` | int | `0` |
| `nat_mapping` | String | `` |
| `inbound` | String | `` |
| `firewall_note` | String | `` |
| `_keep` | Array | `Array[0]` |
| `_keep_t` | float | `0.0` |
| `punching` | Dictionary | `Dict[0]` |
| `_punch_t` | float | `0.0` |
| `return_code` | String | `` |
| `_join_targets` | Array | `Array[0]` |
| `_join_i` | int | `0` |
| `_join_local` | int | `0` |
| `_join_seen` | Array | `Array[0]` |
| `_join_mapping` | String | `` |
| `_join_patient` | bool | `false` |
| `_join_t0` | int | `0` |
| `_join_try_t` | float | `0.0` |
| `_join_line_t` | float | `0.0` |
| `_chat_times` | Dictionary | `Dict[0]` |
| `three_stand_in` | Array | `Array[0]` |
| `seats_stand_in` | Array | `Array[0]` |
| `lag_ms` | int | `0` |
| `_lag_jitter_ms` | int | `0` |
| `_lag_loss` | float | `0.0` |
| `_lagged` | Array | `Array[0]` |
| `_lag_read` | bool | `false` |

</details>

<details><summary>methods</summary>

- `ensure(parent, deferred)`
- `is_host()`
- `tells()`
- `is_client()`
- `puppet()`
- `host_usec()`
- `_init()`
- `_exit_tree()`
- `host(port, upnp, stun)`
- `_open_server()`
- `_tick_opening(delta)`
- `host_steam()`
- `steam_client_of(host_steam_id)`
- `join_steam(host_steam_id)`
- `_steam_peer()`
- `_tick_join_steam(delta)`
- `_close_peer_keep_role()`
- `_enet()`
- `_forces_stand_in(args)`
- `_has_prefix(args, prefix)`
- `_three_seat_free(except)`
- `_seat_enet(id)`
- `stand_in_force()`
- `_seat_peer(id)`
- `join(address, port)`
- `_client_attempt()`
- `_tick_join(delta)`
- `_join_line(waited)`
- `_fail_join(why)`
- `stop(reason)`
- `_attach(peer)`
- `_close_peer()`
- `_process(delta)`
- `packet(kind)`
- `wire_bytes(b)`
- `send(b, to, snapshot)`
- `has_live_clients()`
- `silence_ms(id)`
- `_tick_watchdog()`
- `_hold_packet(kind, from, body)`
- `release_game(deliver)`
- `_silence_limit(id)`
- `caught_up(world, men, ms)`
- `_on_caught_up(from, b)`
- `_lag_setup()`
- `_tick_lag()`
- `_on_packet(from, data)`
- `_on_packet_now(from, data)`
- `_on_peer_connected(id)`
- `_on_peer_disconnected(id)`
- `_on_connected()`
- `_on_failed()`
- `_failed_now()`
- `_on_server_gone()`
- `_server_gone_now()`
- `_on_hello(from, b)`
- `_offer(id)`
- `offer_match()`
- `end_match(reason)`
- `_on_welcome(b)`
- `built()`
- `_on_ready(from, b)`
- `fingerprint_diff(a, b)`
- `_on_live()`
- `_on_endmatch(b)`
- `_reject(id, reason)`
- `_on_reject(b)`
- `_on_bye(from, b)`
- `_on_ping(from, b)`
- `_on_pong(b)`
- `clock_settled()`
- `_start_beacon()`
- `_stop_beacon()`
- `_tick_beacon(delta)`
- `listen_lan(on)`
- `_tick_listen()`
- `_others(except)`
- `_start_upnp(upnp)`
- `_upnp_work(port, upnp, exe)`
- `_upnp_done(u, r)`
- `firewall_check(exe)`
- `_close_upnp()`
- `_shared_address(ip)`
- `reach_lines()`
- `invite()`
- `invite_is_tailscale()`
- `let_in(code)`
- `_tick_punch(delta)`
- `tailscale_ip()`
- `invite_code(ip, port, port2)`
- `decode_invite(code)`
- `decode_invite_all(code)`
- `return_code_for(ip, port)`
- `decode_return(code)`
- `_pack(ip, port)`
- `_unpack(s)`
- `_nibble(ip, port)`
- `_nibble16(v)`
- `local_address(ip)`
- `send_chat(text)`
- `_relay_chat(from_id, who, text, except)`
- `_on_chat(from, b)`
- `_chat_allowed(id)`
- `clean_chat(t)`
- `clean_name(t)`
- `address_line()`
- `_steam_name()`
- `_machine_name()`
- `_say(text)`
- `take_stats()`
- `_kind_name(k)`

</details>

### /root/Main/NetGame/ReplayRec
class `Node` · script `res://scripts/core/replay_rec.gd`  
18 properties · 20 methods · signals: none

<details><summary>properties</summary>

| property | type | value at dump |
|---|---|---|
| `game` | Object | `<Node3D>` |
| `net` | Object | `<Node>` |
| `_f` | Object | `<null>` |
| `_flush_t` | float | `0.0` |
| `_trace_t` | float | `0.0` |
| `traces` | int | `0` |
| `_writing` | int | `-1` |
| `_was_paused` | bool | `false` |
| `_file_bytes` | int | `0` |
| `_cut` | bool | `false` |
| `_full` | bool | `false` |
| `_opened_us` | int | `0` |
| `_pause_test_phase` | int | `0` |
| `_solo_file` | bool | `false` |
| `_live_us` | int | `0` |
| `_last_us` | int | `0` |
| `_paused_us` | int | `0` |
| `_pause_from` | int | `0` |

</details>

<details><summary>methods</summary>

- `_arg(prefix)`
- `_dir_arg()`
- `_add(kind, t, data)`
- `solo_sent(b, to)`
- `sent(data, to, kind)`
- `packet(data)`
- `arm(g, ng)`
- `solo_close(why)`
- `setup(g, ng)`
- `_open_solo(g, ng)`
- `_prune()`
- `_process(delta)`
- `_pause_test()`
- `_trace()`
- `_flush_async()`
- `_write_job(f, chunk)`
- `_write_now(data)`
- `_settle()`
- `_close()`
- `_exit_tree()`

</details>

### /root/Main/DestructionClock
class `Node` · script `-`  
0 properties · 2 methods · signals: none

<details><summary>methods</summary>

- `_init()`
- `_process(delta)`

</details>

### /root/Main/FramePacer
class `Node` · script `res://scripts/core/frame_pacer.gd`  
24 properties · 15 methods · signals: none

<details><summary>properties</summary>

| property | type | value at dump |
|---|---|---|
| `game` | Object | `<Node3D>` |
| `_next` | int | `0` |
| `_margin` | int | `1500` |
| `_late_peak` | int | `0` |
| `_woke` | int | `0` |
| `_work_max` | int | `0` |
| `_sec_t0` | int | `0` |
| `_sec_frames` | int | `0` |
| `_sec_work` | int | `0` |
| `_sec_slept` | int | `0` |
| `_sec_late` | int | `0` |
| `last_fps` | float | `0.0` |
| `last_work_ms` | float | `0.0` |
| `last_late_share` | float | `0.0` |
| `_bad_secs` | int | `0` |
| `free` | bool | `false` |
| `_work_avg` | float | `0.0` |
| `_held_tick` | bool | `false` |
| `_kind` | int | `0` |
| `_kind_work` | 33 | `[0.0, 0.0]` |
| `_kind_n` | 30 | `[0, 0]` |
| `_end` | int | `0` |
| `_tick_max` | int | `0` |
| `last_tick_ms` | float | `0.0` |

</details>

<details><summary>methods</summary>

- `holds_cap()`
- `engine_cap(cap, vsync)`
- `start(g)`
- `physics_ms()`
- `_ready()`
- `_holding_ticks()`
- `_cap()`
- `_physics_process(_delta)`
- `_process(_delta)`
- `_hold(kind)`
- `_hold_end(kind, now, period)`
- `_wait_until(mark, now)`
- `_watch(now, work, period)`
- `_hand_off(fps, cap, work_ms)`
- `take_work_max()`

</details>

### /root/Main/ActDealClock
class `Node` · script `-`  
6 properties · 7 methods · signals: none

<details><summary>properties</summary>

| property | type | value at dump |
|---|---|---|
| `_first` | int | `82083907` |
| `_ticks` | int | `1` |
| `_end` | int | `82090711` |
| `_pre_frame` | int | `3997` |
| `_main_thread` | int | `1` |
| `_phase` | int | `3` |

</details>

<details><summary>methods</summary>

- `_ready()`
- `_close()`
- `_on_tick()`
- `_on_frame()`
- `_process(_delta)`
- `_on_pre_draw()`
- `_on_post_draw()`

</details>

### /root/Main/ScreenFill
class `Node` · script `res://scripts/core/screen_fill.gd`  
1 properties · 16 methods · signals: none

<details><summary>properties</summary>

| property | type | value at dump |
|---|---|---|
| `game` | Object | `<Node3D>` |

</details>

<details><summary>methods</summary>

- `on()`
- `set_on(v)`
- `apply(win)`
- `_init()`
- `_enter_tree()`
- `_exit_tree()`
- `_ready()`
- `_process(_delta)`
- `follow()`
- `face()`
- `aspect(vp)`
- `frame(vp)`
- `tall(vp)`
- `reach(z, vp)`
- `reach_scale(vp)`
- `zoom_cap(vp)`

</details>

### /root/Main/@WorldEnvironment@4
class `WorldEnvironment` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/@DirectionalLight3D@5
class `DirectionalLight3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/@DirectionalLight3D@6
class `DirectionalLight3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/CamPivot
class `Node3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/CamPivot/@Node3D@7
class `Node3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/CamPivot/@Node3D@7/@Camera3D@8
class `Camera3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/CamPivot/Listener
class `AudioListener3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/FX
class `Node3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/FX/@MeshInstance3D@9
class `MeshInstance3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/FX/@MeshInstance3D@10
class `MeshInstance3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/FX/@MeshInstance3D@11
class `MeshInstance3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/FX/@MeshInstance3D@12
class `MeshInstance3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/FX/@MeshInstance3D@13
class `MeshInstance3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/FX/@MeshInstance3D@14
class `MeshInstance3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/FX/@MeshInstance3D@15
class `MeshInstance3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/FX/@MeshInstance3D@16
class `MeshInstance3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/FX/@MeshInstance3D@17
class `MeshInstance3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/FX/@MeshInstance3D@18
class `MeshInstance3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/FX/@MeshInstance3D@19
class `MeshInstance3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/FX/@MeshInstance3D@20
class `MeshInstance3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/FX/@MeshInstance3D@21
class `MeshInstance3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/FX/@MeshInstance3D@22
class `MeshInstance3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/FX/@MeshInstance3D@23
class `MeshInstance3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/FX/@MeshInstance3D@24
class `MeshInstance3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/FX/@MeshInstance3D@25
class `MeshInstance3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/FX/@MeshInstance3D@26
class `MeshInstance3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/FX/@MeshInstance3D@27
class `MeshInstance3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/FX/@MeshInstance3D@28
class `MeshInstance3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/FX/@MeshInstance3D@29
class `MeshInstance3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/FX/@MeshInstance3D@30
class `MeshInstance3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/FX/@MeshInstance3D@31
class `MeshInstance3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/FX/@MeshInstance3D@32
class `MeshInstance3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/FX/@MeshInstance3D@33
class `MeshInstance3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/FX/@MeshInstance3D@34
class `MeshInstance3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/FX/@MeshInstance3D@35
class `MeshInstance3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/FX/@MeshInstance3D@36
class `MeshInstance3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/FX/@MeshInstance3D@37
class `MeshInstance3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/FX/@MeshInstance3D@38
class `MeshInstance3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/FX/@MeshInstance3D@39
class `MeshInstance3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/FX/@MeshInstance3D@40
class `MeshInstance3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/FX/@MeshInstance3D@41
class `MeshInstance3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/FX/@MeshInstance3D@42
class `MeshInstance3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/FX/@MeshInstance3D@43
class `MeshInstance3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/FX/@MeshInstance3D@44
class `MeshInstance3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/FX/@MeshInstance3D@45
class `MeshInstance3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/FX/@MeshInstance3D@46
class `MeshInstance3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/FX/@MeshInstance3D@47
class `MeshInstance3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/FX/@MeshInstance3D@48
class `MeshInstance3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/FX/@MeshInstance3D@49
class `MeshInstance3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/FX/@MeshInstance3D@50
class `MeshInstance3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/FX/@MeshInstance3D@51
class `MeshInstance3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/FX/@MeshInstance3D@52
class `MeshInstance3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/FX/@MeshInstance3D@53
class `MeshInstance3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/FX/@MeshInstance3D@54
class `MeshInstance3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/FX/@MeshInstance3D@55
class `MeshInstance3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/FX/@MeshInstance3D@56
class `MeshInstance3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/FX/@MeshInstance3D@57
class `MeshInstance3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/FX/@MeshInstance3D@58
class `MeshInstance3D` · script `-`  
0 properties · 0 methods · signals: none

### None
class `None` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/@MeshInstance3D@130
class `MeshInstance3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/CannonHitFX
class `Node3D` · script `res://scripts/fx/cannon_hit_fx.gd`  
7 properties · 5 methods · signals: none

<details><summary>properties</summary>

| property | type | value at dump |
|---|---|---|
| `game` | Object | `<Node3D>` |
| `_mesh` | Array | `Array[20]` |
| `_age` | 32 | `[-1.0, -1.0, -1.0, -1.0, -1.0, -1.0, -1.0, -1.0, -1.0, -1.0,` |
| `_life` | 32 | `[0.20000000298023, 0.20000000298023, 0.20000000298023, 0.200` |
| `_born` | 31 | `[0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0]` |
| `_next` | int | `0` |
| `_rng` | Object | `<RandomNumberGenerator>` |

</details>

<details><summary>methods</summary>

- `of(g)`
- `_ready()`
- `hit(at, incoming, normal, size, deck_y, air)`
- `net_send(g, at, dir, n, size, air)`
- `_process(delta)`

</details>

### /root/Main/CannonHitFX/@MeshInstance3D@871
class `MeshInstance3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/CannonHitFX/@MeshInstance3D@872
class `MeshInstance3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/CannonHitFX/@MeshInstance3D@873
class `MeshInstance3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/CannonHitFX/@MeshInstance3D@874
class `MeshInstance3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/CannonHitFX/@MeshInstance3D@875
class `MeshInstance3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/CannonHitFX/@MeshInstance3D@876
class `MeshInstance3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/CannonHitFX/@MeshInstance3D@877
class `MeshInstance3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/CannonHitFX/@MeshInstance3D@878
class `MeshInstance3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/CannonHitFX/@MeshInstance3D@879
class `MeshInstance3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/CannonHitFX/@MeshInstance3D@880
class `MeshInstance3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/CannonHitFX/@MeshInstance3D@881
class `MeshInstance3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/CannonHitFX/@MeshInstance3D@882
class `MeshInstance3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/CannonHitFX/@MeshInstance3D@883
class `MeshInstance3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/CannonHitFX/@MeshInstance3D@884
class `MeshInstance3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/CannonHitFX/@MeshInstance3D@885
class `MeshInstance3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/CannonHitFX/@MeshInstance3D@886
class `MeshInstance3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/CannonHitFX/@MeshInstance3D@887
class `MeshInstance3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/CannonHitFX/@MeshInstance3D@888
class `MeshInstance3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/CannonHitFX/@MeshInstance3D@889
class `MeshInstance3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/CannonHitFX/@MeshInstance3D@890
class `MeshInstance3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Audio
class `Node3D` · script `res://scripts/fx/audio.gd`  
41 properties · 40 methods · signals: none

<details><summary>properties</summary>

| property | type | value at dump |
|---|---|---|
| `enabled` | bool | `true` |
| `listener_at` | Vector3 | `(0.0, 0.0, 0.0)` |
| `zoom` | float | `33.0` |
| `zoom_audio` | bool | `true` |
| `delay_scale` | float | `1.0` |
| `far_delay` | bool | `true` |
| `_later` | Array | `Array[0]` |
| `game` | Object | `<Node3D>` |
| `gunfire` | nil | `<RefCounted>` |
| `vehicles` | nil | `<RefCounted>` |
| `helis` | nil | `<RefCounted>` |
| `_bank` | Dictionary | `Dict[26]` |
| `_players` | Array | `Array[64]` |
| `_free_at` | 33 | `[-1.0, -1.0, -1.0, -1.0, -1.0, -1.0, -1.0, -1.0, -1.0, -1.0,` |
| `_ends_at` | 33 | `[-1.0, -1.0, -1.0, -1.0, -1.0, -1.0, -1.0, -1.0, -1.0, -1.0,` |
| `_src` | 36 | `[(0.0, 0.0, 0.0), (0.0, 0.0, 0.0), (0.0, 0.0, 0.0), (0.0, 0.` |
| `_pri` | 30 | `[-1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1,` |
| `_gen` | 30 | `[0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,` |
| `_tw` | Array | `Array[64]` |
| `_last` | Dictionary | `Dict[0]` |
| `_t` | float | `30.7690630000017` |
| `_warned` | bool | `false` |
| `_cam_seen` | 12 | `(0.0, 0.0, 0.0, 33.0)` |
| `_cam_frame` | int | `1` |
| `_gp` | Array | `Array[80]` |
| `_gsrc` | 36 | `[(0.0, 0.0, 0.0), (0.0, 0.0, 0.0), (0.0, 0.0, 0.0), (0.0, 0.` |
| `_gdb` | 32 | `[0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0,` |
| `_gd` | 32 | `[0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0,` |
| `_ggen` | 30 | `[0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,` |
| `_gpri` | 30 | `[0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,` |
| `_gend` | 33 | `[-1.0, -1.0, -1.0, -1.0, -1.0, -1.0, -1.0, -1.0, -1.0, -1.0,` |
| `_glev` | 32 | `[-99.0, -99.0, -99.0, -99.0, -99.0, -99.0, -99.0, -99.0, -99` |
| `_glaw` | 32 | `[5.0, 5.0, 5.0, 5.0, 5.0, 5.0, 5.0, 5.0, 5.0, 5.0, 5.0, 5.0,` |
| `_gref` | 32 | `[20.0, 20.0, 20.0, 20.0, 20.0, 20.0, 20.0, 20.0, 20.0, 20.0,` |
| `_gtw` | Array | `Array[80]` |
| `_beds` | Array | `Array[0]` |
| `_bed_src` | 36 | `[]` |
| `_bed_stem` | Array | `Array[0]` |
| `_bed_live` | 29 | `[]` |
| `_bed_tw` | Array | `Array[0]` |
| `_loops` | Dictionary | `Dict[0]` |

</details>

<details><summary>methods</summary>

- `_ready()`
- `_process(delta)`
- `play(stem, at, pitch, db)`
- `_level(spec, db)`
- `_placed(at)`
- `_virtual(d, floor_m)`
- `_floor()`
- `gun_distance(h)`
- `gun_level(d)`
- `play_gun(stream, at, db, rate, pri, pan, dull, law, ref, from, bus_name)`
- `_arm_gun(slot, gen, stream, rate, pan, dull, bus_name, from)`
- `_quietest(pri)`
- `_reserve()`
- `_give(i, time)`
- `_kill_gun_tween(i)`
- `gun_free()`
- `gun_alive(slot, gen)`
- `move_gun(slot, gen, at)`
- `keep_gun(slot, gen, until)`
- `fade_gun(slot, gen, time)`
- `_place_gun(i)`
- `gun_voices_busy()`
- `master_limit(on)`
- `play_far(stem, at, pitch, db)`
- `now()`
- `voices_busy()`
- `_arm(slot, gen, stream, pos, vol, rate, bus_name)`
- `_kill_tween(slot)`
- `_claim(pri)`
- `bed_start(stem)`
- `bed_set(id, at, db, pitch)`
- `bed_stop(id, fade)`
- `beds_live()`
- `_looped(stem, base)`
- `_kill_bed_tween(slot)`
- `_new_player()`
- `_new_gun_player()`
- `summary()`
- `_exit_tree()`
- `stop_all()`

</details>

### /root/Main/Audio/@AudioStreamPlayer3D@904
class `AudioStreamPlayer3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Audio/@AudioStreamPlayer3D@905
class `AudioStreamPlayer3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Audio/@AudioStreamPlayer3D@906
class `AudioStreamPlayer3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Audio/@AudioStreamPlayer3D@907
class `AudioStreamPlayer3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Audio/@AudioStreamPlayer3D@908
class `AudioStreamPlayer3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Audio/@AudioStreamPlayer3D@909
class `AudioStreamPlayer3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Audio/@AudioStreamPlayer3D@910
class `AudioStreamPlayer3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Audio/@AudioStreamPlayer3D@911
class `AudioStreamPlayer3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Audio/@AudioStreamPlayer3D@912
class `AudioStreamPlayer3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Audio/@AudioStreamPlayer3D@913
class `AudioStreamPlayer3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Audio/@AudioStreamPlayer3D@914
class `AudioStreamPlayer3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Audio/@AudioStreamPlayer3D@915
class `AudioStreamPlayer3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Audio/@AudioStreamPlayer3D@916
class `AudioStreamPlayer3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Audio/@AudioStreamPlayer3D@917
class `AudioStreamPlayer3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Audio/@AudioStreamPlayer3D@918
class `AudioStreamPlayer3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Audio/@AudioStreamPlayer3D@919
class `AudioStreamPlayer3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Audio/@AudioStreamPlayer3D@920
class `AudioStreamPlayer3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Audio/@AudioStreamPlayer3D@921
class `AudioStreamPlayer3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Audio/@AudioStreamPlayer3D@922
class `AudioStreamPlayer3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Audio/@AudioStreamPlayer3D@923
class `AudioStreamPlayer3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Audio/@AudioStreamPlayer3D@924
class `AudioStreamPlayer3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Audio/@AudioStreamPlayer3D@925
class `AudioStreamPlayer3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Audio/@AudioStreamPlayer3D@926
class `AudioStreamPlayer3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Audio/@AudioStreamPlayer3D@927
class `AudioStreamPlayer3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Audio/@AudioStreamPlayer3D@928
class `AudioStreamPlayer3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Audio/@AudioStreamPlayer3D@929
class `AudioStreamPlayer3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Audio/@AudioStreamPlayer3D@930
class `AudioStreamPlayer3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Audio/@AudioStreamPlayer3D@931
class `AudioStreamPlayer3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Audio/@AudioStreamPlayer3D@932
class `AudioStreamPlayer3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Audio/@AudioStreamPlayer3D@933
class `AudioStreamPlayer3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Audio/@AudioStreamPlayer3D@934
class `AudioStreamPlayer3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Audio/@AudioStreamPlayer3D@935
class `AudioStreamPlayer3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Audio/@AudioStreamPlayer3D@936
class `AudioStreamPlayer3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Audio/@AudioStreamPlayer3D@937
class `AudioStreamPlayer3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Audio/@AudioStreamPlayer3D@938
class `AudioStreamPlayer3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Audio/@AudioStreamPlayer3D@939
class `AudioStreamPlayer3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Audio/@AudioStreamPlayer3D@940
class `AudioStreamPlayer3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Audio/@AudioStreamPlayer3D@941
class `AudioStreamPlayer3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Audio/@AudioStreamPlayer3D@942
class `AudioStreamPlayer3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Audio/@AudioStreamPlayer3D@943
class `AudioStreamPlayer3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Audio/@AudioStreamPlayer3D@944
class `AudioStreamPlayer3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Audio/@AudioStreamPlayer3D@945
class `AudioStreamPlayer3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Audio/@AudioStreamPlayer3D@946
class `AudioStreamPlayer3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Audio/@AudioStreamPlayer3D@947
class `AudioStreamPlayer3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Audio/@AudioStreamPlayer3D@948
class `AudioStreamPlayer3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Audio/@AudioStreamPlayer3D@949
class `AudioStreamPlayer3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Audio/@AudioStreamPlayer3D@950
class `AudioStreamPlayer3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Audio/@AudioStreamPlayer3D@951
class `AudioStreamPlayer3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Audio/@AudioStreamPlayer3D@952
class `AudioStreamPlayer3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Audio/@AudioStreamPlayer3D@953
class `AudioStreamPlayer3D` · script `-`  
0 properties · 0 methods · signals: none

### None
class `None` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/RadioChatter
class `Node` · script `res://scripts/fx/radio_chatter.gd`  
33 properties · 40 methods · signals: none

<details><summary>properties</summary>

| property | type | value at dump |
|---|---|---|
| `game` | Object | `<Node3D>` |
| `rig` | Object | `<Node>` |
| `book` | Object | `<RefCounted>` |
| `cast` | Object | `<RefCounted>` |
| `banter` | nil | `<RefCounted>` |
| `front` | Object | `<RefCounted>` |
| `_paper_held` | Array | `Array[0]` |
| `mode` | int | `0` |
| `_queue` | Array | `Array[0]` |
| `_rests` | Dictionary | `Dict[0]` |
| `_stress` | Dictionary | `Dict[0]` |
| `_centres` | Dictionary | `Dict[0]` |
| `_centres_at` | float | `-inf` |
| `_listen_at` | float | `-inf` |
| `_listen_net` | int | `3` |
| `_listen` | Array | `Array[0]` |
| `_talker` | nil | `<null>` |
| `_talker_pos` | Vector3 | `(inf, inf, inf)` |
| `_quiet_at` | float | `82.7615203857422` |
| `_free_at` | float | `0.0` |
| `_said_at` | Dictionary | `Dict[0]` |
| `_rng` | Object | `<RandomNumberGenerator>` |
| `_bleed_budget` | float | `6.0` |
| `_bleed_at` | float | `0.0` |
| `_layer` | Object | `<CanvasLayer>` |
| `chip` | Object | `<Button>` |
| `_ui_at` | float | `-inf` |
| `_corner_heard` | int | `0` |
| `sent` | int | `0` |
| `in_air_let_go` | int | `0` |
| `heard_lines` | int | `0` |
| `bled` | int | `0` |
| `last` | String | `` |

</details>

<details><summary>methods</summary>

- `_init(g)`
- `_ready()`
- `_now()`
- `clear()`
- `silence()`
- `preview()`
- `summary()`
- `_side_ok(team)`
- `_hushed()`
- `_listening(now)`
- `_step_net()`
- `_ui(force)`
- `_corner_changed(_taken)`
- `net_now()`
- `_squad_of(who)`
- `talk(who, bank, text, in_air)`
- `order(unit, act)`
- `heard(from, at, kind, db, boom_cls)`
- `_bleed_stream(from, kind, at, d, blast, cls, k)`
- `_add_stress(sq, v, blast)`
- `_decayed(e, now)`
- `stress_of(sq)`
- `_blast_recent(sq)`
- `_refresh_centres()`
- `_leader_body(sq, fallback)`
- `_rested(sq, moment, rest, now)`
- `_queue_line(voice, moment, prio, who, sq, now, extra)`
- `idle_tick()`
- `_quiet(now)`
- `_any_squad(team)`
- `_transmit(u)`
- `_words(moment, take)`
- `_named(text)`
- `promoted(rec, s)`
- `general_promoted(word)`
- `paper_line(u, moment, prio, order)`
- `paper_stress(u, v, blast)`
- `war_line(u, moment, hq, _text)`
- `_who_word(u)`
- `line()`

</details>

### /root/Main/RadioChatter/RadioRig
class `Node` · script `res://scripts/fx/radio_rig.gd`  
21 properties · 35 methods · signals: none

<details><summary>properties</summary>

| property | type | value at dump |
|---|---|---|
| `_clock` | float | `30.7690630000017` |
| `_timeline` | Array | `Array[0]` |
| `busy_until` | float | `0.0` |
| `_live` | bool | `false` |
| `_style` | int | `1` |
| `_signal` | float | `1.0` |
| `_open_from` | float | `0.0` |
| `_open_to` | float | `0.0` |
| `_rng` | Object | `<RandomNumberGenerator>` |
| `_voice` | Array | `Array[2]` |
| `_voice_i` | int | `0` |
| `_bleed` | Array | `Array[4]` |
| `_wind` | Object | `<AudioStreamPlayer>` |
| `_rumble` | Object | `<AudioStreamPlayer>` |
| `_hiss` | Object | `<AudioStreamPlayer>` |
| `_fx` | Array | `Array[4]` |
| `_fx_i` | int | `0` |
| `_grains` | Dictionary | `Dict[0]` |
| `_last_grain` | Dictionary | `Dict[0]` |
| `_tok` | Dictionary | `Dict[0]` |
| `_tok_n` | int | `0` |

</details>

<details><summary>methods</summary>

- `_ready()`
- `_player(bus)`
- `ensure_buses()`
- `duck_battle(bus_name)`
- `_filter(f, hz, q, db, gain)`
- `_add_bus(n, send)`
- `set_level(v)`
- `level_db()`
- `live()`
- `busy_for()`
- `transmit(tx)`
- `bleed(s, db, delay)`
- `_bleed_play(src, db)`
- `_at(rel, c)`
- `_timeline_add(at, c)`
- `clock()`
- `_process(delta)`
- `_begin(style, drive, sig)`
- `_set_filter(bus, slot, hz, q, gain)`
- `_take(x)`
- `_say(tk, db, pitch)`
- `_stop_if(p, tok)`
- `_fx_play(s, db)`
- `_hiss_on(db)`
- `_bed_on(p, kind, db)`
- `_unkey()`
- `_end()`
- `_weak_signal(style, sig, from, to)`
- `_crashes(style, sig, from, to)`
- `_drop(on)`
- `_bleep(which)`
- `_grain(kind)`
- `_grain_at(kind, i)`
- `_loop(s)`
- `silence()`

</details>

### /root/Main/RadioChatter/RadioRig/@AudioStreamPlayer@1124
class `AudioStreamPlayer` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/RadioChatter/RadioRig/@AudioStreamPlayer@1125
class `AudioStreamPlayer` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/RadioChatter/RadioRig/@AudioStreamPlayer@1126
class `AudioStreamPlayer` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/RadioChatter/RadioRig/@AudioStreamPlayer@1127
class `AudioStreamPlayer` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/RadioChatter/RadioRig/@AudioStreamPlayer@1128
class `AudioStreamPlayer` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/RadioChatter/RadioRig/@AudioStreamPlayer@1129
class `AudioStreamPlayer` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/RadioChatter/RadioRig/@AudioStreamPlayer@1130
class `AudioStreamPlayer` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/RadioChatter/RadioRig/@AudioStreamPlayer@1131
class `AudioStreamPlayer` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/RadioChatter/RadioRig/@AudioStreamPlayer@1132
class `AudioStreamPlayer` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/RadioChatter/RadioRig/@AudioStreamPlayer@1133
class `AudioStreamPlayer` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/RadioChatter/RadioRig/@AudioStreamPlayer@1134
class `AudioStreamPlayer` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/RadioChatter/RadioRig/@AudioStreamPlayer@1135
class `AudioStreamPlayer` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/RadioChatter/RadioRig/@AudioStreamPlayer@1136
class `AudioStreamPlayer` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/RadioChatter/RadioSet
class `CanvasLayer` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/RadioChatter/RadioSet/Radio
class `Button` · script `res://scripts/ui/radio_chip.gd`  
9 properties · 9 methods · signals: stepped

<details><summary>properties</summary>

| property | type | value at dump |
|---|---|---|
| `net` | String | `COMMAND` |
| `freq` | String | `` |
| `chosen` | bool | `false` |
| `on_air` | bool | `false` |
| `who` | String | `` |
| `said` | String | `` |
| `_said_at` | float | `-99.0` |
| `_hold_until` | float | `-99.0` |
| `_life` | float | `2.5` |

</details>

<details><summary>methods</summary>

- `_init()`
- `_measure()`
- `show_state(n, f, by_hand, air)`
- `line(name, words)`
- `hold(name, words, secs)`
- `holding()`
- `_process(_delta)`
- `_draw()`
- `_radio(c, m, col, air)`

</details>

### /root/Main/BattleShouts
class `Node` · script `res://scripts/fx/battle_shouts.gd`  
72 properties · 51 methods · signals: none

<details><summary>properties</summary>

| property | type | value at dump |
|---|---|---|
| `game` | Object | `<Node3D>` |
| `wet_on` | bool | `true` |
| `flat` | bool | `false` |
| `radio_too` | bool | `false` |
| `log_lines` | bool | `false` |
| `near_m` | float | `25.0` |
| `fade_from` | float | `100.0` |
| `fade_to` | float | `160.0` |
| `started` | int | `0` |
| `talked` | int | `0` |
| `heard_lines` | int | `0` |
| `own_said` | int | `0` |
| `own_heard` | int | `0` |
| `dropped` | int | `0` |
| `_why` | Dictionary | `Dict[0]` |
| `last_said` | String | `` |
| `last_said_t` | float | `-inf` |
| `last_line` | String | `` |
| `_bank` | Dictionary | `Dict[11]` |
| `_eq` | Dictionary | `Dict[9]` |
| `_d_ref` | float | `25.0` |
| `_wet_law` | float | `10.0` |
| `_voices_of` | Dictionary | `Dict[1]` |
| `_by_line` | Dictionary | `Dict[1]` |
| `_streams` | Dictionary | `Dict[3]` |
| `_requested` | Dictionary | `Dict[3]` |
| `_warm_done` | String | `grass` |
| `_pv_dry` | Object | `<AudioStreamPlayer>` |
| `_pv_wet` | Object | `<AudioStreamPlayer>` |
| `_pv_at` | float | `-inf` |
| `_pv_n` | int | `0` |
| `_pv_gen` | int | `0` |
| `previews` | int | `0` |
| `_dry` | Array | `Array[4]` |
| `_wet` | Array | `Array[4]` |
| `_eq_dry` | Array | `Array[4]` |
| `_eq_wet` | Array | `Array[4]` |
| `_who` | Array | `Array[4]` |
| `_at` | Array | `Array[4]` |
| `_mouth` | 32 | `[1.54999995231628, 1.54999995231628, 1.54999995231628, 1.549` |
| `_face` | Array | `Array[4]` |
| `_pri` | 30 | `[-1, -1, -1, -1]` |
| `_ends` | 33 | `[-1.0, -1.0, -1.0, -1.0]` |
| `_said_end` | 33 | `[-1.0, -1.0, -1.0, -1.0]` |
| `_stop_dry` | 33 | `[-1.0, -1.0, -1.0, -1.0]` |
| `_line` | Array | `Array[4]` |
| `_occ` | Array | `Array[4]` |
| `_occ_at` | 33 | `[-inf, -inf, -inf, -inf]` |
| `_phase` | 32 | `[0.0, 2.09999990463257, 4.19999980926514, 6.30000019073486]` |
| `_pl` | Array | `Array[4]` |
| `_pl_key` | Array | `Array[4]` |
| `_gen` | 30 | `[0, 0, 0, 0]` |
| `_fresh` | 29 | `[1, 1, 1, 1]` |
| `_g_dry` | Array | `Array[4]` |
| `_g_wet` | Array | `Array[4]` |
| `_v_dry` | 32 | `[-80.0, -80.0, -80.0, -80.0]` |
| `_v_wet` | 32 | `[-80.0, -80.0, -80.0, -80.0]` |
| `_tw` | Array | `Array[4]` |
| `_queue` | Array | `Array[0]` |
| `_last_start` | float | `-inf` |
| `_last_line_at` | Dictionary | `Dict[0]` |
| `_last_take` | Dictionary | `Dict[0]` |
| `_deals` | Dictionary | `Dict[0]` |
| `_t` | float | `30.7690630000017` |
| `_pivot` | Vector3 | `(0.0, 0.0, 0.0)` |
| `_back` | Vector3 | `(0.707107, 0.0, 0.707107)` |
| `_zoom` | float | `33.0` |
| `_listener` | Vector3 | `(72.92039, 0.0, 72.92039)` |
| `_lback` | float | `103.125` |
| `_style` | int | `2` |
| `_gone` | bool | `false` |
| `_eq_rest` | nil | `<Node>` |

</details>

<details><summary>methods</summary>

- `_init(in_game)`
- `_ready()`
- `_load()`
- `_stream(voice, layer)`
- `_stream_now(voice, layer)`
- `preview()`
- `_preview_end(gen)`
- `_warm()`
- `_ensure_bus(bus_name, send)`
- `_eqs_on(bus_name, n)`
- `listener_back(zoom, near)`
- `fade_db(back, from, to)`
- `_view()`
- `_process(delta)`
- `_pump()`
- `_drop(why)`
- `lines_for(bank, text)`
- `own_lines_for(id, text)`
- `_read(text, only)`
- `_phrases(up)`
- `phrase_line(ph)`
- `_phrase_more(ph)`
- `_bearing(ph)`
- `talk(who, bank, text)`
- `said(who, id, text, delay)`
- `listening()`
- `_ask(who, ids, delay, own)`
- `_voice_of(who)`
- `_faction(who)`
- `_audible(who)`
- `_dist_to(p)`
- `_start(who, line, pri, then)`
- `_arm(slot, gen, dry, wet, from)`
- `_claim(pri)`
- `_deal(who, voice, line)`
- `_remember(slot, who)`
- `_dist(slot)`
- `_place(slot, delta)`
- `law(d, mouth, cosphi, ground, style, occ)`
- `placement(d, mouth, cosphi, ground, style, occ)`
- `_occlusion(who, p)`
- `_ground_name(p)`
- `_place_of(p)`
- `_place_wet_db(p)`
- `_interp_d(rows, d)`
- `_interp_h(tables, ground, h, d)`
- `_interp_phi(rows, phi)`
- `busy()`
- `clear()`
- `_exit_tree()`
- `line()`

</details>

### /root/Main/BattleShouts/ShoutEqRest
class `Node` · script `res://scripts/fx/shout_eq_rest.gd`  
7 properties · 8 methods · signals: none

<details><summary>properties</summary>

| property | type | value at dump |
|---|---|---|
| `_dry` | Array | `Array[4]` |
| `_wet` | Array | `Array[4]` |
| `_dry_done` | 33 | `[]` |
| `_t` | float | `30.7690630000017` |
| `_pause_gen` | int | `0` |
| `rests` | int | `8` |
| `wakes` | int | `0` |

</details>

<details><summary>methods</summary>

- `_init(dry, wet)`
- `wake(slot, words_left)`
- `_process(delta)`
- `_notification(what)`
- `_pause_rest(gen)`
- `_words_done(slot)`
- `_put(p, rest)`
- `line()`

</details>

### /root/Main/BattleShouts/@AudioStreamPlayer3D@1137
class `AudioStreamPlayer3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/BattleShouts/@AudioStreamPlayer@1138
class `AudioStreamPlayer` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/BattleShouts/@AudioStreamPlayer3D@1139
class `AudioStreamPlayer3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/BattleShouts/@AudioStreamPlayer@1140
class `AudioStreamPlayer` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/BattleShouts/@AudioStreamPlayer3D@1141
class `AudioStreamPlayer3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/BattleShouts/@AudioStreamPlayer@1142
class `AudioStreamPlayer` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/BattleShouts/@AudioStreamPlayer3D@1143
class `AudioStreamPlayer3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/BattleShouts/@AudioStreamPlayer@1144
class `AudioStreamPlayer` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/BattleShouts/@AudioStreamPlayer@1145
class `AudioStreamPlayer` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/BattleShouts/@AudioStreamPlayer@1146
class `AudioStreamPlayer` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/WindAmbience
class `Node` · script `res://scripts/fx/wind_ambience.gd`  
8 properties · 8 methods · signals: none

<details><summary>properties</summary>

| property | type | value at dump |
|---|---|---|
| `full_zoom` | float | `176.0` |
| `pick` | int | `-1` |
| `want` | float | `0.0` |
| `amp` | float | `0.0` |
| `live` | bool | `false` |
| `_player` | Object | `<AudioStreamPlayer>` |
| `_resume` | float | `0.0` |
| `_rng` | Object | `<RandomNumberGenerator>` |

</details>

<details><summary>methods</summary>

- `_ready()`
- `start_match(backdrop)`
- `set_zoom(cam_zoom)`
- `zoom_level(cam_zoom, full)`
- `next_pick(count)`
- `level_db()`
- `is_playing()`
- `_process(delta)`

</details>

### /root/Main/WindAmbience/Wind
class `AudioStreamPlayer` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/MeadowAmbience
class `Node` · script `res://scripts/fx/meadow_ambience.gd`  
12 properties · 19 methods · signals: none

<details><summary>properties</summary>

| property | type | value at dump |
|---|---|---|
| `close_zoom` | float | `8.0` |
| `full_zoom` | float | `176.0` |
| `live` | bool | `false` |
| `below` | bool | `false` |
| `want_frac` | float | `1.0` |
| `now_frac` | float | `1.0` |
| `swell` | float | `0.0` |
| `_players` | Array | `Array[2]` |
| `_streams` | Array | `Array[0]` |
| `_lp` | Object | `<AudioEffectLowPassFilter>` |
| `_rng` | Object | `<RandomNumberGenerator>` |
| `_leaving` | Object | `<null>` |

</details>

<details><summary>methods</summary>

- `bus()`
- `_ready()`
- `start_match(c)`
- `_take(bed)`
- `set_zoom(cam_zoom)`
- `set_below(on)`
- `zoom_frac(cam_zoom, zmin, zmax)`
- `frac_zoom(frac, zmin, zmax)`
- `distance(z, zmin)`
- `gain(z, zmin)`
- `handover(z)`
- `corner_hz(z, zmin)`
- `is_playing()`
- `level_db()`
- `corner()`
- `positions()`
- `_start()`
- `_stop()`
- `_process(delta)`

</details>

### /root/Main/MeadowAmbience/Meadow0
class `AudioStreamPlayer` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/MeadowAmbience/Meadow1
class `AudioStreamPlayer` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/TunnelSound
class `Node` · script `res://scripts/fx/tunnel_sound.gd`  
4 properties · 8 methods · signals: none

<details><summary>properties</summary>

| property | type | value at dump |
|---|---|---|
| `below` | bool | `false` |
| `_player` | Object | `<AudioStreamPlayer>` |
| `_amp` | float | `0.0` |
| `_resume` | float | `0.0` |

</details>

<details><summary>methods</summary>

- `bus()`
- `bus_for(at)`
- `base_db(is_below)`
- `_ready()`
- `set_view(on)`
- `stop()`
- `is_playing()`
- `_process(delta)`

</details>

### /root/Main/TunnelSound/Cave
class `AudioStreamPlayer` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/FilmLook
class `CanvasLayer` · script `res://scripts/fx/film_look.gd`  
4 properties · 7 methods · signals: none

<details><summary>properties</summary>

| property | type | value at dump |
|---|---|---|
| `mat` | Object | `<ShaderMaterial>` |
| `look` | int | `0` |
| `_rect` | Object | `<ColorRect>` |
| `_zoom` | float | `0.0` |

</details>

<details><summary>methods</summary>

- `_ready()`
- `setup(_game)`
- `_identity()`
- `set_look(which)`
- `_apply()`
- `set_zoom(cam_zoom)`
- `look_from_name(want)`

</details>

### /root/Main/FilmLook/Film
class `ColorRect` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/EdgeBokeh
class `CanvasLayer` · script `res://scripts/fx/edge_bokeh.gd`  
5 properties · 7 methods · signals: none

<details><summary>properties</summary>

| property | type | value at dump |
|---|---|---|
| `mat` | Object | `<ShaderMaterial>` |
| `amount` | float | `0.00895050886117` |
| `taps` | int | `20` |
| `px_per_cm` | float | `37.7952755905512` |
| `_rect` | Object | `<ColorRect>` |

</details>

<details><summary>methods</summary>

- `_ready()`
- `set_zoom(cam_zoom)`
- `zoom_amount(cam_zoom)`
- `set_taps(n)`
- `refresh_scale()`
- `is_drawing()`
- `_sync()`

</details>

### /root/Main/EdgeBokeh/Bokeh
class `ColorRect` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/TurnBlur
class `CanvasLayer` · script `res://scripts/fx/turn_blur.gd`  
5 properties · 5 methods · signals: none

<details><summary>properties</summary>

| property | type | value at dump |
|---|---|---|
| `mat` | Object | `<ShaderMaterial>` |
| `taps` | int | `12` |
| `sweep` | float | `0.0` |
| `_rect` | Object | `<ColorRect>` |
| `_seed` | float | `0.0` |

</details>

<details><summary>methods</summary>

- `_ready()`
- `set_turn(rate, centre, pitch)`
- `set_taps(n)`
- `is_drawing()`
- `_process(_delta)`

</details>

### /root/Main/TurnBlur/TurnBlur
class `ColorRect` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/MenMask
class `Node` · script `res://scripts/fx/men_mask.gd`  
13 properties · 3 methods · signals: none

<details><summary>properties</summary>

| property | type | value at dump |
|---|---|---|
| `game` | Object | `<Node3D>` |
| `stamped` | int | `0` |
| `cost_us` | int | `15` |
| `walk_us` | int | `2` |
| `paint_us` | int | `9` |
| `upload_us` | int | `2` |
| `_img` | Object | `<Image>` |
| `_tex` | Object | `<ImageTexture>` |
| `_size` | 6 | `(400, 225)` |
| `_on` | bool | `true` |
| `_core` | 30 | `[]` |
| `_ring` | 30 | `[]` |
| `_depth` | 32 | `[]` |

</details>

<details><summary>methods</summary>

- `_ready()`
- `_exit_tree()`
- `_process(_delta)`

</details>

### /root/Main/NetOutline
class `Node` · script `res://scripts/fx/net_outline.gd`  
5 properties · 3 methods · signals: none

<details><summary>properties</summary>

| property | type | value at dump |
|---|---|---|
| `game` | Object | `<Node3D>` |
| `_on` | Dictionary | `Dict[0]` |
| `_i` | int | `0` |
| `asked` | int | `0` |
| `lit` | int | `0` |

</details>

<details><summary>methods</summary>

- `step()`
- `_team()`
- `clear()`

</details>

### /root/Main/@CanvasLayer@1148
class `CanvasLayer` · script `res://scripts/ui/hud.gd`  
13 properties · 27 methods · signals: none

<details><summary>properties</summary>

| property | type | value at dump |
|---|---|---|
| `game` | Object | `<Node3D>` |
| `text_on` | bool | `false` |
| `ui_on` | bool | `false` |
| `panels_tucked` | bool | `false` |
| `_left` | Object | `<RichTextLabel>` |
| `_right` | Object | `<RichTextLabel>` |
| `_banner` | Object | `<Label>` |
| `_refresh_t` | float | `0.0` |
| `_rts_readout_styled` | bool | `false` |
| `_radar` | Object | `<Control>` |
| `_town` | Object | `<Control>` |
| `_end` | Object | `<CanvasLayer>` |
| `_tuck` | Object | `<Button>` |

</details>

<details><summary>methods</summary>

- `_ready()`
- `set_panels_tucked(on)`
- `_panel(pos, size)`
- `_hex(c)`
- `_process(delta)`
- `_rts_view()`
- `_ours()`
- `_rts_controls()`
- `_training_line()`
- `_trench_view()`
- `_sandbox_view(cmd)`
- `_sandbox_controls()`
- `_selection_line(cmd)`
- `_trench_controls()`
- `_operation_view()`
- `_bleed_mark(team)`
- `_contest_line(op)`
- `_op_flag_strip(team)`
- `_operation_controls()`
- `_scoreboard()`
- `_flag_strip(team)`
- `_command_view()`
- `_soldier_line(brain, sq)`
- `_update_banner()`
- `_hp_col(hp)`
- `_standing(team)`
- `_downed(team)`

</details>

### /root/Main/@CanvasLayer@1148/@RichTextLabel@1151
class `RichTextLabel` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/@CanvasLayer@1148/@RichTextLabel@1154
class `RichTextLabel` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/@CanvasLayer@1148/@Label@1155
class `Label` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/@CanvasLayer@1148/FieldRadar
class `Control` · script `res://scripts/ui/field_radar.gd`  
6 properties · 6 methods · signals: none

<details><summary>properties</summary>

| property | type | value at dump |
|---|---|---|
| `game` | Object | `<Node3D>` |
| `radar` | Object | `<Control>` |
| `_plate` | Object | `<PanelContainer>` |
| `_look_version` | int | `1` |
| `_bound` | Object | `<null>` |
| `_bound_team` | int | `0` |

</details>

<details><summary>methods</summary>

- `_ready()`
- `_dress()`
- `sync(hud)`
- `_wanted(hud)`
- `available(hud)`
- `bottom()`

</details>

### /root/Main/@CanvasLayer@1148/FieldRadar/Plate
class `PanelContainer` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/@CanvasLayer@1148/FieldRadar/Plate/Radar
class `Control` · script `res://scripts/ui/rts_radar.gd`  
90 properties · 114 methods · signals: expand_requested, close_requested

<details><summary>properties</summary>

| property | type | value at dump |
|---|---|---|
| `COL_MAP` | Color | `(0.69, 0.72, 0.76, 1.0)` |
| `COL_MAP_INNER` | Color | `(1.0, 1.0, 1.0, 0.0)` |
| `COL_EDGE` | Color | `(1.0, 1.0, 1.0, 0.72)` |
| `COL_EDGE_DIM` | Color | `(0.055, 0.063, 0.075, 0.22)` |
| `COL_GRID` | Color | `(0.055, 0.063, 0.075, 0.0)` |
| `COL_GRID_MAJOR` | Color | `(0.055, 0.063, 0.075, 0.0)` |
| `COL_ROAD` | Color | `(0.055, 0.063, 0.075, 0.26)` |
| `COL_ROAD_MAJOR` | Color | `(0.055, 0.063, 0.075, 0.4)` |
| `COL_BUILDING` | Color | `(0.055, 0.063, 0.075, 0.62)` |
| `COL_BUILDING_EDGE` | Color | `(0.055, 0.063, 0.075, 0.0)` |
| `COL_OBJECTIVE` | Color | `(0.64, 0.47, 0.1, 0.95)` |
| `COL_FRIEND` | Color | `(0.16, 0.38, 0.74, 1.0)` |
| `COL_LIVE` | Color | `(0.16, 0.38, 0.74, 0.78)` |
| `COL_CUT` | Color | `(0.055, 0.063, 0.075, 0.45)` |
| `COL_ENEMY` | Color | `(0.78, 0.22, 0.16, 1.0)` |
| `COL_AMBER` | Color | `(0.72, 0.42, 0.06, 1.0)` |
| `COL_TEXT` | Color | `(0.055, 0.063, 0.075, 0.95)` |
| `COL_TEXT_DIM` | Color | `(0.055, 0.063, 0.075, 0.56)` |
| `COL_CAMERA` | Color | `(1.0, 1.0, 1.0, 1.0)` |
| `COL_PULSE` | Color | `(1.0, 1.0, 1.0, 0.9)` |
| `COL_NOISE` | Color | `(0.055, 0.063, 0.075, 0.0)` |
| `COL_VEIL` | Color | `(0.03, 0.035, 0.045, 0.52)` |
| `COL_BONUS` | Color | `(0.055, 0.063, 0.075, 0.7)` |
| `_look` | Object | `<RefCounted>` |
| `_look_version` | int | `1` |
| `game` | Object | `<null>` |
| `team` | int | `0` |
| `expanded` | bool | `false` |
| `_font` | Object | `<FontVariation>` |
| `_anim` | float | `0.0` |
| `_scan_t` | float | `0.125` |
| `_static_t` | float | `1.0` |
| `_half` | float | `130.0` |
| `_local_world_stamp` | String | `` |
| `_intel` | Dictionary | `Dict[1]` |
| `_static_roads` | Array | `Array[0]` |
| `_static_buildings` | Array | `Array[0]` |
| `_objectives` | Array | `Array[0]` |
| `_static_holders` | Array | `Array[0]` |
| `_own_fobs` | Array | `Array[0]` |
| `_enemy_fobs` | Array | `Array[0]` |
| `_routes` | Array | `Array[0]` |
| `_gates` | Array | `Array[0]` |
| `_facilities` | Array | `Array[0]` |
| `_friends` | Array | `Array[0]` |
| `_friend_vehicles` | Array | `Array[0]` |
| `_friend_squads` | Array | `Array[0]` |
| `_name_mark` | Object | `<null>` |
| `_contacts` | Array | `Array[0]` |
| `_territory` | Array | `Array[0]` |
| `_fronts` | Array | `Array[0]` |
| `_territory_key` | Array | `Array[0]` |
| `_territory_version` | int | `0` |
| `_static_version` | int | `0` |
| `_units_version` | int | `0` |
| `_view_center` | Vector2 | `(0.0, 0.0)` |
| `_view_zoom` | float | `1.0` |
| `_dragging` | bool | `false` |
| `_drag_moved` | bool | `false` |
| `_drag_start` | Vector2 | `(0.0, 0.0)` |
| `_drag_last` | Vector2 | `(0.0, 0.0)` |
| `follow_view` | bool | `true` |
| `steer` | bool | `true` |
| `scan_interval` | float | `0.25` |
| `_ax_r` | Vector2 | `(1.0, 0.0)` |
| `_ax_u` | Vector2 | `(0.0, -1.0)` |
| `_phys_seen` | int | `-1` |
| `_deferred` | int | `0` |
| `_static_key` | Array | `Array[0]` |
| `_feed` | bool | `true` |
| `_feed_since` | float | `-100.0` |
| `_research_building` | bool | `false` |
| `close_hot` | bool | `false` |
| `scan_hidden` | bool | `false` |
| `_black_mat` | Object | `<null>` |
| `_plain_mat` | Object | `<null>` |
| `commanded_marks` | int | `0` |
| `_shroud_layer` | Object | `<null>` |
| `_over_layer` | Object | `<null>` |
| `_prof_ok` | int | `-1` |
| `_layers` | Array | `Array[0]` |
| `_layer_keys` | Array | `Array[0]` |
| `_cv` | Object | `<null>` |
| `_batch` | Object | `<RefCounted>` |
| `_wm_on` | bool | `false` |
| `_wm_o` | Vector2 | `(0.0, 0.0)` |
| `_wm_c` | Vector2 | `(0.0, 0.0)` |
| `_wm_s` | Vector2 | `(1.0, 1.0)` |
| `_glass` | Object | `<null>` |
| `_over_key` | Array | `Array[0]` |

</details>

<details><summary>methods</summary>

- `report_fob(f, team)`
- `report_men(at, n, team)`
- `setup(g, for_team, expanded_view)`
- `copy_intel_from(other)`
- `_ready()`
- `_notification(what)`
- `_process(delta)`
- `_name_hover()`
- `_scan_memory()`
- `_stamp_world()`
- `_scan(force_static)`
- `_hostile_hulls()`
- `_fog_enabled()`
- `_watching()`
- `_black_on()`
- `_black_material(sh)`
- `_collect_viewers()`
- `_position_observed(at, viewers)`
- `_scan_enemy_fobs(viewers)`
- `_refresh_static()`
- `_static_signature()`
- `_town_holders()`
- `_town_holder(p)`
- `_is_town(p)`
- `_collect_static(roads, buildings, objectives)`
- `_build_network_cache(given_viewers, given)`
- `_known_team(which)`
- `_link_points(from, to, roads)`
- `_commanded()`
- `_collect_units_and_contacts(viewers)`
- `_visible_vehicle(target, viewers)`
- `_clear_to_target(from, to, viewer, target)`
- `_build_territory()`
- `_campaign_ground()`
- `_ground_at(cg, p)`
- `_ensure_shroud_layer()`
- `_pb()`
- `_pe(key, t0)`
- `_draw_shroud_timed()`
- `_draw_over_timed()`
- `_draw_shroud()`
- `_map_rect()`
- `_compact_zoom()`
- `_world_to_map(p)`
- `_map_to_world(p)`
- `_dir_to_map(h)`
- `_update_axes()`
- `_pixels_per_metre()`
- `_pixel_scale()`
- `_clamp_view()`
- `_ensure_layers()`
- `_layout_glass()`
- `_apply_look()`
- `_refresh_layers()`
- `_redraw_if(which, key)`
- `_draw_layer(which)`
- `_lap(key, t0)`
- `_draw_sections(which)`
- `_draw_top(map, reported)`
- `_photo_on()`
- `_draw_grid(map)`
- `_draw_territory(_map)`
- `_draw_buildings()`
- `_draw_static_roads()`
- `_draw_objectives()`
- `_draw_routes()`
- `_draw_routes_batched()`
- `_draw_dashed_polyline(points, col, width, dash)`
- `_point_on_polyline(points, t)`
- `_draw_facilities()`
- `_draw_units()`
- `_draw_units_batched()`
- `_mark_vehicle(v, col, hostile)`
- `_ring()`
- `_draw_arrivals()`
- `_dot()`
- `_draw_reported_men()`
- `_draw_vehicle_mark(v, col, hostile)`
- `_draw_fobs()`
- `_draw_fobs_batched()`
- `_draw_fob(f, hostile)`
- `_fob_label(f, hostile, at, col, r)`
- `_camera_world_corners()`
- `_draw_camera_footprint()`
- `feed_live()`
- `_scan_dark()`
- `_draw_dead_glass(map)`
- `_draw_no_feed_words(map)`
- `_table_corners()`
- `_wake()`
- `_wake_y(map, t)`
- `_glass_span(map, y)`
- `_draw_waking_glass(map)`
- `_draw_feed_up_line(map)`
- `_draw_town_marks()`
- `_draw_point_marks()`
- `_refresh_over()`
- `_draw_over()`
- `compass_spots()`
- `_draw_compass()`
- `_text(at, value, font_size, col)`
- `_text_width(value, font_size)`
- `_map_label(anchor, value, font_size, col, offset)`
- `_team_colour(which)`
- `_hostile_col(which)`
- `_sides_one_enemy()`
- `_age_text(seconds)`
- `_now()`
- `_gui_input(event)`
- `_unhandled_key_input(event)`
- `_zoom_at(screen, factor)`
- `_focus_world(at)`
- `_steer_input(event)`
- `_on_glass(p)`

</details>

### /root/Main/@CanvasLayer@1148/TownBanner
class `Control` · script `res://scripts/ui/town_banner.gd`  
19 properties · 10 methods · signals: none

<details><summary>properties</summary>

| property | type | value at dump |
|---|---|---|
| `game` | Object | `<Node3D>` |
| `_t` | float | `0.0` |
| `_refresh_t` | float | `0.0` |
| `_flash` | float | `0.0` |
| `_held_was` | int | `-1` |
| `_above_was` | float | `-1.0` |
| `_title` | String | `` |
| `_sub` | String | `` |
| `_accent` | Color | `(0.91, 0.78, 0.52, 1.0)` |
| `_filled` | bool | `false` |
| `_big` | String | `` |
| `_big_sub` | String | `` |
| `_event` | String | `` |
| `_event_col` | Color | `(0.91, 0.78, 0.52, 1.0)` |
| `_right` | String | `` |
| `_right_col` | Color | `(0.91, 0.78, 0.52, 1.0)` |
| `_pill` | Object | `<StyleBoxFlat>` |
| `_clock` | String | `` |
| `_clock_s` | int | `-1` |

</details>

<details><summary>methods</summary>

- `_same_side(t, me)`
- `_ready()`
- `sync(hud, delta)`
- `_wanted(hud)`
- `_read()`
- `_width()`
- `_clock_w()`
- `_right_font()`
- `_fit(w)`
- `_draw()`

</details>

### /root/Main/@CanvasLayer@1148/PanelTuck
class `Button` · script `res://scripts/ui/panel_tuck.gd`  
4 properties · 6 methods · signals: none

<details><summary>properties</summary>

| property | type | value at dump |
|---|---|---|
| `game` | Object | `<Node3D>` |
| `target` | String | `` |
| `_tucked` | bool | `false` |
| `_look_version` | int | `1` |

</details>

<details><summary>methods</summary>

- `_ready()`
- `_dress()`
- `sync(hud)`
- `_target(hud)`
- `_on_pressed()`
- `_draw()`

</details>

### /root/Main/@CanvasLayer@1148/MatchEnd
class `CanvasLayer` · script `res://scripts/ui/match_end.gd`  
22 properties · 24 methods · signals: restart_pressed, menu_pressed, armies_pressed

<details><summary>properties</summary>

| property | type | value at dump |
|---|---|---|
| `game` | Object | `<Node3D>` |
| `shown` | bool | `false` |
| `outcome` | String | `` |
| `_over_t` | float | `0.0` |
| `_root` | Object | `<Control>` |
| `_panel` | Object | `<PanelContainer>` |
| `_rule` | Object | `<ColorRect>` |
| `_title` | Object | `<Label>` |
| `_reason` | Object | `<Label>` |
| `_stats` | Object | `<Label>` |
| `_buttons` | Array | `Array[6]` |
| `_problem_btn` | Object | `<Button>` |
| `_problem_field` | Object | `<LineEdit>` |
| `_send_btn` | Object | `<Button>` |
| `_problem_note` | Object | `<Label>` |
| `_shot` | Object | `<null>` |
| `_restart_btn` | Object | `<Button>` |
| `_menu_btn` | Object | `<Button>` |
| `_armies_btn` | Object | `<Button>` |
| `_report_btn` | Object | `<Button>` |
| `_report_note` | Object | `<Label>` |
| `_focus` | int | `0` |

</details>

<details><summary>methods</summary>

- `_ready()`
- `_process(delta)`
- `_wanted()`
- `_show()`
- `_save_report()`
- `_hide()`
- `_read()`
- `_campaign()`
- `_read_campaign()`
- `_read_survival(s, forfeited)`
- `_read_royale(r)`
- `_read_hunt(h)`
- `_auto()`
- `_read_auto(winner, me, cfg)`
- `_ours()`
- `_had_base(net, team)`
- `_enemy_of(team)`
- `_draw_sheet()`
- `_verdict_ink()`
- `_make_button(into, text, cb)`
- `_grab(i)`
- `_unhandled_input(e)`
- `_report_problem()`
- `_send_problem()`

</details>

### /root/Main/@CanvasLayer@1148/MatchEnd/@Control@1160
class `Control` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/@CanvasLayer@1148/MatchEnd/@Control@1160/@TextureRect@1161
class `TextureRect` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/@CanvasLayer@1148/MatchEnd/@Control@1160/@CenterContainer@1162
class `CenterContainer` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/@CanvasLayer@1148/FloorView
class `Control` · script `res://scripts/ui/floor_view.gd`  
21 properties · 53 methods · signals: none

<details><summary>properties</summary>

| property | type | value at dump |
|---|---|---|
| `game` | Object | `<Node3D>` |
| `_hits` | Dictionary | `Dict[0]` |
| `_font` | Object | `<FontFile>` |
| `_clicked` | nil | `<null>` |
| `_press_at` | Vector2 | `(inf, inf)` |
| `_put_away` | Dictionary | `Dict[0]` |
| `_held` | nil | `<null>` |
| `_held_until` | float | `0.0` |
| `_house_drawn` | Array | `Array[0]` |
| `_count_id` | int | `0` |
| `_count_frame` | int | `-100` |
| `_count_n` | 30 | `[]` |
| `_tally` | Dictionary | `Dict[0]` |
| `_tally_frame` | int | `3996` |
| `_tally_sig` | int | `17` |
| `tally_passes` | int | `0` |
| `_block_hits` | Array | `Array[0]` |
| `_last_block` | nil | `<null>` |
| `cursor_at` | Vector2 | `(inf, inf)` |
| `_blk_occ` | Dictionary | `Dict[0]` |
| `_blk_occ_frame` | int | `-100` |

</details>

<details><summary>methods</summary>

- `_panel_rects()`
- `_on_panel(r)`
- `_ready()`
- `_process(_delta)`
- `_tabs(shown, on_screen)`
- `one()`
- `roof_button(b)`
- `_house_row(b, cam, roofed)`
- `_screen_box(x, cam)`
- `_house_top(b)`
- `_near(x, up)`
- `_house_corner(b, cam)`
- `_spot(size, box, want)`
- `_pointed()`
- `_standing(x)`
- `_ray_house(o, d)`
- `_occupied(b)`
- `_shown()`
- `_under(p)`
- `_ray_building(p)`
- `_menu_building_of(s)`
- `_world_click(p)`
- `clicked()`
- `set_clicked(b)`
- `refresh()`
- `below()`
- `map_up()`
- `_draw()`
- `_glow(n, k)`
- `_storey_counts(blk)`
- `_floor_counts(b)`
- `tally_of(x)`
- `_lit(n, most)`
- `_count(force)`
- `_paint(r, label, on, hot, ty, k)`
- `paint_tab(ci, font, r, label, on, hot, mine, mine_lit, theirs, theirs_lit)`
- `_paint_tab_new(ci, r, label, on, hot, mine, mine_lit, theirs, theirs_lit)`
- `paint_roof(ci, r, off, hot)`
- `light(col, lit)`
- `_mouse()`
- `over_tabs(p)`
- `_tab_hit(r)`
- `_block_tabs(shown)`
- `_blocks_occupied(blocks, pivot)`
- `_block_click(p)`
- `_block_key(e)`
- `_tab(r, label, on, hot, glow)`
- `_input(e)`
- `_wheel_floor(dir)`
- `_house_pick(b, k)`
- `_open_on_click(b)`
- `roof_rect(b)`
- `_roof_pick(b)`

</details>

### /root/Main/@CanvasLayer@1148/LevelTab
class `Control` · script `res://scripts/ui/level_tab.gd`  
2 properties · 19 methods · signals: none

<details><summary>properties</summary>

| property | type | value at dump |
|---|---|---|
| `game` | Object | `<Node3D>` |
| `_hits` | Array | `Array[0]` |

</details>

<details><summary>methods</summary>

- `_header_y(x0, w, h)`
- `_ready()`
- `_process(_delta)`
- `_draw()`
- `_dig_top(dig, at, h, team)`
- `_dig_faces(dig, cam, pivot, team)`
- `_go_dig()`
- `_draw_trench_dumps()`
- `_has_hatch(tn, cmd, team)`
- `_go_below()`
- `_tip(r, what)`
- `_unhandled_input(e)`
- `_known(cmd, e, team)`
- `_tag_w(words, icon)`
- `_tab(r, icon, words, col, on)`
- `_arrow(c, icon)`
- `_dump_tag(at, f)`
- `_meter(e, at, w, team)`
- `_input(e)`

</details>

### /root/Main/PerfOverlay
class `CanvasLayer` · script `res://scripts/ui/perf_overlay.gd`  
13 properties · 10 methods · signals: none

<details><summary>properties</summary>

| property | type | value at dump |
|---|---|---|
| `game` | Object | `<Node3D>` |
| `always` | bool | `true` |
| `_label` | Object | `<Label>` |
| `_bg` | Object | `<PanelContainer>` |
| `_box` | Object | `<StyleBoxFlat>` |
| `_bare` | Object | `<StyleBoxEmpty>` |
| `_frames` | 32 | `[]` |
| `_t` | float | `0.173616` |
| `_armed` | bool | `false` |
| `_full` | bool | `false` |
| `_hush` | bool | `false` |
| `_was_full` | bool | `false` |
| `_top` | float | `8.0` |

</details>

<details><summary>methods</summary>

- `_ready()`
- `set_top(y)`
- `_place()`
- `set_always(on)`
- `set_hush(on)`
- `toggle()`
- `_process(delta)`
- `_compact()`
- `_dress()`
- `_text()`

</details>

### /root/Main/PerfOverlay/@PanelContainer@1182
class `PanelContainer` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/PerfOverlay/@PanelContainer@1182/@Label@1183
class `Label` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/DevPanel
class `CanvasLayer` · script `res://scripts/ui/dev_panel.gd`  
50 properties · 85 methods · signals: none

<details><summary>properties</summary>

| property | type | value at dump |
|---|---|---|
| `_title` | String | `DEV · VISUALS` |
| `_width` | int | `560` |
| `_preset_dir` | String | `user://dev_presets/` |
| `_export_path` | String | `user://dev_visuals.txt` |
| `_toggle_keys` | Array | `Array[2]` |
| `game` | Object | `<Node3D>` |
| `_open` | bool | `false` |
| `_built` | bool | `false` |
| `_token` | int | `0` |
| `_entries` | Array | `Array[0]` |
| `_rows` | Dictionary | `Dict[0]` |
| `_defaults` | Dictionary | `Dict[0]` |
| `_groups` | Dictionary | `Dict[0]` |
| `_collapsed` | Dictionary | `Dict[0]` |
| `_sel` | Dictionary | `Dict[3]` |
| `_panel` | Object | `<PanelContainer>` |
| `_list` | Object | `<VBoxContainer>` |
| `_scroll` | Object | `<ScrollContainer>` |
| `_search` | Object | `<LineEdit>` |
| `_status` | Object | `<Label>` |
| `_preset_opt` | Object | `<OptionButton>` |
| `_name_edit` | Object | `<LineEdit>` |
| `_ab_btn` | Object | `<Button>` |
| `_measure_btn` | Object | `<Button>` |
| `_measure` | bool | `false` |
| `_ft` | 32 | `[]` |
| `_ft_n` | int | `0` |
| `_ft_at` | int | `0` |
| `_last_us` | int | `0` |
| `_probe_id` | String | `` |
| `_probe_before` | float | `0.0` |
| `_probe_t` | float | `0.0` |
| `_measure_idle` | float | `0.0` |
| `_deltas` | Dictionary | `Dict[0]` |
| `_saved_vsync` | int | `-1` |
| `_saved_cap` | int | `-1` |
| `_code_style` | int | `-1` |
| `_changed_only` | bool | `false` |
| `_sync` | bool | `false` |
| `_code` | Dictionary | `Dict[0]` |
| `_base` | Dictionary | `Dict[0]` |
| `_changes` | Dictionary | `Dict[0]` |
| `_ab_stash` | Dictionary | `Dict[0]` |
| `_showing_base` | bool | `false` |
| `_base_albedo` | Dictionary | `Dict[0]` |
| `_rebuilds` | int | `0` |
| `_dirty_set` | Dictionary | `Dict[0]` |
| `_struct_seen` | int | `-1` |
| `_camo_seen` | int | `-1` |
| `_tick` | float | `0.0` |

</details>

<details><summary>methods</summary>

- `_ready()`
- `setup(g)`
- `parse_uniforms(path)`
- `_inline_includes(src, from)`
- `_parse_literal(txt, kind, is_col)`
- `_rebuild_registry()`
- `_skin_token()`
- `_is_collapsed(g)`
- `_head_text(g, open_now)`
- `_skin()`
- `_add(id, group, label, where, type, getter, setter, extra)`
- `_matches(name, stems)`
- `_add_shader_group(group, mats, where, prefix, solo, only, taken, skip)`
- `_add_environment()`
- `_add_lights()`
- `_style_word()`
- `_add_ground()`
- `_add_wind_runtime(g)`
- `_add_stone()`
- `_add_water()`
- `_struct_keys()`
- `_add_structures()`
- `_camo_mats()`
- `_add_camo()`
- `_tint_mats(mats, tint)`
- `_tint_of(mats)`
- `_plant_mats()`
- `_add_planting()`
- `_add_snow()`
- `_blow(sf)`
- `_add_film()`
- `_add_unit_ui()`
- `_add_bokeh()`
- `_film_opts()`
- `_preset_opts()`
- `_add_performance()`
- `_skin_mats(role)`
- `_add_buildings()`
- `_build_extra(_col)`
- `_add_head_buttons(_head)`
- `_build_shell()`
- `_rebuild()`
- `_group_header(g)`
- `_make_row(e)`
- `_make_editor(e, box)`
- `_nice_step(lo, hi, declared)`
- `_spin(lo, hi, step)`
- `_as_color(v)`
- `_differs(a, b)`
- `_is_changed(id)`
- `_mark(id)`
- `_update_status()`
- `_refresh_values()`
- `_apply_filter()`
- `_close_head(head, kept, filtering)`
- `_fmt(v)`
- `_export_text(all)`
- `_pack(v)`
- `_unpack(v)`
- `export_now(all)`
- `_on_export()`
- `load_preset(path)`
- `reset_row(id)`
- `_on_reset_all()`
- `_force_uncapped()`
- `set_measure(on)`
- `_tick_fps()`
- `_frame_ms()`
- `_fps_now()`
- `_note_change(id)`
- `_settle_probe(delta)`
- `_show_delta(id)`
- `_flip(to_base)`
- `_on_pin()`
- `_preset_names()`
- `_sync_preset_list(select)`
- `_on_preset_picked(idx)`
- `_on_save()`
- `_on_delete()`
- `_on_close()`
- `_unhandled_key_input(e)`
- `set_open(on)`
- `_stale()`
- `_process(delta)`
- `focus_group(q)`

</details>

### /root/Main/DevPanel/@Control@1187
class `Control` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/DevPanel/@Control@1187/@PanelContainer@1188
class `PanelContainer` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/DevPanel/@Control@1187/@PanelContainer@1188/@VBoxContainer@1189
class `VBoxContainer` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/RtsPanel
class `CanvasLayer` · script `res://scripts/ui/rts_panel.gd`  
12 properties · 23 methods · signals: none

<details><summary>properties</summary>

| property | type | value at dump |
|---|---|---|
| `game` | Object | `<Node3D>` |
| `_open` | bool | `false` |
| `_built` | bool | `false` |
| `_panel` | Object | `<PanelContainer>` |
| `_list` | Object | `<VBoxContainer>` |
| `_scroll` | Object | `<ScrollContainer>` |
| `_search` | Object | `<LineEdit>` |
| `_status` | Object | `<Label>` |
| `_rows` | Dictionary | `Dict[0]` |
| `_entries` | Array | `Array[0]` |
| `_shown` | int | `0` |
| `_status_t` | float | `0.0` |

</details>

<details><summary>methods</summary>

- `_ready()`
- `setup(g)`
- `_rebuild_registry()`
- `_value(e)`
- `_default(e)`
- `_set_value(e, v)`
- `_on_changed(e, before)`
- `_build_shell()`
- `_rebuild()`
- `_group_header(g)`
- `_make_row(e)`
- `_apply_filter()`
- `_update_status()`
- `_export_text()`
- `_on_export()`
- `export_now()`
- `_on_reset_all()`
- `_on_close()`
- `_unhandled_key_input(e)`
- `set_open(on)`
- `_refresh_values()`
- `_process(_delta)`
- `focus_group(q)`

</details>

### /root/Main/RtsPanel/@Control@1223
class `Control` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/RtsPanel/@Control@1223/@PanelContainer@1224
class `PanelContainer` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/RtsPanel/@Control@1223/@PanelContainer@1224/@VBoxContainer@1225
class `VBoxContainer` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/ExplosionPanel
class `CanvasLayer` · script `res://scripts/ui/explosion_panel.gd`  
72 properties · 121 methods · signals: none

<details><summary>properties</summary>

| property | type | value at dump |
|---|---|---|
| `tier` | int | `6` |
| `fire_scale` | float | `1.0` |
| `fire_offset` | float | `11.0` |
| `loop` | bool | `false` |
| `loop_every` | float | `1.8` |
| `_loop_t` | float | `0.0` |
| `combo` | bool | `false` |
| `combo_on` | Array | `Array[3]` |
| `combo_kind` | Array | `Array[3]` |
| `combo_delay` | Array | `Array[3]` |
| `combo_scale` | Array | `Array[3]` |
| `combo_offset` | Array | `Array[3]` |
| `_pending` | Array | `Array[0]` |
| `_shot` | int | `0` |
| `_plates` | Array | `Array[0]` |
| `_plate` | int | `-1` |
| `_plate_box` | Object | `<VBoxContainer>` |
| `_plate_cards` | Array | `Array[0]` |
| `_plate_grid` | Object | `<null>` |
| `_plate_note` | Object | `<Label>` |
| `_plate_scroll` | Object | `<ScrollContainer>` |
| `_plate_fold` | Object | `<Button>` |
| `_title` | String | `DEV · EXPLOSIONS` |
| `_width` | int | `620` |
| `_preset_dir` | String | `user://explosion_presets/` |
| `_export_path` | String | `user://explosion_tuning.txt` |
| `_toggle_keys` | Array | `Array[1]` |
| `game` | Object | `<Node3D>` |
| `_open` | bool | `false` |
| `_built` | bool | `false` |
| `_token` | int | `0` |
| `_entries` | Array | `Array[0]` |
| `_rows` | Dictionary | `Dict[0]` |
| `_defaults` | Dictionary | `Dict[0]` |
| `_groups` | Dictionary | `Dict[0]` |
| `_collapsed` | Dictionary | `Dict[1]` |
| `_sel` | Dictionary | `Dict[3]` |
| `_panel` | Object | `<PanelContainer>` |
| `_list` | Object | `<VBoxContainer>` |
| `_scroll` | Object | `<ScrollContainer>` |
| `_search` | Object | `<LineEdit>` |
| `_status` | Object | `<Label>` |
| `_preset_opt` | Object | `<OptionButton>` |
| `_name_edit` | Object | `<LineEdit>` |
| `_ab_btn` | Object | `<Button>` |
| `_measure_btn` | Object | `<Button>` |
| `_measure` | bool | `false` |
| `_ft` | 32 | `[]` |
| `_ft_n` | int | `0` |
| `_ft_at` | int | `0` |
| `_last_us` | int | `0` |
| `_probe_id` | String | `` |
| `_probe_before` | float | `0.0` |
| `_probe_t` | float | `0.0` |
| `_measure_idle` | float | `0.0` |
| `_deltas` | Dictionary | `Dict[0]` |
| `_saved_vsync` | int | `-1` |
| `_saved_cap` | int | `-1` |
| `_code_style` | int | `-1` |
| `_changed_only` | bool | `false` |
| `_sync` | bool | `false` |
| `_code` | Dictionary | `Dict[0]` |
| `_base` | Dictionary | `Dict[0]` |
| `_changes` | Dictionary | `Dict[0]` |
| `_ab_stash` | Dictionary | `Dict[0]` |
| `_showing_base` | bool | `false` |
| `_base_albedo` | Dictionary | `Dict[0]` |
| `_rebuilds` | int | `0` |
| `_dirty_set` | Dictionary | `Dict[0]` |
| `_struct_seen` | int | `-1` |
| `_camo_seen` | int | `-1` |
| `_tick` | float | `0.0` |

</details>

<details><summary>methods</summary>

- `_init()`
- `_add_head_buttons(head)`
- `_tier_opts()`
- `_plate_mode_opts()`
- `_set_plate_mode(m)`
- `fire_one()`
- `_spawn(kind, scale, off, ang)`
- `_combo_allowed()`
- `_process(delta)`
- `_rebuild_registry()`
- `_pin_groups()`
- `_combo_rows()`
- `_write(name, v)`
- `_preset()`
- `_widget_for(info)`
- `_range_for(info, v)`
- `_stale()`
- `_skin_token()`
- `_collect_plates()`
- `_baked_on_disk()`
- `_read_sidecar(path)`
- `_plate_thumb(rec)`
- `_build_extra(col)`
- `_on_plate_fold()`
- `set_open(on)`
- `_rebuild_plate_cards()`
- `_plate_tooltip(rec)`
- `_sync_plate_cards()`
- `_plate_summary(rec)`
- `_on_plate_picked(i)`
- `_on_plate_unpin()`
- `_fx()`
- `_on_plate_copy()`
- `_on_plate_copy_all()`
- `_plate_export(recs)`
- `_preset_follow()`
- `_ready()`
- `setup(g)`
- `parse_uniforms(path)`
- `_inline_includes(src, from)`
- `_parse_literal(txt, kind, is_col)`
- `_rebuild_registry()`
- `_skin_token()`
- `_is_collapsed(g)`
- `_head_text(g, open_now)`
- `_skin()`
- `_add(id, group, label, where, type, getter, setter, extra)`
- `_matches(name, stems)`
- `_add_shader_group(group, mats, where, prefix, solo, only, taken, skip)`
- `_add_environment()`
- `_add_lights()`
- `_style_word()`
- `_add_ground()`
- `_add_wind_runtime(g)`
- `_add_stone()`
- `_add_water()`
- `_struct_keys()`
- `_add_structures()`
- `_camo_mats()`
- `_add_camo()`
- `_tint_mats(mats, tint)`
- `_tint_of(mats)`
- `_plant_mats()`
- `_add_planting()`
- `_add_snow()`
- `_blow(sf)`
- `_add_film()`
- `_add_unit_ui()`
- `_add_bokeh()`
- `_film_opts()`
- `_preset_opts()`
- `_add_performance()`
- `_skin_mats(role)`
- `_add_buildings()`
- `_build_extra(_col)`
- `_add_head_buttons(_head)`
- `_build_shell()`
- `_rebuild()`
- `_group_header(g)`
- `_make_row(e)`
- `_make_editor(e, box)`
- `_nice_step(lo, hi, declared)`
- `_spin(lo, hi, step)`
- `_as_color(v)`
- `_differs(a, b)`
- `_is_changed(id)`
- `_mark(id)`
- `_update_status()`
- `_refresh_values()`
- `_apply_filter()`
- `_close_head(head, kept, filtering)`
- `_fmt(v)`
- `_export_text(all)`
- `_pack(v)`
- `_unpack(v)`
- `export_now(all)`
- `_on_export()`
- `load_preset(path)`
- `reset_row(id)`
- `_on_reset_all()`
- `_force_uncapped()`
- `set_measure(on)`
- `_tick_fps()`
- `_frame_ms()`
- `_fps_now()`
- `_note_change(id)`
- `_settle_probe(delta)`
- `_show_delta(id)`
- `_flip(to_base)`
- `_on_pin()`
- `_preset_names()`
- `_sync_preset_list(select)`
- `_on_preset_picked(idx)`
- `_on_save()`
- `_on_delete()`
- `_on_close()`
- `_unhandled_key_input(e)`
- `set_open(on)`
- `_stale()`
- `_process(delta)`
- `focus_group(q)`

</details>

### /root/Main/ExplosionPanel/@Control@1238
class `Control` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/ExplosionPanel/@Control@1238/@PanelContainer@1239
class `PanelContainer` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/ExplosionPanel/@Control@1238/@PanelContainer@1239/@VBoxContainer@1240
class `VBoxContainer` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/UiPanel
class `CanvasLayer` · script `res://scripts/ui/ui_panel.gd`  
67 properties · 122 methods · signals: none

<details><summary>properties</summary>

| property | type | value at dump |
|---|---|---|
| `_specs` | Dictionary | `Dict[0]` |
| `_dependents` | Dictionary | `Dict[0]` |
| `_hooks` | Array | `Array[0]` |
| `_file_group` | Dictionary | `Dict[0]` |
| `_file_inline` | Dictionary | `Dict[0]` |
| `_class_stem` | Dictionary | `Dict[0]` |
| `_rgb_count` | Dictionary | `Dict[0]` |
| `_swaps` | Array | `Array[0]` |
| `_flush_queued` | bool | `false` |
| `_canvas` | Array | `Array[0]` |
| `_tint_index` | Array | `Array[0]` |
| `_box_members` | Dictionary | `Dict[0]` |
| `_canvas_at` | int | `-6000` |
| `_picking` | bool | `false` |
| `_pick_btn` | Object | `<Button>` |
| `_boot_done` | bool | `true` |
| `_follow_depth` | int | `0` |
| `_title` | String | `DEV · UI` |
| `_width` | int | `620` |
| `_preset_dir` | String | `user://ui_presets/` |
| `_export_path` | String | `user://ui_look.txt` |
| `_toggle_keys` | Array | `Array[1]` |
| `game` | Object | `<Node3D>` |
| `_open` | bool | `false` |
| `_built` | bool | `false` |
| `_token` | int | `0` |
| `_entries` | Array | `Array[0]` |
| `_rows` | Dictionary | `Dict[0]` |
| `_defaults` | Dictionary | `Dict[0]` |
| `_groups` | Dictionary | `Dict[0]` |
| `_collapsed` | Dictionary | `Dict[1]` |
| `_sel` | Dictionary | `Dict[3]` |
| `_panel` | Object | `<PanelContainer>` |
| `_list` | Object | `<VBoxContainer>` |
| `_scroll` | Object | `<ScrollContainer>` |
| `_search` | Object | `<LineEdit>` |
| `_status` | Object | `<Label>` |
| `_preset_opt` | Object | `<OptionButton>` |
| `_name_edit` | Object | `<LineEdit>` |
| `_ab_btn` | Object | `<Button>` |
| `_measure_btn` | Object | `<Button>` |
| `_measure` | bool | `false` |
| `_ft` | 32 | `[]` |
| `_ft_n` | int | `0` |
| `_ft_at` | int | `0` |
| `_last_us` | int | `0` |
| `_probe_id` | String | `` |
| `_probe_before` | float | `0.0` |
| `_probe_t` | float | `0.0` |
| `_measure_idle` | float | `0.0` |
| `_deltas` | Dictionary | `Dict[0]` |
| `_saved_vsync` | int | `-1` |
| `_saved_cap` | int | `-1` |
| `_code_style` | int | `-1` |
| `_changed_only` | bool | `false` |
| `_sync` | bool | `false` |
| `_code` | Dictionary | `Dict[0]` |
| `_base` | Dictionary | `Dict[0]` |
| `_changes` | Dictionary | `Dict[0]` |
| `_ab_stash` | Dictionary | `Dict[0]` |
| `_showing_base` | bool | `false` |
| `_base_albedo` | Dictionary | `Dict[0]` |
| `_rebuilds` | int | `0` |
| `_dirty_set` | Dictionary | `Dict[0]` |
| `_struct_seen` | int | `-1` |
| `_camo_seen` | int | `-1` |
| `_tick` | float | `0.0` |

</details>

<details><summary>methods</summary>

- `_init()`
- `parse_colours(path)`
- `_code_part(line)`
- `_balance(text)`
- `_split_top(text)`
- `_element_parts(init)`
- `_key_text(k)`
- `_top_colon(p)`
- `_words(cls)`
- `_ui_files()`
- `_rebuild_registry()`
- `_stale()`
- `_skin_token()`
- `_read(s)`
- `_write(s, v)`
- `_eval(s)`
- `_queue_flush()`
- `_flush_look()`
- `_excluded(n)`
- `_refresh_canvas(force)`
- `_rgb_key(v)`
- `_swapped(c)`
- `_neutral(c)`
- `_retint()`
- `_make_editor(e, box)`
- `_make_row(e)`
- `move(id, v)`
- `reset_row(id)`
- `_add_head_buttons(head)`
- `_input(ev)`
- `pick_at(p)`
- `_drawn_with(path)`
- `_stems(files)`
- `_on_save()`
- `_export_text(all)`
- `_boot_tick()`
- `_process(delta)`
- `_ready()`
- `setup(g)`
- `parse_uniforms(path)`
- `_inline_includes(src, from)`
- `_parse_literal(txt, kind, is_col)`
- `_rebuild_registry()`
- `_skin_token()`
- `_is_collapsed(g)`
- `_head_text(g, open_now)`
- `_skin()`
- `_add(id, group, label, where, type, getter, setter, extra)`
- `_matches(name, stems)`
- `_add_shader_group(group, mats, where, prefix, solo, only, taken, skip)`
- `_add_environment()`
- `_add_lights()`
- `_style_word()`
- `_add_ground()`
- `_add_wind_runtime(g)`
- `_add_stone()`
- `_add_water()`
- `_struct_keys()`
- `_add_structures()`
- `_camo_mats()`
- `_add_camo()`
- `_tint_mats(mats, tint)`
- `_tint_of(mats)`
- `_plant_mats()`
- `_add_planting()`
- `_add_snow()`
- `_blow(sf)`
- `_add_film()`
- `_add_unit_ui()`
- `_add_bokeh()`
- `_film_opts()`
- `_preset_opts()`
- `_add_performance()`
- `_skin_mats(role)`
- `_add_buildings()`
- `_build_extra(_col)`
- `_add_head_buttons(_head)`
- `_build_shell()`
- `_rebuild()`
- `_group_header(g)`
- `_make_row(e)`
- `_make_editor(e, box)`
- `_nice_step(lo, hi, declared)`
- `_spin(lo, hi, step)`
- `_as_color(v)`
- `_differs(a, b)`
- `_is_changed(id)`
- `_mark(id)`
- `_update_status()`
- `_refresh_values()`
- `_apply_filter()`
- `_close_head(head, kept, filtering)`
- `_fmt(v)`
- `_export_text(all)`
- `_pack(v)`
- `_unpack(v)`
- `export_now(all)`
- `_on_export()`
- `load_preset(path)`
- `reset_row(id)`
- `_on_reset_all()`
- `_force_uncapped()`
- `set_measure(on)`
- `_tick_fps()`
- `_frame_ms()`
- `_fps_now()`
- `_note_change(id)`
- `_settle_probe(delta)`
- `_show_delta(id)`
- `_flip(to_base)`
- `_on_pin()`
- `_preset_names()`
- `_sync_preset_list(select)`
- `_on_preset_picked(idx)`
- `_on_save()`
- `_on_delete()`
- `_on_close()`
- `_unhandled_key_input(e)`
- `set_open(on)`
- `_stale()`
- `_process(delta)`
- `focus_group(q)`

</details>

### /root/Main/UiPanel/@Control@1288
class `Control` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/UiPanel/@Control@1288/@PanelContainer@1289
class `PanelContainer` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/UiPanel/@Control@1288/@PanelContainer@1289/@VBoxContainer@1290
class `VBoxContainer` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/WindowKeeper
class `Node` · script `res://scripts/core/window_keeper.gd`  
14 properties · 21 methods · signals: none

<details><summary>properties</summary>

| property | type | value at dump |
|---|---|---|
| `_gate` | int | `0` |
| `_gate_jobs` | Array | `Array[0]` |
| `_gate_t` | int | `47222` |
| `_gate_since` | int | `46063` |
| `_gate_size` | 6 | `(1920, 1080)` |
| `_gate_why` | String | `fullscreen` |
| `wanted` | bool | `true` |
| `chosen` | bool | `true` |
| `puts` | int | `0` |
| `gave_up` | bool | `false` |
| `_watch` | bool | `true` |
| `_settled` | int | `78` |
| `_looks` | int | `78` |
| `_timer` | Object | `<Timer>` |

</details>

<details><summary>methods</summary>

- `_ready()`
- `_notification(what)`
- `is_full(m)`
- `choose(on, why)`
- `shown_fullscreen()`
- `look()`
- `decide(want_full, mode, covers, tries, given_up)`
- `covers_screen()`
- `_set_mode(on)`
- `_apply_mode(on)`
- `_inside_a_screen()`
- `fit_windowed(screen)`
- `gate_on()`
- `change_screen(job, why)`
- `_hold(job, why)`
- `_process(_delta)`
- `_release(now)`
- `_exit_tree()`
- `_word(on)`
- `describe()`
- `screens()`

</details>

### /root/Main/WindowKeeper/@Timer@1325
class `Timer` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/MenuMusic
class `Node` · script `res://scripts/fx/menu_music.gd`  
23 properties · 23 methods · signals: none

<details><summary>properties</summary>

| property | type | value at dump |
|---|---|---|
| `_boot_owed` | bool | `false` |
| `hold` | 25 | `<anonymous lambda>(self lambda)` |
| `track` | int | `0` |
| `started_us` | int | `47605392` |
| `_p` | Object | `<AudioStreamPlayer>` |
| `_amp` | float | `1.0` |
| `_want` | float | `1.0` |
| `_fade` | float | `2.5` |
| `_warned` | Dictionary | `Dict[0]` |
| `_held_since` | int | `0` |
| `_between` | bool | `false` |
| `_run` | int | `1` |
| `_w` | Object | `<AudioStreamPlayer>` |
| `_wamp` | float | `1.0` |
| `_wwant` | float | `1.0` |
| `_wfade` | float | `2.5` |
| `_rng` | Object | `<RandomNumberGenerator>` |
| `_wind_path` | String | `` |
| `_fetching` | Dictionary | `Dict[1]` |
| `_owe_track` | int | `-1` |
| `_owe_amp` | float | `-1.0` |
| `_owe_wind` | bool | `false` |
| `_owe_wamp` | float | `-1.0` |

</details>

<details><summary>methods</summary>

- `_ready()`
- `play(fade)`
- `_begin(fade)`
- `stop(keep_wind)`
- `is_playing()`
- `wind_playing()`
- `_picture_up()`
- `_deal_wind()`
- `_start_wind(amp)`
- `_in_memory(path)`
- `_order()`
- `_stream(path)`
- `_prefetch(path)`
- `_start(i, amp, tries)`
- `_on_finished()`
- `_next(run)`
- `sfx_bus()`
- `reduck()`
- `_duck()`
- `duck_tunnel()`
- `_volume()`
- `_wind_volume()`
- `_process(delta)`

</details>

### /root/Main/MenuMusic/Theme
class `AudioStreamPlayer` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/MenuMusic/Wind
class `AudioStreamPlayer` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/MenuPicture
class `CanvasLayer` · script `res://scripts/ui/menu_picture.gd`  
3 properties · 7 methods · signals: none

<details><summary>properties</summary>

| property | type | value at dump |
|---|---|---|
| `_rect` | Object | `<TextureRect>` |
| `_zoom_mat` | Object | `<ShaderMaterial>` |
| `up_s` | float | `30.7690630000017` |

</details>

<details><summary>methods</summary>

- `show_on(game)`
- `clear(game)`
- `texture()`
- `zoom_at(t)`
- `_ready()`
- `_process(delta)`
- `_breathe()`

</details>

### /root/Main/MenuPicture/@TextureRect@1326
class `TextureRect` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/TesterMenu
class `CanvasLayer` · script `res://scripts/ui/tester_menu.gd`  
151 properties · 164 methods · signals: play_pressed, tutorial_pressed, campaign_pressed, royale_pressed, benchmark_pressed, hunt_pressed, defend_pressed, auto_battle_pressed, quit_pressed, host_pressed, join_requested, leave_pressed, join_page_toggled, mode_toggled, invite_copy_pressed, let_in_requested, return_copy_pressed, graphics_changed, display_toggled, aa_changed, res_changed, cam_speed_changed, fps_changed, show_fps_changed, reports_changed, reports_name_changed, vsync_changed, cleanup_changed, markers_changed, marks_opacity_changed, bubbles_changed, soldier_ui_changed, blood_changed, record_replays_changed, reflections_changed, voice_changed, save_every_changed

<details><summary>properties</summary>

| property | type | value at dump |
|---|---|---|
| `graphics_preset` | int | `7` |
| `fullscreen` | bool | `true` |
| `aa_mode` | int | `-1` |
| `full_res` | bool | `true` |
| `cam_speed` | float | `1.0` |
| `fps_cap` | int | `144` |
| `show_fps_on` | bool | `true` |
| `reports_on` | bool | `true` |
| `reports_name` | String | `` |
| `vsync` | bool | `true` |
| `cleanup_idx` | int | `2` |
| `markers_idx` | int | `2` |
| `bubbles_on` | bool | `true` |
| `soldier_ui_on` | bool | `true` |
| `blood_on` | bool | `true` |
| `record_replays_on` | bool | `false` |
| `reflections_on` | bool | `true` |
| `voice_level` | float | `0.75` |
| `marks_opacity` | float | `0.8` |
| `map_idx` | int | `15` |
| `gen_code` | String | `` |
| `_gen_page` | Object | `<null>` |
| `infantry` | bool | `false` |
| `_infantry_btn` | Object | `<Button>` |
| `drones_on` | bool | `true` |
| `spectate` | bool | `false` |
| `_drones_btn` | Object | `<null>` |
| `fog_idx` | int | `1` |
| `_fog_btn` | Object | `<Button>` |
| `ai_general` | String | `experimental_v2` |
| `_ai_btn` | Object | `<Button>` |
| `ai_supply` | int | `100` |
| `_supply_btn` | Object | `<Button>` |
| `map_size` | int | `1` |
| `_size_btn` | Object | `<Button>` |
| `_size_note` | Object | `<Label>` |
| `_note_map` | int | `-1` |
| `faction_idx` | int | `0` |
| `enemy_idx` | int | `1` |
| `three_sides` | bool | `false` |
| `many_sides` | int | `0` |
| `rts_rules` | int | `1` |
| `rts_tickets` | int | `0` |
| `_rules_btn` | Object | `<Button>` |
| `_rules_note` | Object | `<Label>` |
| `_side_page` | Object | `<VBoxContainer>` |
| `_on_side` | bool | `false` |
| `_side_buttons` | Array | `Array[3]` |
| `_start_btn` | Object | `<Button>` |
| `_side_marks` | Array | `Array[3]` |
| `_enemy_btn` | Object | `<Button>` |
| `_enemy_note` | Object | `<Label>` |
| `_watch_note` | Object | `<Label>` |
| `_root` | Object | `<Control>` |
| `auto_page` | Object | `<null>` |
| `_on_auto` | bool | `false` |
| `_auto_btn` | Object | `<Button>` |
| `_bench_btn` | Object | `<Button>` |
| `_chrome` | Array | `Array[4]` |
| `_main_page` | Object | `<VBoxContainer>` |
| `_single_page` | Object | `<VBoxContainer>` |
| `_on_single` | bool | `false` |
| `_net_page` | Object | `<VBoxContainer>` |
| `_on_net` | bool | `false` |
| `reveal` | bool | `true` |
| `_slab` | Object | `<TextureRect>` |
| `_slab_tween` | Object | `<null>` |
| `_options_page` | Object | `<VBoxContainer>` |
| `_maps_page` | Object | `<VBoxContainer>` |
| `_map_buttons` | Array | `Array[18]` |
| `_maps_wide` | bool | `true` |
| `_single_wide` | bool | `true` |
| `_gfx_row` | Object | `<Button>` |
| `_gfx_note` | Object | `<Label>` |
| `_display_btn` | Object | `<Button>` |
| `_aa_btn` | Object | `<Button>` |
| `_fill_btn` | Object | `<Button>` |
| `_fill_note` | Object | `<Label>` |
| `_res_btn` | Object | `<Button>` |
| `_cam_btn` | Object | `<Button>` |
| `_fps_btn` | Object | `<Button>` |
| `_show_fps_btn` | Object | `<Button>` |
| `_vsync_btn` | Object | `<Button>` |
| `_cleanup_btn` | Object | `<Button>` |
| `_markers_btn` | Object | `<Button>` |
| `_bubbles_btn` | Object | `<Button>` |
| `_soldier_ui_btn` | Object | `<Button>` |
| `_layout_btn` | Object | `<Button>` |
| `_ui_size_row` | Object | `<Button>` |
| `_blood_btn` | Object | `<Button>` |
| `_record_btn` | Object | `<Button>` |
| `_reflect_btn` | Object | `<Button>` |
| `_voice_row` | Object | `<Button>` |
| `_marks_opacity_row` | Object | `<Button>` |
| `_sound` | Object | `<RefCounted>` |
| `_aa_note` | Object | `<Label>` |
| `_hint` | Object | `<Label>` |
| `_mark` | Object | `<Label>` |
| `_buttons` | Array | `Array[5]` |
| `_focus` | int | `0` |
| `_on_options` | bool | `false` |
| `_on_maps` | bool | `false` |
| `_on_join` | bool | `false` |
| `_join_page` | Object | `<VBoxContainer>` |
| `_host_page` | Object | `<VBoxContainer>` |
| `_on_host` | bool | `false` |
| `_mode_btn` | Object | `<Button>` |
| `_invite_btn` | Object | `<Button>` |
| `_host_status` | Object | `<Label>` |
| `_let_in_edit` | Object | `<LineEdit>` |
| `_let_in_btn` | Object | `<Button>` |
| `_return_btn` | Object | `<Button>` |
| `_join_note` | Object | `<Label>` |
| `_play_btn` | Object | `<Button>` |
| `_tutorial_btn` | Object | `<Button>` |
| `_campaign_btn` | Object | `<Button>` |
| `_host_btn` | Object | `<Button>` |
| `_join_btn` | Object | `<Button>` |
| `_lobby_btn` | Object | `<Button>` |
| `_tv_btn` | Object | `<Button>` |
| `_tv_note` | Object | `<Label>` |
| `_tv_busy` | bool | `false` |
| `_replays_btn` | Object | `<Button>` |
| `_replays_page` | Object | `<null>` |
| `_on_replays` | bool | `false` |
| `_credits_page` | Object | `<null>` |
| `_on_credits` | bool | `false` |
| `_want_credits` | bool | `false` |
| `_lobby_page` | Object | `<VBoxContainer>` |
| `_on_lobby` | bool | `false` |
| `_hunt_page` | Object | `<null>` |
| `_on_hunt` | bool | `false` |
| `_hunt_btn` | Object | `<Button>` |
| `hunt_army` | Object | `<null>` |
| `_defend_page` | Object | `<null>` |
| `_on_defend` | bool | `false` |
| `_defend_btn` | Object | `<Button>` |
| `_notes` | Object | `<Control>` |
| `_net_label` | Object | `<Label>` |
| `_addr` | Object | `<LineEdit>` |
| `_reports_btn` | Object | `<Button>` |
| `_options_scroll` | Object | `<ScrollContainer>` |
| `_name_field` | Object | `<LineEdit>` |
| `_lan_box` | Object | `<VBoxContainer>` |
| `_lan_keys` | String | `` |
| `_join_status` | Object | `<Label>` |
| `_net_role` | int | `0` |
| `_net_versus` | bool | `false` |
| `_expiry_text` | String | `DEMO · v0.1.212  build 04 Dec 06:23 · © 2026 RBGames` |
| `save_every_on` | bool | `false` |
| `_save_every_btn` | Object | `<Button>` |

</details>

<details><summary>methods</summary>

- `map_hidden(i)`
- `map_of_name(word)`
- `is_front(i)`
- `demo()`
- `demo_cut()`
- `drones_row()`
- `faction_hidden(i)`
- `@ACCENT_getter()`
- `@DIM_getter()`
- `@MUTE_getter()`
- `opening_rules()`
- `_ready()`
- `_slab_to(w)`
- `_reveal()`
- `_mode_row(word, cb, i)`
- `_single_columns()`
- `_leave_for_single()`
- `_mode_shown(b, on)`
- `_column(into)`
- `_section(text)`
- `_inset(c, right)`
- `_open_tv()`
- `_tv_say(text)`
- `_page()`
- `_indent(c)`
- `_option(into, label, value, cb)`
- `_join(into, b)`
- `_slider(into, label, value, cb)`
- `_slider_on(into)`
- `_notification(what)`
- `set_expiry_text(t)`
- `set_graphics_preset(p)`
- `set_fullscreen(on)`
- `set_aa_mode(mode)`
- `set_fps_cap(cap)`
- `set_vsync(on)`
- `_cycle_fps()`
- `set_show_fps(on)`
- `_toggle_show_fps()`
- `set_reports(on)`
- `_toggle_reports()`
- `set_save_every(on)`
- `_toggle_save_every()`
- `set_reports_name(name)`
- `_name_done(t)`
- `_toggle_vsync()`
- `set_cleanup(idx)`
- `set_unit_markers(idx)`
- `_cycle_markers()`
- `set_speech_bubbles(on)`
- `_toggle_bubbles()`
- `set_soldier_ui(on)`
- `_toggle_layout()`
- `_toggle_soldier_ui()`
- `set_blood(on)`
- `_toggle_blood()`
- `set_record_replays(on)`
- `_toggle_record_replays()`
- `_record_replays_answered(yes)`
- `set_reflections(on)`
- `_toggle_reflections()`
- `_refresh_reflections()`
- `set_voice_level(v)`
- `_drag_voice(v)`
- `_nudge_voice(d)`
- `set_marks_opacity(v)`
- `_drag_marks_opacity(v)`
- `_nudge_marks_opacity(d)`
- `_nudge(d)`
- `_wire_markers()`
- `display_value(on)`
- `res_value(full)`
- `set_cam_speed(s)`
- `_cycle_cam_speed()`
- `set_full_res(on)`
- `_toggle_fill()`
- `_toggle_res()`
- `on_off(on)`
- `aa_value(mode)`
- `aa_text(mode)`
- `fps_value(cap)`
- `cleanup_value(idx)`
- `_toggle_drones()`
- `_step_fog()`
- `_step_ai()`
- `_step_supply()`
- `size_value(idx)`
- `size_steps(m)`
- `size_locked(m, idx)`
- `size_shown(idx)`
- `size_plain(idx)`
- `_size_calm()`
- `_shown_size(idx, m)`
- `_cycle_size()`
- `_apply_size_note()`
- `markers_value(idx)`
- `preset_note(preset, aa)`
- `_make_button(into, text, cb, compact)`
- `_map_picture(b, i)`
- `_picture_behind(b, path)`
- `_show_page(options, maps, join, host, side, lobby, hunt, single, net, replays)`
- `_place_hint()`
- `set_join_note(t)`
- `_collect_buttons(n)`
- `_grab(i)`
- `_open_options()`
- `_open_notes()`
- `_close_options()`
- `_open_single()`
- `_close_single()`
- `_back_to_single()`
- `_open_replays()`
- `_open_credits()`
- `_on_multiplayer()`
- `_close_net()`
- `_back_to_net()`
- `_on_play()`
- `open_infantry()`
- `_infantry_next(code)`
- `open_auto()`
- `_set_auto(on)`
- `_close_maps()`
- `_pick_map(i)`
- `_open_gen()`
- `_gen_next(code)`
- `_side_row(i)`
- `_pick_side(i)`
- `_choose_side(i)`
- `_start_match()`
- `_open_side(i)`
- `_mark_side()`
- `_pick_spectate()`
- `_close_side()`
- `mode_value(r, t)`
- `tickets_value(t)`
- `_cycle_mode()`
- `_apply_mode()`
- `_cycle_enemy()`
- `three_offered()`
- `_apply_enemy_note()`
- `_band_word(f)`
- `_on_quit()`
- `_current_page()`
- `steam_up()`
- `_on_lobby_btn()`
- `open_hunt()`
- `open_defend()`
- `open_hunt_army(a, seat, cap, purse, done_cb)`
- `_close_lobby()`
- `open_sandbox_for_lobby()`
- `_back_to_lobby()`
- `_ring_refresh()`
- `_on_host_btn()`
- `_close_host()`
- `_stop_hosting()`
- `_on_join_btn()`
- `_close_join()`
- `set_join_address(a)`
- `set_net_state(role, _stage, status, lan, versus, invite, return_code)`
- `_nudge_graphics(d)`
- `_apply_gfx_label()`
- `_cycle_aa()`
- `_cycle_cleanup()`
- `_unhandled_input(e)`

</details>

### /root/Main/TesterMenu/@Control@1327
class `Control` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/TesterMenu/@Control@1327/@TextureRect@1328
class `TextureRect` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/TesterMenu/@Control@1327/MenuSnow
class `ColorRect` · script `res://scripts/ui/menu_snow.gd`  
1 properties · 4 methods · signals: none

<details><summary>properties</summary>

| property | type | value at dump |
|---|---|---|
| `up_s` | float | `30.7690630000017` |

</details>

<details><summary>methods</summary>

- `make()`
- `_ready()`
- `_shape()`
- `_process(delta)`

</details>

### /root/Main/TesterMenu/@Control@1327/@TextureRect@1330
class `TextureRect` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/TesterMenu/@Control@1327/MenuLogo
class `TextureRect` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/TesterMenu/@Control@1327/@Label@1331
class `Label` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/TesterMenu/@Control@1327/@ColorRect@1332
class `ColorRect` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/TesterMenu/@Control@1327/@VBoxContainer@1333
class `VBoxContainer` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/TesterMenu/@Control@1327/@VBoxContainer@1333/@Button@1334
class `Button` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/TesterMenu/@Control@1327/@VBoxContainer@1333/@Button@1335
class `Button` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/TesterMenu/@Control@1327/@VBoxContainer@1333/@Button@1336
class `Button` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/TesterMenu/@Control@1327/@VBoxContainer@1333/@Button@1337
class `Button` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/TesterMenu/@Control@1327/@VBoxContainer@1333/@Button@1338
class `Button` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/TesterMenu/@Control@1327/@VBoxContainer@1333/@Control@1339
class `Control` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/TesterMenu/@Control@1327/@VBoxContainer@1333/@Button@1340
class `Button` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/TesterMenu/@Control@1327/@VBoxContainer@1333/@Button@1341
class `Button` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/TesterMenu/@Control@1327/@VBoxContainer@1333/@Control@1342
class `Control` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/TesterMenu/@Control@1327/@VBoxContainer@1333/@Label@1343
class `Label` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/TesterMenu/@Control@1327/@VBoxContainer@1333/@Label@1344
class `Label` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/TesterMenu/@Control@1327/@VBoxContainer@1345
class `VBoxContainer` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/TesterMenu/@Control@1327/@VBoxContainer@1345/@Label@1346
class `Label` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/TesterMenu/@Control@1327/@VBoxContainer@1345/@Control@1347
class `Control` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/TesterMenu/@Control@1327/@VBoxContainer@1345/@HBoxContainer@1402
class `HBoxContainer` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/TesterMenu/@Control@1327/@VBoxContainer@1345/@Control@1405
class `Control` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/TesterMenu/@Control@1327/@VBoxContainer@1345/@Button@1406
class `Button` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/TesterMenu/@Control@1327/@VBoxContainer@1407
class `VBoxContainer` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/TesterMenu/@Control@1327/@VBoxContainer@1407/@Label@1408
class `Label` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/TesterMenu/@Control@1327/@VBoxContainer@1407/@Control@1409
class `Control` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/TesterMenu/@Control@1327/@VBoxContainer@1407/@MarginContainer@1411
class `MarginContainer` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/TesterMenu/@Control@1327/@VBoxContainer@1407/@Control@1412
class `Control` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/TesterMenu/@Control@1327/@VBoxContainer@1407/@Button@1413
class `Button` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/TesterMenu/@Control@1327/@VBoxContainer@1407/@Button@1414
class `Button` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/TesterMenu/@Control@1327/@VBoxContainer@1407/@Control@1415
class `Control` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/TesterMenu/@Control@1327/@VBoxContainer@1407/@Button@1416
class `Button` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/TesterMenu/@Control@1327/@ScrollContainer@1420
class `ScrollContainer` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/TesterMenu/@Control@1327/@ScrollContainer@1420/@MarginContainer@1421
class `MarginContainer` · script `-`  
1 properties · 2 methods · signals: none

<details><summary>properties</summary>

| property | type | value at dump |
|---|---|---|
| `solid` | float | `0.0` |

</details>

<details><summary>methods</summary>

- `_ready()`
- `_draw()`

</details>

### /root/Main/TesterMenu/@Control@1327/@VBoxContainer@1530
class `VBoxContainer` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/TesterMenu/@Control@1327/@VBoxContainer@1530/@Label@1531
class `Label` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/TesterMenu/@Control@1327/@VBoxContainer@1530/@Control@1532
class `Control` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/TesterMenu/@Control@1327/@VBoxContainer@1530/@HBoxContainer@1533
class `HBoxContainer` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/TesterMenu/@Control@1327/@VBoxContainer@1530/@Control@1628
class `Control` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/TesterMenu/@Control@1327/@VBoxContainer@1530/@MarginContainer@1630
class `MarginContainer` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/TesterMenu/@Control@1327/@VBoxContainer@1530/@Control@1631
class `Control` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/TesterMenu/@Control@1327/@VBoxContainer@1530/@Button@1632
class `Button` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/TesterMenu/@Control@1327/@VBoxContainer@1633
class `VBoxContainer` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/TesterMenu/@Control@1327/@VBoxContainer@1633/@Label@1634
class `Label` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/TesterMenu/@Control@1327/@VBoxContainer@1633/@Control@1635
class `Control` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/TesterMenu/@Control@1327/@VBoxContainer@1633/@VBoxContainer@1636
class `VBoxContainer` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/TesterMenu/@Control@1327/@VBoxContainer@1633/@VBoxContainer@1641
class `VBoxContainer` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/TesterMenu/@Control@1327/@VBoxContainer@1633/@VBoxContainer@1646
class `VBoxContainer` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/TesterMenu/@Control@1327/@VBoxContainer@1633/@Control@1651
class `Control` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/TesterMenu/@Control@1327/@VBoxContainer@1633/@MarginContainer@1653
class `MarginContainer` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/TesterMenu/@Control@1327/@VBoxContainer@1633/@Control@1654
class `Control` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/TesterMenu/@Control@1327/@VBoxContainer@1633/@Button@1656
class `Button` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/TesterMenu/@Control@1327/@VBoxContainer@1633/@MarginContainer@1658
class `MarginContainer` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/TesterMenu/@Control@1327/@VBoxContainer@1633/@MarginContainer@1659
class `MarginContainer` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/TesterMenu/@Control@1327/@VBoxContainer@1633/@Button@1661
class `Button` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/TesterMenu/@Control@1327/@VBoxContainer@1633/@MarginContainer@1663
class `MarginContainer` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/TesterMenu/@Control@1327/@VBoxContainer@1633/@MarginContainer@1664
class `MarginContainer` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/TesterMenu/@Control@1327/@VBoxContainer@1633/@Button@1666
class `Button` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/TesterMenu/@Control@1327/@VBoxContainer@1633/@MarginContainer@1667
class `MarginContainer` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/TesterMenu/@Control@1327/@VBoxContainer@1633/@Button@1669
class `Button` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/TesterMenu/@Control@1327/@VBoxContainer@1633/@MarginContainer@1671
class `MarginContainer` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/TesterMenu/@Control@1327/@VBoxContainer@1633/@Button@1673
class `Button` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/TesterMenu/@Control@1327/@VBoxContainer@1633/@Button@1675
class `Button` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/TesterMenu/@Control@1327/@VBoxContainer@1633/@Control@1676
class `Control` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/TesterMenu/@Control@1327/@VBoxContainer@1633/@MarginContainer@1678
class `MarginContainer` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/TesterMenu/@Control@1327/@VBoxContainer@1633/@Control@1679
class `Control` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/TesterMenu/@Control@1327/@VBoxContainer@1633/@Button@1680
class `Button` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/TesterMenu/@Control@1327/@VBoxContainer@1633/@MarginContainer@1682
class `MarginContainer` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/TesterMenu/@Control@1327/@VBoxContainer@1633/@Control@1683
class `Control` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/TesterMenu/@Control@1327/@VBoxContainer@1633/@HBoxContainer@1684
class `HBoxContainer` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/TesterMenu/@Control@1327/@VBoxContainer@1688
class `VBoxContainer` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/TesterMenu/@Control@1327/@VBoxContainer@1688/@Label@1689
class `Label` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/TesterMenu/@Control@1327/@VBoxContainer@1688/@Control@1690
class `Control` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/TesterMenu/@Control@1327/@VBoxContainer@1688/@VBoxContainer@1691
class `VBoxContainer` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/TesterMenu/@Control@1327/@VBoxContainer@1688/@MarginContainer@1693
class `MarginContainer` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/TesterMenu/@Control@1327/@VBoxContainer@1688/@LineEdit@1694
class `LineEdit` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/TesterMenu/@Control@1327/@VBoxContainer@1688/@Button@1695
class `Button` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/TesterMenu/@Control@1327/@VBoxContainer@1688/@MarginContainer@1697
class `MarginContainer` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/TesterMenu/@Control@1327/@VBoxContainer@1688/@Button@1698
class `Button` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/TesterMenu/@Control@1327/@VBoxContainer@1688/@MarginContainer@1700
class `MarginContainer` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/TesterMenu/@Control@1327/@VBoxContainer@1688/@Control@1701
class `Control` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/TesterMenu/@Control@1327/@VBoxContainer@1688/@Button@1702
class `Button` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/TesterMenu/@Control@1327/@VBoxContainer@1703
class `VBoxContainer` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/TesterMenu/@Control@1327/@VBoxContainer@1703/@Label@1704
class `Label` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/TesterMenu/@Control@1327/@VBoxContainer@1703/@Control@1705
class `Control` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/TesterMenu/@Control@1327/@VBoxContainer@1703/@Button@1707
class `Button` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/TesterMenu/@Control@1327/@VBoxContainer@1703/@MarginContainer@1709
class `MarginContainer` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/TesterMenu/@Control@1327/@VBoxContainer@1703/@Button@1710
class `Button` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/TesterMenu/@Control@1327/@VBoxContainer@1703/@LineEdit@1711
class `LineEdit` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/TesterMenu/@Control@1327/@VBoxContainer@1703/@Button@1712
class `Button` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/TesterMenu/@Control@1327/@VBoxContainer@1703/@Control@1713
class `Control` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/TesterMenu/@Control@1327/@VBoxContainer@1703/@Button@1714
class `Button` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/TesterMenu/@Control@1327/@VBoxContainer@1703/@Button@1715
class `Button` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/TesterMenu/@Control@1327/@VBoxContainer@1703/@Button@1716
class `Button` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/TesterMenu/@Control@1327/@VBoxContainer@1717
class `VBoxContainer` · script `res://scripts/ui/lobby_page.gd`  
16 properties · 36 methods · signals: back_pressed, rebuilt

<details><summary>properties</summary>

| property | type | value at dump |
|---|---|---|
| `lobby` | Object | `<null>` |
| `make_button` | 25 | `null::null` |
| `make_option` | 25 | `CanvasLayer(TesterMenu)::_option` |
| `open_army` | 25 | `CanvasLayer(TesterMenu)::open_hunt_army` |
| `open_sandbox` | 25 | `CanvasLayer(TesterMenu)::open_sandbox_for_lobby` |
| `_head` | Object | `<null>` |
| `_body` | Object | `<null>` |
| `_scroll` | Object | `<null>` |
| `_foot` | Object | `<null>` |
| `_avail` | float | `0.0` |
| `_chat_edit` | Object | `<null>` |
| `_chat_lines` | Object | `<null>` |
| `_primary` | Object | `<null>` |
| `_was_in` | bool | `false` |
| `_loading_armed` | bool | `false` |
| `_beside` | bool | `false` |

</details>

<details><summary>methods</summary>

- `_init(l, factory)`
- `_ready()`
- `_exit_tree()`
- `_notification(what)`
- `_inset(c, top, bottom)`
- `_loading_tick()`
- `set_open(on)`
- `primary()`
- `rebuild()`
- `_keep_focus()`
- `_restore_focus(key, caret)`
- `fit(avail)`
- `_size_scroll()`
- `go_back()`
- `_note(text, colour, w)`
- `_eyebrow(text)`
- `_title(text)`
- `_foot_back()`
- `_quiet(text, cb)`
- `_build_list()`
- `_build_lobby()`
- `_place_map_card()`
- `_map_fits_beside()`
- `_row_w(beside)`
- `_pair()`
- `_what_it_makes(mode)`
- `_army_word(side)`
- `_layout_seats()`
- `_seat_row(seat, small)`
- `_match_card()`
- `_chat_card()`
- `_squads()`
- `_hunt_seats()`
- `_colour_row(w)`
- `_army_row(w)`
- `_hunt_seat(seat, me, w)`

</details>

### /root/Main/TesterMenu/@Control@1327/@Label@1718
class `Label` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/TesterMenu/@Control@1327/Expiry
class `Label` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/TesterMenu/@Control@1327/PatchNotes
class `Control` · script `res://scripts/ui/patch_notes_view.gd`  
14 properties · 27 methods · signals: closed

<details><summary>properties</summary>

| property | type | value at dump |
|---|---|---|
| `_card` | Object | `<null>` |
| `_tab` | Object | `<Control>` |
| `_rise` | float | `0.0` |
| `_owed` | bool | `false` |
| `_open` | bool | `false` |
| `_main` | bool | `true` |
| `_shown` | float | `0.0` |
| `_tween` | Object | `<null>` |
| `_scrim` | Object | `<null>` |
| `_sheet` | Object | `<null>` |
| `_scroll` | Object | `<null>` |
| `_list` | Object | `<null>` |
| `_fade_top` | Object | `<null>` |
| `_fade_foot` | Object | `<null>` |

</details>

<details><summary>methods</summary>

- `_ready()`
- `_begin()`
- `_arrive(v)`
- `_place()`
- `_input(e)`
- `_spend()`
- `set_main(on)`
- `is_open()`
- `open()`
- `close()`
- `_go(to)`
- `_show(v)`
- `sheet_height()`
- `_hide_sheet()`
- `_build_sheet()`
- `_fill()`
- `_item(text)`
- `_prose(text, w)`
- `_label(text, f, px, colour)`
- `_thin_bar(bar)`
- `_edge_fade(top)`
- `_edges()`
- `_scroll_by(px)`
- `_on_key(e)`
- `_on_scrim(e)`
- `_warm()`
- `wrap(text, f, px, w, most)`

</details>

### /root/Main/TesterMenu/@Control@1327/PatchNotes/@Control@1719
class `Control` · script `-`  
2 properties · 5 methods · signals: picked

<details><summary>properties</summary>

| property | type | value at dump |
|---|---|---|
| `version` | String | `v0.1.212` |
| `hover` | bool | `false` |

</details>

<details><summary>methods</summary>

- `setup(u)`
- `width()`
- `_lit(on)`
- `_gui_input(e)`
- `_draw()`

</details>

### /root/QuitGuard
class `Node` · script `res://scripts/core/quit_guard.gd`  
1 properties · 7 methods · signals: none

<details><summary>properties</summary>

| property | type | value at dump |
|---|---|---|
| `_asked_ms` | int | `-1` |

</details>

<details><summary>methods</summary>

- `_init()`
- `_enter_tree()`
- `_exit_tree()`
- `busy()`
- `_notification(what)`
- `_process(_dt)`
- `_away()`

</details>

### /root/SoundKeeper
class `Node` · script `res://scripts/fx/sound_keeper.gd`  
4 properties · 7 methods · signals: none

<details><summary>properties</summary>

| property | type | value at dump |
|---|---|---|
| `_acc` | float | `0.076384` |
| `_last_reset` | float | `-100.0` |
| `_cap` | Object | `<AudioEffectCapture>` |
| `_test_t` | float | `-1.0` |

</details>

<details><summary>methods</summary>

- `ok(x, fallback)`
- `setup(tree)`
- `_ready()`
- `_process(delta)`
- `_reset_all(why)`
- `_clean(e)`
- `_poison_for_test()`

</details>

### /root/PlayLog
class `Node` · script `res://scripts/core/play_log.gd`  
39 properties · 70 methods · signals: none

<details><summary>properties</summary>

| property | type | value at dump |
|---|---|---|
| `_shaders_at` | 31 | `[0, 22, 8]` |
| `_shaders_new` | 31 | `[0, 0, 0]` |
| `game` | Object | `<Node3D>` |
| `_file` | Object | `<FileAccess>` |
| `_logger` | Object | `<Logger>` |
| `_written` | int | `4410` |
| `_full` | bool | `false` |
| `_flush_t` | float | `0.20832` |
| `_state_t` | float | `30.7690630000017` |
| `_frames` | int | `3998` |
| `_span` | float | `30.7690630000017` |
| `_worst` | float | `148.668333333333` |
| `_slow` | int | `15` |
| `_cost_us` | int | `49549` |
| `_down` | Dictionary | `Dict[0]` |
| `_burst` | String | `` |
| `_burst_n` | int | `0` |
| `_burst_t` | int | `0` |
| `_typed` | int | `0` |
| `_phase` | String | `none` |
| `_arena_id` | int | `0` |
| `_match_us` | int | `0` |
| `_supply_id` | int | `0` |
| `_seen` | Dictionary | `Dict[0]` |
| `_last_supply` | Dictionary | `Dict[0]` |
| `_session_id` | int | `1671195264398` |
| `_pause_id` | int | `0` |
| `_menu_id` | int | `2334499289093` |
| `_record` | Object | `<null>` |
| `_records` | 34 | `[]` |
| `_match_n` | int | `0` |
| `_marks` | int | `0` |
| `_record_over` | int | `0` |
| `_toast` | Object | `<null>` |
| `_toast_t` | float | `0.0` |
| `_note_layer` | Object | `<null>` |
| `_note_edit` | Object | `<null>` |
| `_note_mark` | int | `0` |
| `_writing` | int | `6075` |

</details>

<details><summary>methods</summary>

- `start(g)`
- `note(tag, text)`
- `scrub(s)`
- `folder()`
- `_clock(us)`
- `_open()`
- `_prune()`
- `_header()`
- `_flush()`
- `_flush_async()`
- `_settle()`
- `_take()`
- `_write_job(job)`
- `_arg_int(prefix)`
- `_close(why)`
- `_exit_tree()`
- `_notification(what)`
- `_ready()`
- `_unhandled_key_input(_e)`
- `_on_resized()`
- `_process(delta)`
- `_read_shaders()`
- `_shaders_said()`
- `_shaders_attrs()`
- `_hitch_note()`
- `_input(e)`
- `_mouse(e)`
- `_key(e)`
- `_count_burst(what)`
- `_end_burst()`
- `_button_name(b)`
- `_mods(e)`
- `_under()`
- `_held(cl)`
- `ui_words(c)`
- `thing(o)`
- `_going_up(o)`
- `side(team)`
- `at(n)`
- `_housekeep()`
- `_match_words()`
- `_rules_words(c)`
- `_verdict()`
- `_match_clock()`
- `_start_record()`
- `_end_record()`
- `_mark_key(e)`
- `_rec_key(e)`
- `_campaign_map_up()`
- `mark()`
- `_open_note(n)`
- `_save_note(text)`
- `_close_note()`
- `_show_toast(text)`
- `save_report()`
- `_save_every(had_match)`
- `record_paths()`
- `attach(file)`
- `flush_now()`
- `_save_report(quiet)`
- `_state_words()`
- `_watch_world()`
- `_on_supply(team, amount)`
- `killed(who)`
- `_on_knocked(who)`
- `_knocked_by(v)`
- `_on_finished(who)`
- `_on_produced(who, kind, unit)`
- `_watch_session()`
- `_watch_menus()`

</details>
