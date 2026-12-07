# Defilade game API (generated)

From `defilade_api_dump.json` dumped 2026-12-07T12:15:49 · Godot 4.7.1-stable (defilade_mt7v) · DefiladeSE 1.1.0. Regenerate with `tools/dump_to_md.py`.

Read/write with `api.get_game_prop(name)` / `api.set_game_prop(name, value)`, call methods with `api.get_game().call("name", args...)`.

## Main (`game.gd`) by topic

### Economy (supply, manpower, tickets)

| property | type | value at dump |
|---|---|---|
| `supply` | Object | `<Node>` |
| `frame_pose_cost_us` | float | `105.502792751225` |

Methods: `_ai_budget_us()`

### Soldiers & squads

| property | type | value at dump |
|---|---|---|
| `squads` | Array | `Array[3]` |
| `soldiers` | Array | `Array[16]` |
| `squad_talk` | Object | `<RefCounted>` |
| `tester_menu` | Object | `<null>` |
| `pause_menu` | Object | `<CanvasLayer>` |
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
| `soldier_px` | float | `45.0` |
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
| `vehicles` | Array | `Array[9]` |
| `_backdrop_team_hulls` | Array | `Array[0]` |
| `helipad` | Object | `<Node3D>` |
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
| `fog` | Object | `<Node3D>` |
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
| `_cam_zoom` | float | `36.0` |
| `_zoom_to` | float | `36.0` |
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
| `trench` | Object | `<Node3D>` |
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
| `_sun_blur_base` | float | `1.10699999332428` |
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
| `pause_menu` | Object | `<CanvasLayer>` |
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
| `tester_menu` | Object | `<null>` |
| `pause_menu` | Object | `<CanvasLayer>` |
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
| `_fp_sample_sync` | int | `35` |

Methods: `_boot_steam()`, `set_vsync(on)`, `pit_net_hit(a, b)`, `net_forfeit(win_team, reason)`, `net_shot(cls, shooter, from, to, hit_normal, did_hit, tracer, skipped, had_victim, airframe, landing)`, `net_build_match(c)`

### Weather & environment

| property | type | value at dump |
|---|---|---|
| `_ai_drain_pending` | bool | `false` |
| `_ai_drain_queued_us` | int | `74912348` |
| `snowfall` | Object | `<Node3D>` |
| `_kept_snowfall` | Object | `<null>` |
| `_sun` | Object | `<DirectionalLight3D>` |
| `_env` | Object | `<Environment>` |
| `room_lights` | Object | `<Node3D>` |
| `_tracer_flight` | 32 | `[1.0, 1.0, 1.0, 1.0, 1.0, 1.0, 1.0, 1.0, 1.0, 1.0, 1.0, 1.0,` |
| `_lights` | Object | `<Node3D>` |
| `wind` | Object | `<Node>` |
| `_nosnowfall` | bool | `false` |
| `_sun_elev` | float | `-17.7` |
| `_sun_azim` | float | `-66.3` |
| `_sun_elev_set` | bool | `false` |
| `_sun_azim_set` | bool | `false` |
| `_sun_bias` | float | `0.048` |
| `_sun_nbias` | float | `0.035` |
| `_old_sun_bias` | bool | `false` |
| `_sun_dist` | float | `62.0` |
| `_sun_dist_set` | bool | `false` |
| `terrain_batch` | bool | `false` |
| `_terrain_owed` | Array | `Array[0]` |
| `_sun_shares` | Array | `Array[3]` |
| `_sun_blur_base` | float | `1.10699999332428` |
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
| `_barrel_rate` | float | `150.0` |
| `_barrel_style` | int | `-1` |
| `cam_speed` | float | `1.0` |
| `cam_pitch` | float | `35.264` |
| `_pitch_c` | float | `0.8165` |
| `_pitch_s` | float | `0.5774` |
| `arena` | Object | `<Node3D>` |
| `cover` | Object | `<Node>` |
| `map` | Object | `<Node>` |
| `_field_dirty` | bool | `false` |
| `_geometry_updates` | Array | `Array[0]` |
| `_blast_query` | Object | `<PhysicsRayQueryParameters3D>` |
| `squads` | Array | `Array[3]` |
| `soldiers` | Array | `Array[16]` |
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
| `_frame_ema_ms` | float | `8.37297907601666` |
| `_mass_steps` | int | `0` |
| `_mass_slides` | int | `0` |
| `_ai_drain_pending` | bool | `false` |
| `_ai_drain_queued_us` | int | `74912348` |
| `_ai_last_process_physics_frame` | int | `1734` |
| `_ai_active_population` | int | `16` |
| `vehicles` | Array | `Array[9]` |
| `cfg` | Object | `<RefCounted>` |
| `player_team` | int | `0` |
| `player_force` | int | `0` |
| `menu` | Object | `<null>` |
| `locked` | bool | `true` |
| `tester_menu` | Object | `<null>` |
| `tester_map` | int | `15` |
| `tester_gen` | String | `` |
| `tester_size` | int | `1` |
| `pause_menu` | Object | `<CanvasLayer>` |
| `_menu_backdrop` | bool | `false` |
| `_menu_town_centre` | Vector3 | `(inf, inf, inf)` |
| `_menu_pan_t` | float | `0.0` |
| `_backdrop_team_hulls` | Array | `Array[0]` |
| `_fullbackdrop` | bool | `false` |
| `_pausetest` | String | `` |
| `_no_bare_country` | bool | `false` |
| `_perf_t` | float | `5.28424` |
| `_perf_ticks0` | int | `1576` |
| `_perf_frames0` | int | `2143` |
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
| `supply` | Object | `<Node>` |
| `rts_commander` | Object | `<Node>` |
| `fog` | Object | `<Node3D>` |
| `shroud` | Object | `<Node3D>` |
| `_noshroud` | bool | `false` |
| `roof_view` | Object | `<Node>` |
| `collapse_fx` | Object | `<Node3D>` |
| `_failing` | Array | `Array[0]` |
| `snowfall` | Object | `<Node3D>` |
| `_kept_snowfall` | Object | `<null>` |
| `trench` | Object | `<Node3D>` |
| `raise_owed` | Object | `<RefCounted>` |
| `rats` | nil | `<Node3D>` |
| `tunnels` | Object | `<Node3D>` |
| `view_below` | bool | `false` |
| `helipad` | Object | `<Node3D>` |
| `walls` | Object | `<Node3D>` |
| `_drowning` | Dictionary | `Dict[0]` |
| `_drowned` | int | `0` |
| `_drowned_men` | int | `0` |
| `_no_water` | bool | `false` |
| `_no_water_surface` | bool | `false` |
| `_water_depth_debug` | bool | `false` |
| `pits` | Array | `Array[0]` |
| `towers` | Array | `Array[0]` |
| `bunkers` | Array | `Array[1]` |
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
| `command` | Object | `<Node3D>` |
| `dev_panel` | Object | `<CanvasLayer>` |
| `rts_panel` | Object | `<CanvasLayer>` |
| `expl_panel` | Object | `<CanvasLayer>` |
| `ui_panel` | Object | `<CanvasLayer>` |
| `_explpanel_on` | bool | `false` |
| `_explpanel` | String | `` |
| `match_over` | bool | `false` |
| `winner` | int | `-1` |
| `win_reason` | String | `` |
| `_rts_fielded` | Dictionary | `Dict[2]` |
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
| `_cam_zoom` | float | `36.0` |
| `_zoom_to` | float | `36.0` |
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
| `_danger_t` | float | `0.04166666666667` |
| `_danger_team` | int | `0` |
| `_bins` | Dictionary | `Dict[13]` |
| `quality` | Object | `<RefCounted>` |
| `frame_pacer` | Object | `<Node>` |
| `soldier_px` | float | `45.0` |
| `far_anim_zoom` | float | `0.0` |
| `_gfx_set` | bool | `false` |
| `_round_over_t` | float | `-1.0` |
| `_round_t` | float | `8.33333333333331` |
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
| `_tracer_cap` | int | `96` |
| `_spark_cap` | int | `24` |
| `_puff_cap` | int | `2600` |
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
| `crates` | Array | `Array[2]` |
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
| `_labels` | Array | `Array[16]` |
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
| `_sky_keep` | float | `8.0` |
| `_sky_want` | float | `8.0` |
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
| `_sun_elev` | float | `-17.7` |
| `_sun_azim` | float | `-66.3` |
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
| `_boot_us` | int | `32708666` |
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
| `_sun_shares` | Array | `Array[3]` |
| `_sun_blur_base` | float | `1.10699999332428` |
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
| `_sig_end_us` | int | `76677794` |
| `_gp_start_us` | int | `76677805` |
| `_win_pre_ms` | float | `0.01` |
| `_gp_scope_us` | int | `76677813` |
| `_win_head_ms` | float | `0.009` |
| `_gp_end_us` | int | `76678372` |
| `_win_body_ms` | float | `0.6` |
| `_gp_cuts` | 31 | `[0, 0, 0, 0, 0, 0]` |
| `_win_gp` | 32 | `[]` |
| `_gp_rec` | int | `-1` |
| `_win_gp_rec` | int | `-1` |
| `_idle_top_name` | 21 | `` |
| `_idle_top_us` | int | `0` |
| `_idle_note_us` | int | `76677820` |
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
| `_frame_ms` | 32 | `[8.53400039672852, 8.71399974822998, 8.64799976348877, 7.429` |
| `_frame_i` | int | `23` |
| `_frame_last_us` | int | `0` |
| `_iter_hooked` | bool | `true` |
| `_it_open` | bool | `false` |
| `_it_start_us` | int | `76677782` |
| `_it_ticks` | int | `0` |
| `_last_start_us` | int | `76677782` |
| `_last_ticks` | int | `0` |
| `_last_proc_us` | int | `76677782` |
| `_last_cb_ms` | float | `0.0` |
| `_last_eng_ms` | float | `0.0` |
| `_last_phys_scopes` | Dictionary | `Dict[0]` |
| `_win_ready` | bool | `false` |
| `_win_ms` | float | `8.14` |
| `_win_ticks` | int | `0` |
| `_win_phys_ms` | float | `0.0` |
| `_win_proc_ms` | float | `8.14` |
| `_win_cb_ms` | float | `0.0` |
| `_win_eng_ms` | float | `0.0` |
| `_win_scopes` | Dictionary | `Dict[0]` |
| `_win_pcb_ms` | float | `0.0` |
| `_win_ptail_ms` | float | `0.0` |
| `_win_nodes` | int | `0` |
| `_last_nodes` | int | `0` |
| `_last_proc_scopes` | Dictionary | `Dict[0]` |
| `_danger_owed` | int | `0` |
| `idle_stats` | Dictionary | `Dict[53]` |
| `_idle_frame_had_tick` | bool | `false` |
| `_ticks_without_idle` | int | `0` |
| `_headless_run` | bool | `false` |
| `frame_pose_cost_us` | float | `105.502792751225` |
| `frame_posed_n` | int | `8` |
| `frame_pose_eligible` | int | `8` |
| `_fp_ring2` | float | `inf` |
| `_fp_d2` | 32 | `[154.366622924805, 217.829391479492, 148.568817138672, 29.01` |
| `_fp_sample_k` | int | `2425` |
| `_fp_sample_sync` | int | `35` |
| `idle_wallet` | bool | `true` |
| `_idle_wallet_end` | int | `76685814` |
| `_idle_rota` | int | `0` |
| `_geom_waited` | int | `0` |
| `_drain_first_tick` | int | `-1` |
| `_adapt_scale` | float | `1.0` |
| `_adapt_t` | float | `0.0` |
| `_sim_target_off` | bool | `false` |
| `live_hz` | bool | `true` |
| `_live_hz_t` | int | `25` |
| `sim_time` | float | `8.33333333333331` |
| `heavy_queue` | bool | `true` |
| `grenades` | Array | `Array[0]` |
| `smokes` | Array | `Array[0]` |
| `_smoke_tally` | Dictionary | `Dict[2]` |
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
| `_armour_t` | float | `1.70000000000001` |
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
| `_cbins` | Array | `Array[2]` |
| `_sound_seen` | Dictionary | `Dict[0]` |
| `_sound_prune_t` | float | `7.7` |
| `_intro_t` | float | `-1.0` |
| `_intro_from` | Vector3 | `(0.0, 0.0, 0.0)` |
| `_intro_to` | Vector3 | `(-104.2911, 0.0, -248.0044)` |
| `_intro_zoom_from` | float | `150.0` |
| `_nointro` | bool | `false` |
| `_nofullscreen` | bool | `false` |
| `perf_overlay` | Object | `<CanvasLayer>` |
| `window_keeper` | Object | `<Node>` |
| `_mouse_pos` | Vector2 | `(1338.333, 114.1667)` |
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
| `_t` | float | `0.023819` |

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
| `_first` | int | `76677781` |
| `_ticks` | int | `0` |
| `_end` | int | `76686439` |
| `_pre_frame` | int | `2772` |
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
| `listener_at` | Vector3 | `(-104.2911, 0.0, -248.0044)` |
| `zoom` | float | `36.0` |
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
| `_gen` | 30 | `[1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1,` |
| `_tw` | Array | `Array[64]` |
| `_last` | Dictionary | `Dict[0]` |
| `_t` | float | `20.2844500000003` |
| `_warned` | bool | `false` |
| `_cam_seen` | 12 | `(-104.2911, 0.0, -248.0044, 36.28787)` |
| `_cam_frame` | int | `32` |
| `_gp` | Array | `Array[80]` |
| `_gsrc` | 36 | `[(0.0, 0.0, 0.0), (0.0, 0.0, 0.0), (0.0, 0.0, 0.0), (0.0, 0.` |
| `_gdb` | 32 | `[0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0,` |
| `_gd` | 32 | `[0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0,` |
| `_ggen` | 30 | `[1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1,` |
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
| `_queue` | Array | `Array[1]` |
| `_rests` | Dictionary | `Dict[1]` |
| `_stress` | Dictionary | `Dict[0]` |
| `_centres` | Dictionary | `Dict[0]` |
| `_centres_at` | float | `-inf` |
| `_listen_at` | float | `20.1588690000003` |
| `_listen_net` | int | `1` |
| `_listen` | Array | `Array[1]` |
| `_talker` | nil | `<CharacterBody3D>` |
| `_talker_pos` | Vector3 | `(-102.0044, 0.000893, -236.032)` |
| `_quiet_at` | float | `85.3777468256839` |
| `_free_at` | float | `21.1462319793833` |
| `_said_at` | Dictionary | `Dict[2]` |
| `_rng` | Object | `<RandomNumberGenerator>` |
| `_bleed_budget` | float | `6.0` |
| `_bleed_at` | float | `0.0` |
| `_layer` | Object | `<CanvasLayer>` |
| `chip` | Object | `<Button>` |
| `_ui_at` | float | `20.1925590000003` |
| `_corner_heard` | int | `3866074595325` |
| `sent` | int | `2` |
| `in_air_let_go` | int | `0` |
| `heard_lines` | int | `1` |
| `bled` | int | `0` |
| `last` | String | `daniel ack_move "Right Away"` |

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
| `_clock` | float | `20.2844500000003` |
| `_timeline` | Array | `Array[4]` |
| `busy_until` | float | `20.8918789627684` |
| `_live` | bool | `true` |
| `_style` | int | `1` |
| `_signal` | float | `0.95409995317459` |
| `_open_from` | float | `19.3865130000003` |
| `_open_to` | float | `20.8469810035847` |
| `_rng` | Object | `<RandomNumberGenerator>` |
| `_voice` | Array | `Array[2]` |
| `_voice_i` | int | `0` |
| `_bleed` | Array | `Array[4]` |
| `_wind` | Object | `<AudioStreamPlayer>` |
| `_rumble` | Object | `<AudioStreamPlayer>` |
| `_hiss` | Object | `<AudioStreamPlayer>` |
| `_fx` | Array | `Array[4]` |
| `_fx_i` | int | `0` |
| `_grains` | Dictionary | `Dict[9]` |
| `_last_grain` | Dictionary | `Dict[5]` |
| `_tok` | Dictionary | `Dict[2]` |
| `_tok_n` | int | `4` |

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
| `net` | String | `SQUAD 1` |
| `freq` | String | `41.250` |
| `chosen` | bool | `false` |
| `on_air` | bool | `true` |
| `who` | String | `1  SULLIVAN` |
| `said` | String | `RIGHT AWAY` |
| `_said_at` | float | `75.79` |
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
| `_streams` | Dictionary | `Dict[6]` |
| `_requested` | Dictionary | `Dict[6]` |
| `_warm_done` | String | `snow` |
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
| `_gen` | 30 | `[1, 1, 1, 1]` |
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
| `_t` | float | `20.2844500000003` |
| `_pivot` | Vector3 | `(-104.2911, 0.0, -248.0044)` |
| `_back` | Vector3 | `(0.707107, 0.0, 0.707107)` |
| `_zoom` | float | `36.0` |
| `_listener` | Vector3 | `(-24.74157, 0.0, -168.4549)` |
| `_lback` | float | `112.5` |
| `_style` | int | `3` |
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
| `_t` | float | `20.2844500000003` |
| `_pause_gen` | int | `4` |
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
| `pick` | int | `0` |
| `want` | float | `0.0` |
| `amp` | float | `0.0` |
| `live` | bool | `true` |
| `_player` | Object | `<AudioStreamPlayer>` |
| `_resume` | float | `204.579498291016` |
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
| `live` | bool | `true` |
| `below` | bool | `false` |
| `want_frac` | float | `0.48659228058875` |
| `now_frac` | float | `0.48659228058875` |
| `swell` | float | `1.0` |
| `_players` | Array | `Array[2]` |
| `_streams` | Array | `Array[2]` |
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
| `amount` | float | `0.0` |
| `taps` | int | `32` |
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
| `taps` | int | `16` |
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
| `stamped` | int | `8` |
| `cost_us` | int | `37` |
| `walk_us` | int | `20` |
| `paint_us` | int | `14` |
| `upload_us` | int | `2` |
| `_img` | Object | `<Image>` |
| `_tex` | Object | `<ImageTexture>` |
| `_size` | 6 | `(400, 225)` |
| `_on` | bool | `true` |
| `_core` | 30 | `[220, 149, 224, 157, 251, 146, 255, 157, 155, 139, 159, 150,` |
| `_ring` | 30 | `[219, 147, 226, 159, 249, 145, 257, 159, 153, 138, 161, 152,` |
| `_depth` | 32 | `[-10.0577430725098, -10.3652667999268, -8.76709938049316, -4` |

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
| `asked` | int | `9072` |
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
| `ui_on` | bool | `true` |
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
| `_t` | float | `8.48212433333332` |
| `_refresh_t` | float | `0.023819` |
| `_flash` | float | `0.0` |
| `_held_was` | int | `0` |
| `_above_was` | float | `62.0` |
| `_title` | String | `VILLAGE UNHELD` |
| `_sub` | String | `HOLD ITS SQUARE 60s TO TAKE IT` |
| `_accent` | Color | `(0.91, 0.78, 0.52, 1.0)` |
| `_filled` | bool | `false` |
| `_big` | String | `+30%` |
| `_big_sub` | String | `IF HELD` |
| `_event` | String | `` |
| `_event_col` | Color | `(0.91, 0.78, 0.52, 1.0)` |
| `_right` | String | `+30%` |
| `_right_col` | Color | `(0.77, 0.79, 0.81, 1.0)` |
| `_pill` | Object | `<StyleBoxFlat>` |
| `_clock` | String | `0:08` |
| `_clock_s` | int | `8` |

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
| `target` | String | `rts` |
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
| `_tally_frame` | int | `2768` |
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
| `_t` | float | `0.023819` |
| `_armed` | bool | `false` |
| `_full` | bool | `false` |
| `_hush` | bool | `false` |
| `_was_full` | bool | `false` |
| `_top` | float | `44.0` |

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
| `_gate_t` | int | `33841` |
| `_gate_since` | int | `32718` |
| `_gate_size` | 6 | `(1920, 1080)` |
| `_gate_why` | String | `fullscreen` |
| `wanted` | bool | `true` |
| `chosen` | bool | `true` |
| `puts` | int | `0` |
| `gave_up` | bool | `false` |
| `_watch` | bool | `true` |
| `_settled` | int | `51` |
| `_looks` | int | `51` |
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
| `started_us` | int | `34111470` |
| `_p` | Object | `<AudioStreamPlayer>` |
| `_amp` | float | `0.0` |
| `_want` | float | `0.0` |
| `_fade` | float | `1.4` |
| `_warned` | Dictionary | `Dict[0]` |
| `_held_since` | int | `0` |
| `_between` | bool | `false` |
| `_run` | int | `1` |
| `_w` | Object | `<AudioStreamPlayer>` |
| `_wamp` | float | `0.0` |
| `_wwant` | float | `0.0` |
| `_wfade` | float | `1.4` |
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

### /root/Main/Arena
class `Node3D` · script `res://scripts/world/arena.gd`  
73 properties · 157 methods · signals: none

<details><summary>properties</summary>

| property | type | value at dump |
|---|---|---|
| `boxes` | Array | `Array[2899]` |
| `shape_changes` | int | `144` |
| `style` | int | `3` |
| `skin` | Object | `<Node3D>` |
| `plan` | Object | `<RefCounted>` |
| `field` | Object | `<RefCounted>` |
| `city_streets` | Object | `<null>` |
| `tracks` | Object | `<RefCounted>` |
| `craters` | Object | `<RefCounted>` |
| `settle` | Object | `<RefCounted>` |
| `blood` | Object | `<RefCounted>` |
| `way` | Object | `<RefCounted>` |
| `cleared` | Array | `Array[0]` |
| `props` | Object | `<Node3D>` |
| `city_props` | Object | `<Node3D>` |
| `is_city` | bool | `false` |
| `water` | Object | `<null>` |
| `bridges` | Array | `Array[0]` |
| `is_rivers` | bool | `false` |
| `parks` | Array | `Array[0]` |
| `growth` | Object | `<Node3D>` |
| `grass_skirt` | Object | `<null>` |
| `wall_foot` | Object | `<null>` |
| `far` | Object | `<Node3D>` |
| `yards` | int | `0` |
| `bare_country` | bool | `false` |
| `edge_spawns` | bool | `true` |
| `half` | float | `300.0` |
| `town_half` | float | `300.0` |
| `spawns` | Array | `Array[2]` |
| `flags` | Array | `Array[3]` |
| `buildings` | Array | `Array[29]` |
| `frames` | Array | `Array[29]` |
| `upper_slots` | Array | `Array[96]` |
| `blocks` | Array | `Array[1]` |
| `halls` | Array | `Array[0]` |
| `ind_yards` | Array | `Array[0]` |
| `_no_build` | Array | `Array[209]` |
| `_deck_rects` | Array | `Array[1]` |
| `_floor_shapes` | Dictionary | `Dict[21]` |
| `_floor_body_id` | int | `2862612496723` |
| `_rng` | Object | `<RandomNumberGenerator>` |
| `_fixed_scope` | bool | `false` |
| `_phase` | Vector3 | `(2.370751, 0.621957, 3.987855)` |
| `_density_scale` | float | `0.44` |
| `_density_clump` | float | `0.0` |
| `_mat_wall` | Object | `<StandardMaterial3D>` |
| `_mat_wall2` | Object | `<StandardMaterial3D>` |
| `_mat_pillar` | Object | `<StandardMaterial3D>` |
| `_mat_low` | Object | `<StandardMaterial3D>` |
| `wanted_bridges` | Array | `Array[0]` |
| `is_farmland` | bool | `true` |
| `is_village` | bool | `true` |
| `village` | Object | `<Node3D>` |
| `is_villages` | bool | `false` |
| `desert` | Object | `<null>` |
| `desert_tops` | Array | `Array[0]` |
| `field_keep` | Array | `Array[0]` |
| `grass_blades` | nil | `<Node3D>` |
| `terraces` | Object | `<null>` |
| `next_house_look` | Dictionary | `Dict[0]` |
| `runs` | Object | `<Node3D>` |
| `block_top` | float | `12.95` |
| `lifted` | Dictionary | `Dict[4]` |
| `build_ms` | Dictionary | `Dict[24]` |
| `_bt_us` | int | `57957146` |
| `_bt_waited` | int | `292136` |
| `_deck_mat` | Object | `<ShaderMaterial>` |
| `_bank_mat` | Object | `<null>` |
| `_lip_mat` | Object | `<null>` |
| `_prof_ok` | int | `1` |
| `_box_cells` | Dictionary | `Dict[595]` |
| `_box_index_n` | int | `2899` |

</details>

<details><summary>methods</summary>

- `build(map_seed, scale_m, teams, flag_count, map_style, density, building_rate, clump, urban, town_m, rivers, farmland, village, villages)`
- `_dry_site(centre, radius)`
- `_site_bridges(map_seed)`
- `_site_wanted(want, map_seed)`
- `_is_fork(site)`
- `_is_fork_at(p)`
- `_raise_bridge(site, map_seed, on_main, taken, kind)`
- `_crossing_worth(site)`
- `_opposite_banks(a, b)`
- `_river_roads_sliced()`
- `_river_roads()`
- `_road_dry(a, b, keep)`
- `_join_bridges(_dry)`
- `_join_keep(a, b)`
- `_road_dry_between(a, b, keep, from, to)`
- `_lay_land_road(a, b, keep, id)`
- `_nearest_dry_on(p, a, b, land)`
- `_closest_on(p, a, b)`
- `_place_spawns(teams)`
- `_dry_spawn(a, r)`
- `_place_flags(count)`
- `_place_town_flags(count)`
- `_dry_near(p)`
- `_blocked(p, pad)`
- `_building_fits(c, s, on_flag)`
- `_build_towns(rate, map_seed)`
- `_waysides()`
- `_plot_building(p, inner, seed_v, church)`
- `_front_face(front)`
- `_build_village(map_seed)`
- `_build_desert_villages(map_seed)`
- `_adopt_terraces()`
- `lift_mark()`
- `lift_since(mark, dy, nodes)`
- `_mud_stones()`
- `_base_y(n, dy, depth)`
- `_plastered(g)`
- `spawn_building(c, s, seed_v, front, storeys, church)`
- `raise_block(r, storeys, seed_v, yard_lo, wreck, mall)`
- `raise_hall(h)`
- `building_fits(c, s, on_flag)`
- `fit_refusal(c, s)`
- `front_face(front)`
- `_spawn_building(c, s, seed_v, front, storeys, church, farm, barn)`
- `_park(p)`
- `_park_feature(c, within)`
- `_wall_runs(run, decay)`
- `_yard(p)`
- `ground_free(r, pad, on_road)`
- `_is_park(r)`
- `bank_free(r, pad)`
- `reserve(r)`
- `_clear_for_ruin(r)`
- `building_at(p, pad)`
- `_make_interior()`
- `in_town(p)`
- `dress_ok(p)`
- `release_piece(mi)`
- `release_pieces()`
- `_notification(what)`
- `_bt(phase)`
- `_cut(part)`
- `_is_open_country(p)`
- `_keep_loose_cover(candidate, p)`
- `_open_cut(p)`
- `_loose_keep(p)`
- `_density(p)`
- `_country_rate(p)`
- `_sprawl_thin(p)`
- `_draw_structure(c)`
- `_compound(c, rot)`
- `_l_wall(c, rot)`
- `_long_wall(c, rot)`
- `_bunker(c, rot)`
- `_crate_cluster(c)`
- `_split_wall(c, rot)`
- `_wall_along(c, t, len, h, mat)`
- `_make_perimeter()`
- `_retire_edge()`
- `open_perimeter(at, width)`
- `clear_way(pts, width, skip, owe)`
- `_owned_nodes()`
- `_pay_way(job)`
- `_pay_way_dress(job)`
- `_dress_slice(job)`
- `_pay_way_cull(job)`
- `_boxes_along(pts, reach)`
- `_free_dressing(pts, reach, skip, owned)`
- `_cull_planting()`
- `_cull_planting_along(segs)`
- `_recull_planting_within(region)`
- `_planting_ready()`
- `_planting_ring()`
- `_grow_rect(r, at, pad)`
- `_near_polyline(p, pts, reach)`
- `_footprint_gap(b, pts)`
- `perimeter_clear(at, width)`
- `_make_materials()`
- `_concrete(c)`
- `_make_floor()`
- `ground_material()`
- `_planting_keep(rects, segs)`
- `_pb()`
- `_pe(key, t0)`
- `set_deck(rects, region, net)`
- `settle_ground(structure_boxes, weight, dirt)`
- `deck_materials()`
- `bind_deck_fields(m)`
- `_make_plinth()`
- `_floor_material()`
- `_add_box(base_center, size, mat, opts)`
- `box_aabb(b)`
- `index_now()`
- `solids_near(at, radius, min_h)`
- `_near_boxes(at, radius, n)`
- `box_indices_in(r)`
- `_index_boxes(from, to)`
- `damage_sphere(at, radius, power, ramming, min_breach_width)`
- `_plain_edges(b)`
- `collapse_building(b, frame, rng, rubble_mat, region)`
- `_rubble_pile(b, frame, rng, mat, region)`
- `_run_rect(long_x, a, bb, c, thick)`
- `_resize_box(b, long_x, a, bb)`
- `_clone_box(src, long_x, a, bb)`
- `_reshape(b)`
- `_reshape_skins(b)`
- `_kill_box(b)`
- `_on_a_bridge(p)`
- `blocked_by_fixed(a, b, half_w, allow_buildings)`
- `_blocked_by_fixed_old(a, b, half_w, allow_buildings, lo, hi)`
- `_doze_candidates(a, b, reach)`
- `_old_doze()`
- `boxes_crossed(a, b, half_w, cap)`
- `line_crosses_building(a, b, half_w)`
- `vault_crossing(from, to, half_w, max_depth, standoff)`
- `_seg_rect_span(p, q, lo, hi)`
- `_seg_hits_rect(p, q, lo, hi)`
- `remove_box(id)`
- `unit_box()`
- `box_mesh_instance(size, centre, basis)`
- `is_box_mesh(mi)`
- `box_mesh_size(mi)`
- `set_box_mesh_size(mi, size)`
- `add_box(base_center, size, mat, opts)`
- `add_prop(centre, size, mat, basis)`
- `attach_skin(id, mi, off, past)`
- `add_collider(centre, size, basis)`
- `add_roof_body(xform, size, shape)`
- `add_decor(centre, size, mat, basis, _shared)`
- `add_mesh(mesh, xform)`
- `stone_material()`
- `plan_summary()`
- `wall_material(variant)`
- `_lay_rocks(sites)`
- `_rock_mat()`
- `_site_rock_mat()`
- `_lay_point_sites(ps, map_seed)`

</details>

### /root/Main/Arena/Skin
class `Node3D` · script `res://scripts/world/ground_style.gd`  
67 properties · 89 methods · signals: none

<details><summary>properties</summary>

| property | type | value at dump |
|---|---|---|
| `_pre_east` | Dictionary | `Dict[15]` |
| `style` | int | `3` |
| `block_mesh` | Object | `<ArrayMesh>` |
| `mat_stone` | Object | `<ShaderMaterial>` |
| `mat_core` | Object | `<ShaderMaterial>` |
| `urban` | bool | `false` |
| `farm` | bool | `true` |
| `villages` | bool | `false` |
| `desert_map` | bool | `false` |
| `mat_ground` | Object | `<ShaderMaterial>` |
| `mat_sand` | Object | `<ShaderMaterial>` |
| `mat_skirt` | Object | `<null>` |
| `mat_bank` | Object | `<ShaderMaterial>` |
| `mat_shrub` | Object | `<StandardMaterial3D>` |
| `mat_stones` | Object | `<StandardMaterial3D>` |
| `stones_built` | int | `0` |
| `_stone_mmis` | Dictionary | `Dict[0]` |
| `_stone_grid` | int | `1` |
| `_shrubs` | Array | `Array[36]` |
| `_shrub_all` | Array | `Array[36]` |
| `_shrub_kept` | Array | `Array[36]` |
| `_shrub_cells` | Array | `Array[36]` |
| `_shrub_dirty` | Dictionary | `Dict[0]` |
| `_shrubs_culled` | bool | `true` |
| `_mat_plinth` | Object | `<ShaderMaterial>` |
| `destruction` | Object | `<RefCounted>` |
| `way` | Object | `<RefCounted>` |
| `blocks_built` | int | `0` |
| `_rng` | Object | `<RandomNumberGenerator>` |
| `_half` | float | `300.0` |
| `_chunks` | int | `24` |
| `_block_buf` | Array | `Array[576]` |
| `wall_stones` | Array | `Array[0]` |
| `field_keep` | Array | `Array[0]` |
| `_wall_stone_buf` | Array | `Array[576]` |
| `_wall_heart_buf` | Array | `Array[576]` |
| `wall_stones_built` | int | `0` |
| `_stone_nodes` | Array | `Array[0]` |
| `_stones_far` | bool | `false` |
| `_cur_base` | float | `0.0` |
| `_cur_indoor` | bool | `false` |
| `_rubble_buf` | Array | `Array[576]` |
| `_drift_buf` | Array | `Array[576]` |
| `_block_len` | float | `1.07136850419914` |
| `_course_h` | float | `0.52322647879493` |
| `_keep_clear` | Array | `Array[1]` |
| `_round` | bool | `true` |
| `_round_h` | float | `0.28` |
| `_round_w` | float | `0.9` |
| `_round_lee` | float | `0.3` |
| `_round_swell` | float | `0.55` |
| `_df` | Array | `Array[891]` |
| `_dg_rects` | Array | `Array[1110]` |
| `_dg_cells` | Dictionary | `Dict[1940]` |
| `_dg_keep_from` | int | `1078` |
| `round_runs` | int | `208` |
| `round_corners` | int | `250` |
| `round_tris` | int | `28456` |
| `_round_index` | Array | `Array[208]` |
| `_round_vc` | 30 | `[0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,` |
| `_round_hidden` | Array | `Array[0]` |
| `_round_orig` | Dictionary | `Dict[0]` |
| `dry` | 25 | `null::null` |
| `tufts_built` | int | `5142` |
| `road` | Object | `<RefCounted>` |
| `_tuft_grid` | int | `6` |
| `east_paths_laid` | int | `154` |

</details>

<details><summary>methods</summary>

- `_pal()`
- `set_far_stones(far)`
- `build(boxes, half, map_seed)`
- `_pick_module(boxes)`
- `_dress(b, cores, drift)`
- `_course_heights(courses, total)`
- `_lay_ring(c, s, face, course, y0, ch)`
- `_lay_cap(c, s, y0, ch, high)`
- `_split_run(run, phase)`
- `_settled(dir, up, nrm, size, axis)`
- `_fallen(c, s, high, indoors)`
- `_scatter_chunk(pos, lay)`
- `_bank_sand(c, s, st, dry)`
- `_drift_lump(a, b, nrm, h, w, k)`
- `_round_setup(boxes)`
- `_dg_add(r)`
- `_dg_hit(p, keep)`
- `_df_face(side, c, s)`
- `_df_less(p, q)`
- `_df_from_less(p, q)`
- `_round_drift_build(drift, sliced)`
- `drift_hide(r, on)`
- `_round_reupload(ck)`
- `_run_end(r, e)`
- `_run_n(r)`
- `_run_out(r, e)`
- `_run_end_kind(runs, ends, ri, e)`
- `_drift_h(at, lee, cap)`
- `_drift_wave(at)`
- `_drift_lee(out)`
- `_drift_taper(t, a, b, la, lb)`
- `_run_strip(st, r, k0, k1)`
- `_run_fan(st, r, e)`
- `_drift_section(at, out, al, h, w, dh, ft)`
- `_drift_band(st, p, q)`
- `_drift_tri(st, a, na, b, nb, c, nc)`
- `_dry(p)`
- `_scatter_shrubs(boxes)`
- `_scatter_stones(boxes)`
- `stones_off(r)`
- `_scatter_chunk_at(p, g)`
- `_make_stone_mesh()`
- `_stamp_boxes(boxes)`
- `_tuft_chunk_of(p)`
- `cull_shrubs(keep)`
- `cull_shrubs_within(area, reject)`
- `recull_shrubs_within(area, keep)`
- `_mask_within(area, keep, restore)`
- `cull_shrubs_flush()`
- `shrubs_culled()`
- `_write_shrubs(i)`
- `_index_shrubs()`
- `plinth_material()`
- `make_ground(parent, half, decal_layer)`
- `_make_block_mesh()`
- `_make_shrub_mesh()`
- `_add_core(st, centre, size)`
- `_quad(st, a, b, c, d, outward)`
- `_push_block(pos, basis, size, cap)`
- `_push(bufs, pos, basis, col, custom)`
- `_chunk_aabb(i)`
- `_chunk_of(p)`
- `_append(buf, pos, b, col, custom)`
- `_stone_tint(scale)`
- `_custom(dust, bleach)`
- `_flush_multimesh(bufs, mesh, name, mat, shadows)`
- `_flush_surface(st, name, mat)`
- `_load_textures()`
- `_my_tex()`
- `_my_manifest()`
- `textures_ready()`
- `summary()`
- `_make_materials()`
- `_bind_canopy(mat, man)`
- `_bind_rank(map_seed, half)`
- `has_canopy()`
- `has_grass_skirt()`
- `_east()`
- `_east_apply(mat)`
- `_east_shader()`
- `_east_towns(vp)`
- `_east_paths(half)`
- `_east_walk(segs, a, b, rects)`
- `_east_crosses(r, p, q)`
- `_foot_shader()`
- `_skirt_shader()`
- `far_material()`
- `_bind(mat, keys)`
- `_uniforms(mat, vals)`

</details>

### /root/Main/Arena/Skin/Drift202
class `MeshInstance3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Arena/Skin/Drift203
class `MeshInstance3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Arena/Skin/Drift206
class `MeshInstance3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Arena/Skin/Drift207
class `MeshInstance3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Arena/Skin/Drift224
class `MeshInstance3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Arena/Skin/Drift225
class `MeshInstance3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Arena/Skin/Drift226
class `MeshInstance3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Arena/Skin/Drift231
class `MeshInstance3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Arena/Skin/Drift248
class `MeshInstance3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Arena/Skin/Drift249
class `MeshInstance3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Arena/Skin/Drift250
class `MeshInstance3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Arena/Skin/Drift251
class `MeshInstance3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Arena/Skin/Drift253
class `MeshInstance3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Arena/Skin/Drift254
class `MeshInstance3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Arena/Skin/Drift272
class `MeshInstance3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Arena/Skin/Drift273
class `MeshInstance3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Arena/Skin/Drift274
class `MeshInstance3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Arena/Skin/Drift275
class `MeshInstance3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Arena/Skin/Drift276
class `MeshInstance3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Arena/Skin/Drift277
class `MeshInstance3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Arena/Skin/Drift278
class `MeshInstance3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Arena/Skin/Drift296
class `MeshInstance3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Arena/Skin/Drift297
class `MeshInstance3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Arena/Skin/Drift298
class `MeshInstance3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Arena/Skin/Drift299
class `MeshInstance3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Arena/Skin/Drift300
class `MeshInstance3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Arena/Skin/Drift301
class `MeshInstance3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Arena/Skin/Drift302
class `MeshInstance3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Arena/Skin/Drift320
class `MeshInstance3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Arena/Skin/Drift321
class `MeshInstance3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Arena/Skin/Drift322
class `MeshInstance3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Arena/Skin/Drift323
class `MeshInstance3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Arena/Skin/Drift324
class `MeshInstance3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Arena/Skin/Drift325
class `MeshInstance3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Arena/Skin/Drift346
class `MeshInstance3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Arena/Skin/Drift347
class `MeshInstance3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Arena/Skin/Drift348
class `MeshInstance3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Arena/Skin/Drift371
class `MeshInstance3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Arena/Skin/Tufts0
class `MultiMeshInstance3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Arena/Skin/Tufts1
class `MultiMeshInstance3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Arena/Skin/Tufts2
class `MultiMeshInstance3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Arena/Skin/Tufts3
class `MultiMeshInstance3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Arena/Skin/Tufts4
class `MultiMeshInstance3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Arena/Skin/Tufts5
class `MultiMeshInstance3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Arena/Skin/Tufts6
class `MultiMeshInstance3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Arena/Skin/Tufts7
class `MultiMeshInstance3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Arena/Skin/Tufts8
class `MultiMeshInstance3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Arena/Skin/Tufts9
class `MultiMeshInstance3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Arena/Skin/Tufts10
class `MultiMeshInstance3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Arena/Skin/Tufts11
class `MultiMeshInstance3D` · script `-`  
0 properties · 0 methods · signals: none

### None
class `None` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Arena/TrenchRuns
class `Node3D` · script `res://scripts/world/trench_runs.gd`  
99 properties · 211 methods · signals: none

<details><summary>properties</summary>

| property | type | value at dump |
|---|---|---|
| `half` | float | `300.0` |
| `nt` | int | `19` |
| `works` | Object | `<RefCounted>` |
| `loops` | Array | `Array[12]` |
| `build_ms` | 32 | `[45.060001373291, 7.23400020599365, 84.8970031738281, 194.57` |
| `verts` | int | `123204` |
| `_f` | Dictionary | `Dict[18]` |
| `_near` | Dictionary | `Dict[18]` |
| `_pieces` | Array | `Array[261]` |
| `_tile_pieces` | Dictionary | `Dict[18]` |
| `_f2` | Dictionary | `Dict[0]` |
| `_near2` | Dictionary | `Dict[0]` |
| `_raw` | Array | `Array[12]` |
| `_raw_closed` | 29 | `[0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 1]` |
| `_loop_closed` | 29 | `[0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 1]` |
| `_chunk_st` | Dictionary | `Dict[9]` |
| `_chunk_sites` | Dictionary | `Dict[9]` |
| `_chunk_steps` | Dictionary | `Dict[9]` |
| `_chunk_raw` | Dictionary | `Dict[9]` |
| `_chunk_nodes` | Dictionary | `Dict[9]` |
| `_chunk_verts` | Dictionary | `Dict[9]` |
| `_run_boxes` | Array | `Array[29]` |
| `_extra` | Dictionary | `Dict[0]` |
| `_synth` | Array | `Array[0]` |
| `_last_mat` | Object | `<ShaderMaterial>` |
| `_last_rects` | Array | `Array[0]` |
| `_bufs` | Dictionary | `Dict[0]` |
| `_holes` | Array | `Array[9]` |
| `_deck_meshes` | Array | `Array[18]` |
| `_seed` | int | `426525` |
| `_style` | int | `3` |
| `_sunlit` | float | `0.6` |
| `_mat` | Object | `<ShaderMaterial>` |
| `_sec_fillet` | float | `0.16` |
| `_sec_batter` | float | `0.055` |
| `_sec_drop` | float | `0.09` |
| `_sec_mid` | float | `0.5` |
| `_sec_sod` | float | `0.0` |
| `_st_indexed` | bool | `true` |
| `_blent` | Dictionary | `Dict[12]` |
| `_ft` | Dictionary | `Dict[12]` |
| `_ft_mark` | Dictionary | `Dict[12]` |
| `works_dressed_to` | int | `29` |
| `_far_now` | bool | `false` |
| `_far_meshes` | Array | `Array[16]` |
| `_deck_tiles` | Dictionary | `Dict[18]` |
| `cuts` | Array | `Array[0]` |
| `water` | Array | `Array[0]` |
| `_picture_owed` | Dictionary | `Dict[0]` |
| `_pic_ok` | int | `1` |
| `_walls_k` | Dictionary | `Dict[16]` |
| `_prof_ok` | int | `1` |
| `_prof_game` | Object | `<Node3D>` |
| `_bare_frame` | int | `1704` |
| `_bare_n` | int | `4` |
| `_dug` | Dictionary | `Dict[128]` |
| `_dead` | 36 | `[(16.0, 0.0, -236.0), (17.0, 0.0, -236.0), (18.0, 0.0, -236.` |
| `_st_pos` | 35 | `[(18.40472, -236.0), (18.65268, -235.5), (18.90064, -235.0),` |
| `_st_nrm` | 35 | `[(0.907903, -0.41918), (0.895884, -0.444289), (0.977498, -0.` |
| `_st_run` | 30 | `[2, 2, 2, 2, 2, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1,` |
| `_st_loop` | 30 | `[0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 1, 1, 1, 1, 1,` |
| `_st_prof` | 32 | `[0.03341905400157, 0.0, 0.30000001192093, 0.0, 0.31000000238` |
| `_st_board` | 29 | `[0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,` |
| `_st_grid` | Dictionary | `Dict[395]` |
| `_dead_by_tile` | Dictionary | `Dict[18]` |
| `_bend_geo` | Dictionary | `Dict[18]` |
| `_chunk_ver` | Dictionary | `Dict[9]` |
| `bend_found` | int | `64` |
| `bend_proved` | int | `35` |
| `bend_laid` | int | `35` |
| `bend_fail` | Dictionary | `Dict[3]` |
| `_dead_cells` | 30 | `[17052, 17053, 17054, 17453, 17454, 17455, 17854, 17855, 178` |
| `_dead_cells_for` | int | `401` |
| `_dead_cells_n` | int | `549` |
| `_dug_tex` | Object | `<ImageTexture>` |
| `_dug_mats` | Array | `Array[3]` |
| `_dug_bytes` | 29 | `[255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255,` |
| `_dug_px` | int | `600` |
| `_bufs_floor` | Dictionary | `Dict[0]` |
| `_bufs_detail` | Dictionary | `Dict[0]` |
| `_bags_detail` | Dictionary | `Dict[0]` |
| `_gen_ck` | 6 | `(2, 5)` |
| `_bufs_lip` | Dictionary | `Dict[0]` |
| `_lip_meshes` | Array | `Array[8]` |
| `_detail_nodes` | Array | `Array[33]` |
| `_detail_on` | bool | `true` |
| `verts_floor` | int | `14784` |
| `verts_detail` | int | `61092` |
| `bar` | Object | `<RefCounted>` |
| `_gp` | 35 | `[(-4.377416, -206.2082), (-3.193411, -206.9368), (-2.009406,` |
| `_gadj` | Array | `Array[409]` |
| `_gsys` | 30 | `[0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,` |
| `_ggrid` | Dictionary | `Dict[110]` |
| `_grun` | 30 | `[0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,` |
| `graph_ms` | float | `0.707` |
| `_g_ok` | bool | `true` |
| `_g_mx` | Object | `<Mutex>` |
| `roofs` | Array | `Array[1]` |
| `planks` | Object | `<null>` |

</details>

<details><summary>methods</summary>

- `winterise(mat, style_v)`
- `build(w, map_half, map_seed, style_v)`
- `_section_style()`
- `_gen_chunk(ck)`
- `_run_bounds()`
- `facing_run(p)`
- `_front_n()`
- `_ensure_synth()`
- `_run(ri)`
- `_chunk_of(p)`
- `set_extra(boxes)`
- `_same_box(a, b)`
- `painted_from()`
- `is_painted(ri)`
- `add_run(r)`
- `_box_of(pts)`
- `add_pieces(ri, pts)`
- `_file_piece(rec)`
- `remove_run(ri)`
- `cut(r)`
- `ridge_point(p, reach)`
- `_update_rect(r)`
- `_update_rect_inner(r, _us)`
- `_chunk_rect(ck)`
- `summary()`
- `_rasterise()`
- `_stamp_piece(rec, only)`
- `_piece_rect(rec)`
- `_tiles_only(lo, hi, only)`
- `_blend_pairs(only)`
- `_top_field(only)`
- `_face_dist(k, f, gx0, gz0, i, j, off)`
- `_node_f(gx, gz, k, f)`
- `_seg_d2(p, a, b)`
- `top_sdf(x, z)`
- `_tile_of(p)`
- `_roughen(only)`
- `_wob_table(period, cells, weights, sd)`
- `_tiles_over(lo, hi)`
- `_stamp_segment(a, b, hw, ri, only)`
- `_stamp_disc(c, r, ri, only)`
- `_stamp_box(pts, ri, only)`
- `_centroid(pts)`
- `sdf(x, z)`
- `contains(p)`
- `floor_y(p)`
- `tile_d(p, r)`
- `near(p, r)`
- `normal_at(x, z)`
- `run_at(p)`
- `_trace_chunk(ck)`
- `_trace_tile(k, nxt, pos)`
- `_cell(gx, gz, v0, v1, v2, v3, m, nxt, pos)`
- `_edge_key(gx, gz, e)`
- `_edge_point(x0, z0, e, v0, v1, v2, v3)`
- `_simplify(pts)`
- `_resample(pts, step)`
- `_simplify_open(pts)`
- `_resample_open(pts, step)`
- `_sweep(pts, closed, loop_i, ck)`
- `_dressed(ri, pf)`
- `_dress(s0, s1, sites)`
- `_own_timber(ri)`
- `_log_patch(p, share)`
- `_log_panel(a2, b2, na2, nb2, on_step, plumb, works)`
- `_under_base(p)`
- `_foot_bags(p2, n2)`
- `_bag(ck, xf, shape)`
- `_shape(h)`
- `_slump(along, into, h)`
- `_lip_stack(a2, b2, A, B, t, into, share)`
- `_foot_stack(p2, n2)`
- `_log(buf, p0, p1, r, col)`
- `_sack(buf, c, yaw, h)`
- `section(s, board)`
- `_revet_kind(s)`
- `_revet_colour(k)`
- `_sweep_detail(pts, closed, nrm, seg_n, board, rows, fnrm, scar, fillet_c, foot_c, wall_c, kind, buf, lip)`
- `_boarded(s, m, ri)`
- `_room(s, m, full, top)`
- `_lip_flat(lip, a4, b4, b5, a5)`
- `_meet(s, m)`
- `_floors(ck)`
- `_post_floor(style_v)`
- `_post_pits(ck)`
- `_in_pits(pits, p)`
- `_duckboards(ck)`
- `_buf_at(ck)`
- `_vnoise(x, z, sd)`
- `_hp(p, sd)`
- `_buf(p)`
- `_commit()`
- `_commit_chunk(ck)`
- `_chunk_mesh(b, nm, shadows)`
- `_lip_mesh(b, nm)`
- `_nv(mi)`
- `_count_verts()`
- `use_material(m)`
- `skip_to(m)`
- `_far_arg(key, d)`
- `_iota_to(n)`
- `_own_list(n)`
- `_flat_plain(a4, b4, b5, a5)`
- `_off2(p, a, b)`
- `_far_piece(pts, rows, nrm, seg_n, fv, fl, fok, fkd, buf, lip)`
- `_far_ok(pts, rows, n, i, k, fok, kd)`
- `_far_lay(rows, nrm, seg_n, n, i, k, fv, fl, fok, plumb, buf, lip)`
- `_far_quad(out, a0, a1, b0, b1, toward)`
- `_far_prove(v, a0, a1, b0, b1, pa0, pa1, pb0, pb1)`
- `_far_list(b)`
- `_far_keep(mi)`
- `_far_span(span)`
- `_region(k, iso, sgn, y, top)`
- `_whole_in(whole_at, i0, j0, s)`
- `_whole_squares(out, whole_at, gx0, gz0, i0, j0, s, y)`
- `_cell_poly(out, x0, z0, g0, g1, g2, g3, y, mid)`
- `_cross_pt(pa, ga, pb, gb)`
- `_cell_mid(out, x0, z0, g0, g1, g2, g3, gm, y)`
- `lay_deck(mat, rects)`
- `_file_walls()`
- `_file_walls_chunk(ck)`
- `_file_wall_piece(li)`
- `_pb()`
- `_game_node()`
- `_pe(key, t0)`
- `_lay_tile(k, mat, clip, whole, sig)`
- `_bare_now(old_mi)`
- `_lay_picture(k, mat, clip, whole)`
- `_picture_ok()`
- `picture_owed()`
- `pay_picture(all, until_us)`
- `_next_owed(eye)`
- `_eye_ground()`
- `flush_picture()`
- `_inside_rects(tris, rects)`
- `_clip_half(poly, axis, v, keep_less)`
- `_top_tangent()`
- `_hole_rects()`
- `minus_tiles(rects)`
- `_minus_rects(rects, cut_by)`
- `owns(x, z)`
- `_h(a, b)`
- `_wood(base, h)`
- `_index_dug()`
- `_index_dug_tile(k)`
- `_gather_dead()`
- `_index_stations()`
- `_reindex_chunks(old_st)`
- `_station_near(p)`
- `near_dug(p, r)`
- `bank_y(p)`
- `lip_height(at, out)`
- `crossing(from, to, inside_now, probe)`
- `open_way_in(from, toward)`
- `wall_side(p, facing, side, reach, wc)`
- `make_slots()`
- `_bend_slots(out)`
- `_bends_of(r)`
- `_along(pts, s, d)`
- `_prove_bend(g)`
- `_bend_no(why)`
- `_all_channel(a, b)`
- `stamp_defilade(map)`
- `apply_to(mat)`
- `_bake_dug()`
- `_bake_dug_tile(k)`
- `_site_slots(s0, s1)`
- `_arc_to_end(s0, s1)`
- `_fire_steps(sites, ck)`
- `_posts(s0, s1, sites, ck)`
- `_litter(s0, s1, sites, ck)`
- `_litter_more(q, s, m3, al, basis, foot, h2, h3, buf)`
- `_pit_bags(s0, s1, ck)`
- `_dugout_roofs(ck)`
- `_floor(p)`
- `_detail(p)`
- `_layer(bufs, p)`
- `_layer_at(bufs, ck)`
- `set_view_span(span)`
- `graph_ready()`
- `warm(g)`
- `_build_graph()`
- `_gjoin(id)`
- `_gnode(p, key_of, ri)`
- `_glink(a, b)`
- `_gnearest(p, reach, visible)`
- `_gnearest_in(p, reach, visible)`
- `route(from, to, team)`
- `system_at(p)`
- `nodes_near(p, r)`
- `under_roof(feet, burst)`
- `gate(sys, inside, outside)`
- `_gate_once(sys, inside, outside, shut)`
- `_astar(s, t, bl)`
- `_straighten(pts)`
- `_lane(pts)`
- `_ease(p)`
- `_turn_at(a, b, c)`
- `_despike(pts)`
- `_unfold(lane, pts, dirs)`
- `line_dips(a, b)`
- `_clear(a, b, margin)`
- `_wall_dist(p, dirv)`
- `lip_site(p, prefer, reach)`
- `bag_material()`
- `bag_tone()`
- `barred_at(p, slack)`
- `tangent_at(p)`
- `junction_near(p, r)`
- `mark_roof(b)`
- `roof_off(b)`

</details>

### /root/Main/Arena/TrenchRuns/Works_4_1
class `MeshInstance3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Arena/TrenchRuns/Floor_4_1
class `MeshInstance3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Arena/TrenchRuns/Detail_4_1
class `MeshInstance3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Arena/TrenchRuns/Lip_4_1
class `MeshInstance3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Arena/TrenchRuns/Bags_4_1_0
class `MultiMeshInstance3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Arena/TrenchRuns/Bags_4_1_1
class `MultiMeshInstance3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Arena/TrenchRuns/Bags_4_1_2
class `MultiMeshInstance3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Arena/TrenchRuns/Bags_4_1_3
class `MultiMeshInstance3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Arena/TrenchRuns/Works_5_1
class `MeshInstance3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Arena/TrenchRuns/Floor_5_1
class `MeshInstance3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Arena/TrenchRuns/Detail_5_1
class `MeshInstance3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Arena/TrenchRuns/Lip_5_1
class `MeshInstance3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Arena/TrenchRuns/Bags_5_1_0
class `MultiMeshInstance3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Arena/TrenchRuns/Bags_5_1_1
class `MultiMeshInstance3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Arena/TrenchRuns/Bags_5_1_2
class `MultiMeshInstance3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Arena/TrenchRuns/Bags_5_1_3
class `MultiMeshInstance3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Arena/TrenchRuns/Works_4_0
class `MeshInstance3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Arena/TrenchRuns/Floor_4_0
class `MeshInstance3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Arena/TrenchRuns/Lip_4_0
class `MeshInstance3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Arena/TrenchRuns/Works_3_1
class `MeshInstance3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Arena/TrenchRuns/Floor_3_1
class `MeshInstance3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Arena/TrenchRuns/Detail_3_1
class `MeshInstance3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Arena/TrenchRuns/Lip_3_1
class `MeshInstance3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Arena/TrenchRuns/Bags_3_1_0
class `MultiMeshInstance3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Arena/TrenchRuns/Bags_3_1_1
class `MultiMeshInstance3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Arena/TrenchRuns/Bags_3_1_2
class `MultiMeshInstance3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Arena/TrenchRuns/Bags_3_1_3
class `MultiMeshInstance3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Arena/TrenchRuns/Works_3_2
class `MeshInstance3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Arena/TrenchRuns/Floor_3_2
class `MeshInstance3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Arena/TrenchRuns/Detail_3_2
class `MeshInstance3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Arena/TrenchRuns/Lip_3_2
class `MeshInstance3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Arena/TrenchRuns/Bags_3_2_0
class `MultiMeshInstance3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Arena/TrenchRuns/Bags_3_2_1
class `MultiMeshInstance3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Arena/TrenchRuns/Bags_3_2_2
class `MultiMeshInstance3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Arena/TrenchRuns/Bags_3_2_3
class `MultiMeshInstance3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Arena/TrenchRuns/Works_5_7
class `MeshInstance3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Arena/TrenchRuns/Floor_5_7
class `MeshInstance3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Arena/TrenchRuns/Detail_5_7
class `MeshInstance3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Arena/TrenchRuns/Lip_5_7
class `MeshInstance3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Arena/TrenchRuns/Bags_5_7_0
class `MultiMeshInstance3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Arena/TrenchRuns/Bags_5_7_1
class `MultiMeshInstance3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Arena/TrenchRuns/Bags_5_7_2
class `MultiMeshInstance3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Arena/TrenchRuns/Bags_5_7_3
class `MultiMeshInstance3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Arena/TrenchRuns/Works_6_7
class `MeshInstance3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Arena/TrenchRuns/Floor_6_7
class `MeshInstance3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Arena/TrenchRuns/Detail_6_7
class `MeshInstance3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Arena/TrenchRuns/Lip_6_7
class `MeshInstance3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Arena/TrenchRuns/Bags_6_7_0
class `MultiMeshInstance3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Arena/TrenchRuns/Bags_6_7_2
class `MultiMeshInstance3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Arena/TrenchRuns/Works_2_5
class `MeshInstance3D` · script `-`  
0 properties · 0 methods · signals: none

### None
class `None` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Arena/FloorBody
class `StaticBody3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Arena/FloorBody/@CollisionShape3D@1941
class `CollisionShape3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Arena/FloorBody/@CollisionShape3D@1943
class `CollisionShape3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Arena/FloorBody/@CollisionShape3D@1945
class `CollisionShape3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Arena/FloorBody/@CollisionShape3D@1947
class `CollisionShape3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Arena/FloorBody/@CollisionShape3D@1949
class `CollisionShape3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Arena/FloorBody/@CollisionShape3D@1951
class `CollisionShape3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Arena/FloorBody/@CollisionShape3D@1953
class `CollisionShape3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Arena/FloorBody/@CollisionShape3D@1955
class `CollisionShape3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Arena/FloorBody/@CollisionShape3D@1957
class `CollisionShape3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Arena/FloorBody/@CollisionShape3D@1959
class `CollisionShape3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Arena/FloorBody/@CollisionShape3D@1961
class `CollisionShape3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Arena/FloorBody/@CollisionShape3D@1963
class `CollisionShape3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Arena/FloorBody/@CollisionShape3D@1965
class `CollisionShape3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Arena/FloorBody/@CollisionShape3D@1967
class `CollisionShape3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Arena/FloorBody/@CollisionShape3D@1969
class `CollisionShape3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Arena/FloorBody/@CollisionShape3D@1971
class `CollisionShape3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Arena/FloorBody/@CollisionShape3D@1973
class `CollisionShape3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Arena/FloorBody/@CollisionShape3D@1975
class `CollisionShape3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Arena/FloorBody/@CollisionShape3D@1977
class `CollisionShape3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Arena/FloorBody/@CollisionShape3D@1979
class `CollisionShape3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Arena/FloorBody/@CollisionShape3D@1981
class `CollisionShape3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Arena/@StaticBody3D@1983
class `StaticBody3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Arena/@StaticBody3D@1983/@CollisionShape3D@1982
class `CollisionShape3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Arena/@StaticBody3D@1985
class `StaticBody3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Arena/@StaticBody3D@1985/@CollisionShape3D@1984
class `CollisionShape3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Arena/@StaticBody3D@1987
class `StaticBody3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Arena/@StaticBody3D@1987/@CollisionShape3D@1986
class `CollisionShape3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Arena/@StaticBody3D@1989
class `StaticBody3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Arena/@StaticBody3D@1989/@CollisionShape3D@1988
class `CollisionShape3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Arena/@StaticBody3D@1991
class `StaticBody3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Arena/@StaticBody3D@1991/@CollisionShape3D@1990
class `CollisionShape3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Arena/@StaticBody3D@1993
class `StaticBody3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Arena/@StaticBody3D@1993/@CollisionShape3D@1992
class `CollisionShape3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Arena/@StaticBody3D@1995
class `StaticBody3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Arena/@StaticBody3D@1995/@CollisionShape3D@1994
class `CollisionShape3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Arena/@StaticBody3D@1997
class `StaticBody3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Arena/@StaticBody3D@1997/@CollisionShape3D@1996
class `CollisionShape3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Arena/@StaticBody3D@1999
class `StaticBody3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Arena/@StaticBody3D@1999/@CollisionShape3D@1998
class `CollisionShape3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Arena/@StaticBody3D@2001
class `StaticBody3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Arena/@StaticBody3D@2001/@CollisionShape3D@2000
class `CollisionShape3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Arena/@StaticBody3D@2003
class `StaticBody3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Arena/@StaticBody3D@2003/@CollisionShape3D@2002
class `CollisionShape3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Arena/@StaticBody3D@2005
class `StaticBody3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Arena/@StaticBody3D@2005/@CollisionShape3D@2004
class `CollisionShape3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Arena/@StaticBody3D@2007
class `StaticBody3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Arena/@StaticBody3D@2007/@CollisionShape3D@2006
class `CollisionShape3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Arena/@StaticBody3D@2009
class `StaticBody3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Arena/@StaticBody3D@2009/@CollisionShape3D@2008
class `CollisionShape3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Arena/@StaticBody3D@2011
class `StaticBody3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Arena/@StaticBody3D@2011/@CollisionShape3D@2010
class `CollisionShape3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Arena/@StaticBody3D@2013
class `StaticBody3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Arena/@StaticBody3D@2013/@CollisionShape3D@2012
class `CollisionShape3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Arena/@StaticBody3D@2015
class `StaticBody3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Arena/@StaticBody3D@2015/@CollisionShape3D@2014
class `CollisionShape3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Arena/@StaticBody3D@2017
class `StaticBody3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Arena/@StaticBody3D@2017/@CollisionShape3D@2016
class `CollisionShape3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Arena/@StaticBody3D@2019
class `StaticBody3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Arena/@StaticBody3D@2019/@CollisionShape3D@2018
class `CollisionShape3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Arena/@StaticBody3D@2021
class `StaticBody3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Arena/@StaticBody3D@2021/@CollisionShape3D@2020
class `CollisionShape3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Arena/@StaticBody3D@2023
class `StaticBody3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Arena/@StaticBody3D@2023/@CollisionShape3D@2022
class `CollisionShape3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Arena/@StaticBody3D@2025
class `StaticBody3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Arena/@StaticBody3D@2025/@CollisionShape3D@2024
class `CollisionShape3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Arena/@StaticBody3D@2027
class `StaticBody3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Arena/@StaticBody3D@2027/@CollisionShape3D@2026
class `CollisionShape3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Arena/@StaticBody3D@2029
class `StaticBody3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Arena/@StaticBody3D@2029/@CollisionShape3D@2028
class `CollisionShape3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Arena/@StaticBody3D@2031
class `StaticBody3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Arena/@StaticBody3D@2031/@CollisionShape3D@2030
class `CollisionShape3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Arena/@StaticBody3D@2033
class `StaticBody3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Arena/@StaticBody3D@2033/@CollisionShape3D@2032
class `CollisionShape3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Arena/@StaticBody3D@2035
class `StaticBody3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Arena/@StaticBody3D@2035/@CollisionShape3D@2034
class `CollisionShape3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Arena/@StaticBody3D@2037
class `StaticBody3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Arena/@StaticBody3D@2037/@CollisionShape3D@2036
class `CollisionShape3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Arena/@StaticBody3D@2039
class `StaticBody3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Arena/@StaticBody3D@2039/@CollisionShape3D@2038
class `CollisionShape3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Arena/@StaticBody3D@2041
class `StaticBody3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Arena/@StaticBody3D@2041/@CollisionShape3D@2040
class `CollisionShape3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Arena/@StaticBody3D@2043
class `StaticBody3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Arena/@StaticBody3D@2043/@CollisionShape3D@2042
class `CollisionShape3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Arena/@StaticBody3D@2045
class `StaticBody3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Arena/@StaticBody3D@2045/@CollisionShape3D@2044
class `CollisionShape3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Arena/@StaticBody3D@2047
class `StaticBody3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Arena/@StaticBody3D@2047/@CollisionShape3D@2046
class `CollisionShape3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Arena/@StaticBody3D@2049
class `StaticBody3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Arena/@StaticBody3D@2049/@CollisionShape3D@2048
class `CollisionShape3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Arena/@StaticBody3D@2051
class `StaticBody3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Arena/@StaticBody3D@2051/@CollisionShape3D@2050
class `CollisionShape3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Arena/@StaticBody3D@2053
class `StaticBody3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Arena/@StaticBody3D@2053/@CollisionShape3D@2052
class `CollisionShape3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Arena/@StaticBody3D@2055
class `StaticBody3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Arena/@StaticBody3D@2055/@CollisionShape3D@2054
class `CollisionShape3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Arena/Rocks0
class `MultiMeshInstance3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Arena/Rocks1
class `MultiMeshInstance3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Arena/Rocks2
class `MultiMeshInstance3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Arena/Rocks3
class `MultiMeshInstance3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Arena/@StaticBody3D@2057
class `StaticBody3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Arena/@StaticBody3D@2057/@CollisionShape3D@2056
class `CollisionShape3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Arena/@StaticBody3D@2059
class `StaticBody3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Arena/@StaticBody3D@2059/@CollisionShape3D@2058
class `CollisionShape3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Arena/@StaticBody3D@2061
class `StaticBody3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Arena/@StaticBody3D@2061/@CollisionShape3D@2060
class `CollisionShape3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Arena/@StaticBody3D@2063
class `StaticBody3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Arena/@StaticBody3D@2063/@CollisionShape3D@2062
class `CollisionShape3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Arena/@StaticBody3D@2065
class `StaticBody3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Arena/@StaticBody3D@2065/@CollisionShape3D@2064
class `CollisionShape3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Arena/@StaticBody3D@2067
class `StaticBody3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Arena/@StaticBody3D@2067/@CollisionShape3D@2066
class `CollisionShape3D` · script `-`  
0 properties · 0 methods · signals: none

### None
class `None` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Cover
class `Node` · script `res://scripts/ai/cover_system.gd`  
21 properties · 30 methods · signals: none

<details><summary>properties</summary>

| property | type | value at dump |
|---|---|---|
| `points` | Array | `Array[4552]` |
| `moving` | Array | `Array[66]` |
| `_solids` | Array | `Array[2755]` |
| `_solid_at` | Dictionary | `Dict[2755]` |
| `_solid_at_n` | int | `2755` |
| `_bounds` | float | `298.9` |
| `_bins` | Dictionary | `Dict[827]` |
| `_cur_box` | int | `2839` |
| `_cur_window` | Vector3 | `(0.0, 0.0, 0.0)` |
| `_scope` | Array | `Array[0]` |
| `_scoped` | bool | `false` |
| `_of_box` | Dictionary | `Dict[1802]` |
| `_scope_grid` | Dictionary | `Dict[145]` |
| `_scope_grid_ok` | bool | `true` |
| `_trench_solids` | Array | `Array[0]` |
| `_solid_bins` | Dictionary | `Dict[903]` |
| `_solid_bins_ok` | bool | `false` |
| `_dug_at` | int | `4443` |
| `_dug_list` | Array | `Array[112]` |
| `_dug_prev` | Object | `<RefCounted>` |
| `_binned` | int | `4552` |

</details>

<details><summary>methods</summary>

- `generate(boxes, bounds, extra, extra_points, sliced)`
- `rebuild_boxes(all_boxes, ids)`
- `_take_out(p)`
- `_grid_add(s)`
- `_scope_build()`
- `set_solids(hit)`
- `_set_solid(s, b)`
- `_generate_for_box(b)`
- `_tree_slot(b)`
- `add_static(pts)`
- `remove_static(pts)`
- `_try_add(pos, normal, kind, lean, hw, top, edge, thick, standoff)`
- `_blocked(p)`
- `_bin_solids()`
- `_scope_to(hit)`
- `_scope_within(list, zone)`
- `_dedupe()`
- `update_trench(boxes, pts)`
- `_unbin_all(list)`
- `_old_refile()`
- `_index()`
- `_bin_key(p)`
- `_bin(p)`
- `_unbin(p)`
- `_reindex_solids()`
- `near(at, radius, team)`
- `attach(who, slots, team)`
- `detach(who)`
- `release_all_for(who)`
- `_now()`

</details>

### /root/Main/Map
class `Node` · script `res://scripts/ai/tactical_map.gd`  
143 properties · 172 methods · signals: none

<details><summary>properties</summary>

| property | type | value at dump |
|---|---|---|
| `N` | int | `1201` |
| `CN` | int | `401` |
| `HN` | int | `301` |
| `ORIGIN` | float | `-300.1` |
| `idle_weights` | bool | `true` |
| `_push_row` | Dictionary | `Dict[0]` |
| `_row_hash` | Dictionary | `Dict[2]` |
| `grids` | Dictionary | `Dict[2]` |
| `_active` | Object | `<AStarGrid2D>` |
| `mass_pathing` | bool | `false` |
| `water_detours` | bool | `false` |
| `_coarse_grids` | Dictionary | `Dict[1]` |
| `_active_coarse` | Object | `<null>` |
| `_coarse_walkable` | 29 | `[1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1,` |
| `_coarse_rep` | 32 | `[-298.480010986328, -298.480010986328, -297.100006103516, -2` |
| `_coarse_links` | 30 | `[0, 1, 0, 301, 0, 302, 1, 2, 1, 302, 1, 303, 1, 301, 2, 3, 2` |
| `_coarse_components` | 30 | `[0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,` |
| `_active_team` | int | `1` |
| `_coarse_cache` | Dictionary | `Dict[0]` |
| `fine_budget` | int | `3` |
| `veh_budget` | int | `1` |
| `fine_spent_us` | int | `0` |
| `path_fine_worst_us` | int | `0` |
| `path_fine_total_us` | int | `0` |
| `want_exact` | bool | `false` |
| `last_path_deferred` | bool | `false` |
| `last_path_failed` | bool | `false` |
| `last_path_ok` | bool | `true` |
| `last_path_partial` | bool | `false` |
| `path_direct` | int | `0` |
| `path_coarse` | int | `0` |
| `path_cache_hits` | int | `0` |
| `path_fine` | int | `53` |
| `path_local_repair` | int | `0` |
| `path_exact_rescue` | int | `0` |
| `path_defer` | int | `0` |
| `path_coarse_rejects` | int | `0` |
| `path_disconnected` | int | `0` |
| `path_mass_direct` | int | `0` |
| `path_mass_reject` | int | `0` |
| `solid` | 29 | `[1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1,` |
| `veh_solid` | 29 | `[1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1,` |
| `veh_only` | 29 | `[]` |
| `block_mask` | 29 | `[]` |
| `inf_only` | 29 | `[0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,` |
| `clearance` | 32 | `[0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0,` |
| `_veh_grid` | Object | `<AStarGrid2D>` |
| `veh_paths` | int | `1` |
| `veh_fallbacks` | int | `0` |
| `drivable` | float | `0.90817047409146` |
| `sight_block` | 29 | `[0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,` |
| `danger` | Dictionary | `Dict[2]` |
| `hazard` | 32 | `[0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0,` |
| `hazard_owner` | int | `-1` |
| `fire` | Dictionary | `Dict[0]` |
| `defilade` | 29 | `[0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,` |
| `_bounds` | float | `298.9` |
| `_dirty` | Dictionary | `Dict[2]` |
| `_applied` | Dictionary | `Dict[2]` |
| `_next_push` | Dictionary | `Dict[2]` |
| `_fire_t` | float | `0.21666666666667` |
| `_boxes` | Array | `Array[2633]` |
| `_danger_seen` | 30 | `[]` |
| `_danger_sweep_id` | int | `0` |
| `_danger_dx` | 30 | `[-1, 0, 1, -1, 1, -1, 0, 1, -2, -1, 0, 1, 2, -2, 2, -2, 2, -` |
| `_danger_dy` | 30 | `[-1, -1, -1, 0, 0, 1, 1, 1, -2, -2, -2, -2, -2, -1, -1, 0, 0` |
| `_danger_parent_dx` | 30 | `[0, 0, 0, 0, 0, 0, 0, 0, -1, -1, 0, 1, 1, -1, 1, -1, 1, -1, ` |
| `_danger_parent_dy` | 30 | `[0, 0, 0, 0, 0, 0, 0, 0, -1, -1, -1, -1, -1, -1, -1, 0, 0, 1` |
| `_danger_weight` | 33 | `[0.86357864376269, 0.9025, 0.86357864376269, 0.9025, 0.9025,` |
| `_danger_jobs` | Dictionary | `Dict[0]` |
| `_danger_job_order` | Array | `Array[0]` |
| `_danger_job_cursor` | int | `0` |
| `big` | bool | `false` |
| `_mb_n` | int | `0` |
| `_mb_near` | 29 | `[]` |
| `_sb_n` | int | `0` |
| `_sb_solid` | 29 | `[]` |
| `_sb_tight` | 29 | `[]` |
| `_hier_node` | 30 | `[]` |
| `_hull_node` | 30 | `[]` |
| `build_ms` | Dictionary | `Dict[7]` |
| `path_window` | int | `0` |
| `path_long` | int | `0` |
| `path_partial` | int | `0` |
| `path_leg_fix` | int | `0` |
| `_lanes` | Array | `Array[0]` |
| `box_index` | Object | `<Node3D>` |
| `_comp_alias` | Dictionary | `Dict[0]` |
| `sync_spent_us` | int | `0` |
| `_route_short` | bool | `false` |
| `_fine_cache` | Dictionary | `Dict[0]` |
| `VN` | int | `301` |
| `_hull_graph` | Object | `<AStar2D>` |
| `_hull_rep` | 32 | `[inf, inf, inf, inf, inf, inf, inf, inf, inf, inf, inf, inf,` |
| `_hull_room` | 32 | `[0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0,` |
| `_hull_comp` | 30 | `[-1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1,` |
| `_hull_alias` | Dictionary | `Dict[0]` |
| `_hull_next_label` | int | `229` |
| `_hull_refused` | Dictionary | `Dict[0]` |
| `_hull_unreachable` | bool | `false` |
| `_hull_miss` | 21 | `` |
| `_hull_exact_cells` | int | `0` |
| `_hull_exact_reached` | bool | `false` |
| `_hull_partial` | bool | `false` |
| `_hull_refuge` | Dictionary | `Dict[0]` |
| `_hull_relabel_active` | bool | `false` |
| `_hull_relabel_start` | int | `-1` |
| `_hull_relabel_queue` | 30 | `[]` |
| `_hull_relabel_head` | int | `0` |
| `_hull_relabel_mark` | 30 | `[]` |
| `_hull_relabel_pass` | int | `0` |
| `_hull_relabel_us` | int | `0` |
| `_hull_relabel_slices` | int | `0` |
| `hull_route_partial` | int | `0` |
| `hull_relabels` | int | `0` |
| `hull_routes` | int | `1` |
| `hull_route_us` | int | `2045` |
| `hull_route_worst_us` | int | `2045` |
| `hull_route_misses` | int | `0` |
| `hull_route_refused` | int | `0` |
| `hull_build_ms` | float | `482.042` |
| `hull_exact_n` | int | `0` |
| `hull_exact_us` | int | `0` |
| `hull_exact_worst_us` | int | `0` |
| `_fire_live` | Dictionary | `Dict[0]` |
| `_fire_seen` | Dictionary | `Dict[0]` |
| `_hull_merged` | 29 | `[]` |
| `_hier_merged` | 29 | `[]` |
| `_hier_bn` | int | `0` |
| `_nonunit` | Dictionary | `Dict[0]` |
| `_danger_touch` | Dictionary | `Dict[0]` |
| `_danger_spare` | Dictionary | `Dict[0]` |
| `_danger_spare_touch` | Dictionary | `Dict[0]` |
| `_hazard_live` | 30 | `[]` |
| `_hazard_seen` | 29 | `[]` |
| `_wmark` | 30 | `[]` |
| `_wmark_id` | int | `0` |
| `_big_pass` | Dictionary | `Dict[0]` |
| `_big_pass_team` | int | `-1` |
| `_win` | Object | `<null>` |
| `_win_veh` | Object | `<null>` |
| `_win_partial` | bool | `false` |
| `win_us` | 30 | `[0, 0, 0, 0]` |

</details>

<details><summary>methods</summary>

- `_notification(what)`
- `hier_kept()`
- `build(boxes, bounds, carve, block)`
- `release_step()`
- `_build_vehicle_grid()`
- `_block(r, clip)`
- `close_to_hulls(r)`
- `_block_veh(r, clip)`
- `_block_band(pts, clip)`
- `_block_cliff(pts, hw, clip, hws, lanes)`
- `_ramp_lanes(block)`
- `_lanes_near(lanes, rect)`
- `_in_lanes(c, lanes)`
- `_block_oriented(at, basis, size)`
- `_oriented_bounds(at, basis, size)`
- `carve_lane(a, b, hw)`
- `shut_lane(a, b, hw)`
- `_carve(r)`
- `_spine(centre)`
- `_carve_spine(r)`
- `_rebuild_vehicle_region(i0, j0, i1, j1)`
- `open_rects(rects, boxes)`
- `_still_solid(p, boxes, r)`
- `_breach_boxes(boxes, lo, hi, padding, sight)`
- `dig_update(boxes, carve, region, block, veh)`
- `rebuild_vehicle_patch(region)`
- `_open_sight(rects, boxes)`
- `_still_blocks_sight(p, boxes)`
- `_grid_for(team)`
- `prepare_mass_pathing(_teams)`
- `_coarse_id(c)`
- `_ensure_coarse_topology()`
- `_build_coarse_components()`
- `_comp_root(label)`
- `_comp_of(id)`
- `open_hierarchy_region(centre, radius)`
- `_coarse_connected(aid, bid)`
- `_coarse_link_live(aid, bid, a, b)`
- `_merge_components(aid, bid)`
- `_coarse_union_root(parent, at)`
- `_coarse_grid_for(team)`
- `_set_hierarchy_field_weight(ci, cj, weight)`
- `_stamp_solid(c, s)`
- `_stamp_sight(c, s)`
- `fine_to_world(i, j)`
- `world_to_fine(p)`
- `world_to_coarse(p)`
- `coarse_to_world(i, j)`
- `world_to_hier(p)`
- `hier_to_world(i, j)`
- `_hier_rep_for(i, j)`
- `covers(p)`
- `is_solid_world(p)`
- `nearest_free(p)`
- `_via_the_ways(from, to, first)`
- `find_path(from, to)`
- `_buried(to)`
- `_find_path_inner(from, to)`
- `fine_key(a, b)`
- `fine_key_10(a, b)`
- `_fine_key(a, b)`
- `_find_fine_path(from, to)`
- `search_half(a, b, wide)`
- `_bound_search(a, b, grid, blocked, wide)`
- `_close_cell(grid, blocked, x, y, closed)`
- `_release_bound(closed, grid)`
- `_find_fine_path_uncached(from, to)`
- `_nearest_free_coarse(p)`
- `_coarse_cache_key(a, b)`
- `warm_coarse()`
- `warm_grids(teams)`
- `coarse_route(from, to, _team)`
- `led_length(from, to)`
- `sight_clear(a, b)`
- `_find_coarse_path(from, to)`
- `_sidestep(a, b)`
- `path_telemetry()`
- `is_vehicle_blocked(p)`
- `use_vehicle_grid()`
- `use_hull_hierarchy()`
- `room_at(p)`
- `drive_clear(a, b)`
- `_hull_line_clear(ax, az, bx, bz)`
- `_hull_line_room(ax, az, bx, bz, need)`
- `drive_reach(from, dir, max_d)`
- `nearest_free_vehicle(p)`
- `hull_route_line()`
- `_road_field()`
- `hull_road_k(x, z)`
- `_hull_block_spot(bi, bj)`
- `hull_road_weights()`
- `_build_hull_hierarchy()`
- `_hull_place(g, ci, cj)`
- `_hull_link_ok(a, b)`
- `_hull_comp_of(id)`
- `_rebuild_hull_region(i0, j0, i1, j1)`
- `_hull_entry(p, spots, radii)`
- `_hull_nearest_in(p, comp)`
- `_find_hull_route(start, goal)`
- `_road_marks(flat)`
- `_road_pull_ok(road, on_road, at, j, ax, az, flat)`
- `_hull_pull(start, flat)`
- `hull_route_round(from, to, spots, radii)`
- `_in_spots(x, z, spots, radii)`
- `find_vehicle_path(from, to)`
- `_find_vehicle_path_exact(from, to, start, goal, wide)`
- `_probe_hull_print(from, to, start, goal, hier_us, ex_us, exact, wide)`
- `_probe_hull_rescue(from, to, start, goal, hier_us)`
- `_probe_hull_weights(a, b)`
- `_hull_relabel_begin(from)`
- `hull_relabel_due()`
- `_hull_merged_at(id)`
- `step_hull_relabel(budget_us)`
- `walk_clear(a, b)`
- `update_danger(team, threats, focus)`
- `queue_danger_update(team, threats, focus)`
- `step_danger_updates(max_threats, budget_us)`
- `pending_danger_threats()`
- `_empty_danger_field()`
- `_commit_danger(team, field)`
- `_remove_danger_job(team)`
- `_accumulate_danger_threat(field, tc)`
- `_ensure_danger_stencil()`
- `_unique_threat_cells(threats, focus)`
- `stamp_fire(team, at, weight)`
- `decay_fire(delta)`
- `fire_at_point(team, p)`
- `route_risk(team, a, b)`
- `apply_weights(team)`
- `_push_due(team)`
- `_push_rows(team, j0, j1)`
- `idle_push_weights(budget_us)`
- `stamp_hazard(p, w, radius)`
- `clear_hazard(owner)`
- `clear_defilade()`
- `stamp_defilade(p)`
- `stamp_defilade_cells(cells)`
- `exposure_at(team, p)`
- `_coarse_clear(a, b)`
- `_reset_big()`
- `_mark(i0, j0, i1, j1)`
- `_init_solid_big()`
- `_near_runs()`
- `_build_vehicle_grid_big()`
- `_union(parent, a, b)`
- `_hull_pid(id)`
- `_build_hull_hierarchy_big(t0)`
- `_split_hull_block(bi, bj)`
- `_hier_pid(id)`
- `_hier_block_merged(bi, bj)`
- `_ensure_coarse_topology_big()`
- `_split_hier_blocks(i0, j0, i1, j1)`
- `_danger_buffer(team)`
- `_accumulate_danger_threat_big(field, touch, tc)`
- `_commit_danger_big(team, field, touch)`
- `_push_weights_big(team)`
- `_idle_push_big(deadline_us)`
- `_big_pass_start(team)`
- `_big_pass_step(team, deadline_us)`
- `_window_grid(veh)`
- `_window_rect(a, b, half)`
- `_load_window(g, rect, blocked)`
- `_weight_window(g, rect, team)`
- `_weight_window_inner(g, rect, team)`
- `_room_window(g, rect)`
- `window_raw_path(a, b, team, half)`
- `_big_half(a, b, wide)`
- `_window_fine(a, b)`
- `_toward(a, b)`
- `_window_hull(a, b, wide)`
- `_find_big(from, to)`
- `_leg_fix(from, pts, idx)`

</details>

### /root/Main/Trench
class `Node3D` · script `res://scripts/world/trench.gd`  
93 properties · 270 methods · signals: work_finished

<details><summary>properties</summary>

| property | type | value at dump |
|---|---|---|
| `game` | Object | `<Node3D>` |
| `half` | float | `300.0` |
| `origin` | float | `-300.6` |
| `gn` | int | `167` |
| `cells` | Dictionary | `Dict[0]` |
| `cells_erased` | int | `0` |
| `works` | Dictionary | `Dict[1]` |
| `net_cells` | nil | `<null>` |
| `ramps` | Dictionary | `Dict[0]` |
| `netting` | Dictionary | `Dict[10]` |
| `net_torn` | Dictionary | `Dict[0]` |
| `net_team` | Dictionary | `Dict[10]` |
| `net_hit_point` | Vector3 | `(0.0, 0.0, 0.0)` |
| `_nets` | Object | `<Node3D>` |
| `traps` | Dictionary | `Dict[0]` |
| `nests` | Dictionary | `Dict[0]` |
| `wire` | Dictionary | `Dict[0]` |
| `mines` | Dictionary | `Dict[0]` |
| `carves` | Array | `Array[0]` |
| `holes` | Array | `Array[0]` |
| `_work_mesh` | Object | `<MeshInstance3D>` |
| `_footprint` | Object | `<MeshInstance3D>` |
| `_work_dirty` | bool | `false` |
| `_assign_t` | float | `0.16666666666667` |
| `_work_t` | float | `-7.18333333333332` |
| `slots` | Array | `Array[112]` |
| `blockers` | Array | `Array[0]` |
| `field` | Object | `<RefCounted>` |
| `_mesh` | Object | `<MeshInstance3D>` |
| `_body` | Object | `<StaticBody3D>` |
| `_trap_mm` | Object | `<MultiMeshInstance3D>` |
| `_trap_sig` | int | `178204988` |
| `_solid_boxes` | Array | `Array[0]` |
| `_solid_cells` | Dictionary | `Dict[0]` |
| `_mat` | Object | `<ShaderMaterial>` |
| `_prof_ok` | int | `1` |
| `strokes` | Dictionary | `Dict[0]` |
| `_stroke_next` | int | `1` |
| `last_cut_ms` | float | `0.0` |
| `last_cut_total_ms` | float | `0.0` |
| `lines` | Dictionary | `Dict[14]` |
| `_line_next` | int | `15` |
| `_line_jobs` | Dictionary | `Dict[4]` |
| `_line_grid` | Dictionary | `Dict[83]` |
| `_line_argc` | Dictionary | `Dict[3]` |
| `_wire_lines` | nil | `<RefCounted>` |
| `_wire_taxed` | bool | `true` |
| `_dig` | Object | `<RefCounted>` |
| `_assign_since` | float | `0.33333333333333` |
| `_near_at` | 36 | `[(100.8, 0.0, 241.2)]` |
| `_near_reach2` | 33 | `[1600.0]` |
| `_near_flags` | 29 | `[1]` |
| `_near_cap` | 30 | `[6]` |
| `_near_grid` | Dictionary | `Dict[1]` |
| `_near_far` | Dictionary | `Dict[1]` |
| `_near_seen` | 30 | `[0]` |
| `_near_mark` | int | `0` |
| `_dig_owed` | Array | `Array[0]` |
| `runs` | Object | `<Node3D>` |
| `fixtures` | Dictionary | `Dict[0]` |
| `blast_tears` | int | `0` |
| `_net_lines` | nil | `<RefCounted>` |
| `rebuild_count` | int | `1` |
| `_absorb_boxes` | Dictionary | `Dict[0]` |
| `_absorb_hint` | Array | `Array[0]` |
| `_absorb_partial` | bool | `false` |
| `front` | Vector3 | `(0.0, 0.0, 0.0)` |
| `_centre_cache` | Vector2 | `(0.0, 0.0)` |
| `_centre_cache_for` | int | `-1` |
| `_wire_rolls` | Array | `Array[0]` |
| `_wire_mm` | Dictionary | `Dict[0]` |
| `_wire_sig` | int | `0` |
| `_mine_mm` | Array | `Array[2]` |
| `_mine_sig` | int | `0` |
| `_work_tiles` | Dictionary | `Dict[1]` |
| `_tile_dirty` | Dictionary | `Dict[0]` |
| `_work_redraw` | bool | `false` |
| `_tile_of` | Dictionary | `Dict[1]` |
| `_work_nbr` | Dictionary | `Dict[1]` |
| `_dr_ok` | bool | `true` |
| `_dr_keys` | Array | `Array[0]` |
| `_dr_carves` | Array | `Array[0]` |
| `_dr_holes` | Array | `Array[0]` |
| `_dr_gn` | int | `167` |
| `_dr_origin` | float | `-300.6` |
| `_dr_half` | float | `300.0` |
| `_dr_out` | Array | `Array[1]` |
| `wall_contact` | Object | `<RefCounted>` |
| `bunkers` | Array | `Array[1]` |
| `bunker_slots` | Array | `Array[3]` |
| `_run_slots` | Dictionary | `Dict[111]` |
| `parapets` | Array | `Array[0]` |
| `_parapet_works` | Dictionary | `Dict[0]` |

</details>

<details><summary>methods</summary>

- `deck_reach(bounds)`
- `setup(g, bounds)`
- `_physics_process(delta)`
- `_pb()`
- `_pe(key, t0)`
- `_tick_mines(delta)`
- `_tick_vehicle_mines(blown)`
- `plan(c, team, meta)`
- `plan_keyed(key, team, meta)`
- `section_key(id, k)`
- `is_section(c)`
- `is_tunnel(c)`
- `is_dug_key(c)`
- `stroke_of(c)`
- `plan_stroke(line, kind, front, team, meta)`
- `dig_stroke_now(id, terrain)`
- `dig_strokes_now(ids, terrain)`
- `_dig_section(s, k)`
- `_cut_stroke_ground(rect, terrain)`
- `unplan_stroke(id)`
- `last_hand_strokes(team)`
- `section_near(p, reach)`
- `stroke_order(id, near)`
- `_section_point(c, i, focus, from)`
- `_section_dig_point(s, k, i, focus)`
- `_stand_shut(p)`
- `_clear_of_stroke(s, p, need)`
- `_stroke_clearance(s, p)`
- `section_footing(c, here, stand)`
- `_section_inside_end(s, k, from)`
- `line_key(id, k)`
- `is_line_key(c)`
- `line_of(c)`
- `register_line_job(job, handler)`
- `line_handler(job)`
- `_argc(handler, method)`
- `plan_line(line, job, team, meta)`
- `lay_line_now(line, job, team, meta)`
- `lay_line_checked(pts, job, team, meta)`
- `_plan_line(line, job, team, meta, stake)`
- `unplan_line(id)`
- `remove_line_section(id, k)`
- `remove_line_sections(list, restamp)`
- `_drop_line_if_empty(L)`
- `line_near(p, reach, laid)`
- `line_crowds(p, reach, job)`
- `_line_section_at(L, a)`
- `_grid_keys(p, reach)`
- `_index_line(L)`
- `_unindex_line(L)`
- `line_order(id, near)`
- `_line_mid(c)`
- `_line_axis(c)`
- `_line_point(c, i, focus, _from)`
- `nav_blocks()`
- `_announce_lines(rect, ids)`
- `_line_patch(patches, r, ids)`
- `_draw_line_section(c, done, v, n, cl)`
- `plan_site(c, team, meta, within)`
- `plan_job(c, kind, team, extra, judged)`
- `_crew_cap(c)`
- `_call_range(c)`
- `_work_rate()`
- `site_hands(n, meta)`
- `build_follow()`
- `_chosen(c)`
- `_crowds(c)`
- `can_place_job(c, kind)`
- `_staked_job(c, kind)`
- `staked_wall(c)`
- `job_at(c)`
- `_finish_job(c, meta)`
- `unplan(c)`
- `staked(c)`
- `work_progress(c)`
- `dig_stand(c, i, from)`
- `dig_focus(c, i, from)`
- `_site_stand(c)`
- `can_dig_from_inside(c, from)`
- `_inside_work_neighbor(c, from)`
- `_inside_dig_point(c, n, i, focus)`
- `_dig_point(c, i, offset)`
- `_work_axis(c)`
- `crew_index(c, s)`
- `_release_crew(c)`
- `_assign_crews()`
- `_crew_open(live, hiring)`
- `_crew_free(s, live, hiring)`
- `_crew_pick_old(s, br, open)`
- `_crew_near(open)`
- `_crew_pick(s, br, open)`
- `_crew_take(s, br, c, follows)`
- `next_work(team, at, r)`
- `_same_storey_work(c, at, order_at)`
- `_is_site(c)`
- `_ordered_to(br, c)`
- `_tick_works(delta)`
- `machine_work(c, amount)`
- `machine_site(c, hands, delta)`
- `machine_on(c)`
- `build_now(keys)`
- `finish_owed(one)`
- `finish_works(done)`
- `cell_of(p)`
- `centre_of(c)`
- `_section_mid(c)`
- `_section_axis(c)`
- `has(c)`
- `in_bounds(c)`
- `contains_point(p)`
- `floor_y(p)`
- `has_channels()`
- `traversal_between(from, to, inside_now, probe)`
- `_lattice_traversal(from, to, inside_now, probe)`
- `_runs_clear(c, clear)`
- `can_place(c)`
- `_box_near(w, r)`
- `dead_box_fix()`
- `blocked_at(w, r)`
- `_on_point(w, r)`
- `_on_way(w, r)`
- `place(c)`
- `erase_cell(c)`
- `remove_traps(c)`
- `old_trap_bugs()`
- `can_place_surface(c, ignore_walls, ignore_traps, way_ok)`
- `can_place_nest(c, over_ok)`
- `nest_over_channel(c)`
- `nest_lip(at, team, prefer, ignore)`
- `plan_lip_nest(site, team, yaw)`
- `can_place_netting(c)`
- `place_wire(c)`
- `place_mine(c, team)`
- `place_netting(c, team)`
- `place_traps(c)`
- `_register_traps(c)`
- `material()`
- `dump_error(at, team)`
- `dump_anchor(at, team)`
- `plan_dump(at, team, work, crew)`
- `_make_dump(c, team, meta)`
- `sync_fixtures()`
- `finish_dump_now(d)`
- `fixture_at(c)`
- `dumps_of(team)`
- `clear_fixtures()`
- `note_nest(c, nest)`
- `remove_nest(c)`
- `_traps_axis(c)`
- `net_hit(a, b)`
- `strip_net(c)`
- `take_net(c)`
- `net_blast(at, breach_r)`
- `blast_nets(at, reach)`
- `nets()`
- `net_lines()`
- `net_barred(p, slack)`
- `net_leg_barred(a, b)`
- `net_off_band(p)`
- `net_band_opened(rects)`
- `nets_changed(c)`
- `nets_owed()`
- `pay_nets()`
- `nets_near(at, reach)`
- `under_net(feet)`
- `net_between(feet, at)`
- `hides_from_above(feet, at)`
- `speed_scale_at(p)`
- `blast_shelter(burst, feet)`
- `_earth_shelter(burst, feet)`
- `sheltered(feet)`
- `under_roof(feet, burst)`
- `near_dug(p, r)`
- `cells_near(p, r)`
- `nearest_cell(p, r)`
- `passable(c)`
- `route(from, to, budget)`
- `_route_scan(from, to, budget)`
- `pieces(of)`
- `line(a, b)`
- `rebuild()`
- `_absorb(hint, partial)`
- `_rect_pts(x, z, ex, ez)`
- `stamp_fields()`
- `_degree(c)`
- `_components()`
- `_build_floor(c, w, v, n, cl, shapes)`
- `_build_wall(c, w, di, v, n, cl, shapes)`
- `step_side(c)`
- `_build_fire_step(c, di, w, out, along, v, n, cl, shapes)`
- `_build_parapet(c, di, w, out, along, v, n, cl)`
- `_profile_at(flat, out, along, u, di)`
- `_ridge(run, di)`
- `_has_wall(c, di)`
- `mount_cap_top(di)`
- `_build_revetment(c, di, w, out, along, v, n, cl)`
- `_build_sandbags(c, di, foot, out, along, v, n, cl)`
- `_build_traps(c, w, v, n, cl, frac)`
- `_trap_spots(c, w, frac)`
- `_setup_traps()`
- `_flush_traps()`
- `_trap_xf(t)`
- `_build_hedgehog(at, yaw, h, v, n, cl)`
- `_build_tooth(at, yaw, h, v, n, cl)`
- `_build_coil(c, w, ax, phase01, v, n, cl)`
- `_wire_roll(variant)`
- `_flush_wire()`
- `_flush_mines()`
- `_wire_axis(c)`
- `_mine_shape(spotted)`
- `_mine_lie(c)`
- `_push_mine(v, n, cl, w, lie, col)`
- `_push_band(v, n, cl, w, lie, a, b, col, segs, kind)`
- `_rebuild_works()`
- `_work_tile(c)`
- `_mark_work(c)`
- `_mark_staked(c, staked)`
- `_mark_line(L)`
- `_nbr_sig(c)`
- `_commit_tile(t, v, n, cl)`
- `_works_mesh(v, n, cl)`
- `works_arrays(keys)`
- `works_meshes()`
- `_draw_work(c, v, n, cl)`
- `_draw_section(c, done, v, n, cl)`
- `_draw_job(c, w, job, done, v, n, cl)`
- `_wood(base, h)`
- `_hash01(a, b, c)`
- `_axis_size(out, _along, t, h, l)`
- `_build_slots(c, w)`
- `_straight(open)`
- `_commit(v, n, cl, shapes)`
- `_index_solids(shapes)`
- `solids_near(at, radius)`
- `walkable_rects()`
- `deck_rects()`
- `deck_rects_ref()`
- `_minus_carves(rects)`
- `on_carve(p)`
- `_carve_near(w, pad)`
- `_push_quad(v, n, cl, a, b, c, d, col, want, kind)`
- `_push_cap(v, n, cl, pts, col, want, kind)`
- `_push_box(v, n, cl, centre, size, col, basis, kind)`
- `wall_beside(p, facing, side, reach)`
- `lip_grip_height(_at, out)`
- `drawn_ground_y(p)`
- `_bank_y(c, di, p, w)`
- `_station_run(w, ox, oz, k)`
- `_ridge4(run, di)`
- `_taper(k, lo_cap, hi_cap)`
- `_profile_y(r, x, f)`
- `add_bunker(b)`
- `drop_bunker(b)`
- `refresh_bunker_slots()`
- `_under_bunker(p)`
- `plan_sandbags(at, team)`
- `stake_sandbags(at, team)`
- `_parapet_for(c)`
- `_make_parapet(c, meta, team)`
- `parapet_progress(c, f)`
- `_raise_parapet(c, meta)`
- `_drop_parapet_work(c)`
- `add_parapet(p)`
- `drop_parapet(p)`
- `parapet_at(pos)`
- `parapet_near(p, r)`
- `gun_near(p, r)`
- `_exit_tree()`
- `clear_parapets()`
- `bunker_over(feet)`

</details>

### /root/Main/Trench/TrenchMesh
class `MeshInstance3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Trench/TrenchWorks
class `MeshInstance3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Trench/TrenchWorks/Tile_4_10
class `MeshInstance3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Trench/WorkFootprint
class `MeshInstance3D` · script `res://scripts/world/work_footprint.gd`  
9 properties · 21 methods · signals: none

<details><summary>properties</summary>

| property | type | value at dump |
|---|---|---|
| `game` | Object | `<Node3D>` |
| `_key` | int | `47309904` |
| `_v` | 36 | `[]` |
| `_cl` | 37 | `[]` |
| `_fill_of` | Dictionary | `Dict[0]` |
| `_fill_order` | Array | `Array[0]` |
| `_edges_sig` | 30 | `[]` |
| `_edges_v` | 36 | `[]` |
| `_edges_cl` | 37 | `[]` |

</details>

<details><summary>methods</summary>

- `setup(g)`
- `_viewer()`
- `rebuild(t)`
- `accent(team)`
- `_draw_all(t, who)`
- `_collect(t, who, c, runs_seen, fills, edges)`
- `_sig_of(t, who)`
- `_draw_kept(t, who)`
- `_group(meta)`
- `_site_node(meta)`
- `_site_size(o)`
- `_tri(a, b, c, col)`
- `_quad(a, b, c, d, col)`
- `_rect_fill(r, done, col)`
- `_rect_edges(r, open, col)`
- `_normals(pts)`
- `_band(pts, nrm, off0, off1, col)`
- `_section_fill(s, k, done, col, fills)`
- `_line_plan(t, c, done, col, fills, edges)`
- `_ribbon_edges(pts, hw, col, cap_a, cap_b)`
- `_closed(s, done, col, fills, edges)`

</details>

### /root/Main/Trench/TrenchMines
class `MultiMeshInstance3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Trench/TrenchMinesFound
class `MultiMeshInstance3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Trench/TankTraps
class `MultiMeshInstance3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Trench/TrenchBody
class `StaticBody3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Trench/TrapLines
class `StaticBody3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Trench/TrapLines/@CollisionShape3D@16748
class `CollisionShape3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Trench/TrapLines/@CollisionShape3D@16749
class `CollisionShape3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Trench/TrapLines/@CollisionShape3D@16750
class `CollisionShape3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Trench/TrapLines/@CollisionShape3D@16751
class `CollisionShape3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Trench/TrapLines/@CollisionShape3D@16752
class `CollisionShape3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Trench/TrapLines/@CollisionShape3D@16753
class `CollisionShape3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Trench/TrapLines/@CollisionShape3D@16754
class `CollisionShape3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Trench/TrapLines/@CollisionShape3D@16755
class `CollisionShape3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Trench/TrapLines/@CollisionShape3D@16756
class `CollisionShape3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Trench/TrapLines/@CollisionShape3D@16757
class `CollisionShape3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Trench/TrapLines/@CollisionShape3D@16758
class `CollisionShape3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Trench/TrapLines/@CollisionShape3D@16759
class `CollisionShape3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Trench/TrapLines/@CollisionShape3D@16760
class `CollisionShape3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Trench/TrapLines/@CollisionShape3D@16761
class `CollisionShape3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Trench/TrapLines/@CollisionShape3D@16762
class `CollisionShape3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Trench/DitchLines
class `StaticBody3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Trench/Ditches
class `Node3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Trench/WireLine_2_1_0
class `MultiMeshInstance3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Trench/WireLine_2_1_3
class `MultiMeshInstance3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Trench/WireLine_3_4_1
class `MultiMeshInstance3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Trench/WireLine_3_4_2
class `MultiMeshInstance3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Trench/WireLine_1_3_0
class `MultiMeshInstance3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Trench/WireLine_1_3_3
class `MultiMeshInstance3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Trench/Nets
class `Node3D` · script `res://scripts/world/run_nets.gd`  
12 properties · 35 methods · signals: none

<details><summary>properties</summary>

| property | type | value at dump |
|---|---|---|
| `tn` | Object | `<Node3D>` |
| `_mis` | Dictionary | `Dict[4]` |
| `_dirty` | Dictionary | `Dict[0]` |
| `_wip` | Object | `<null>` |
| `_wip_sig` | String | `` |
| `_wip_t` | int | `0` |
| `_box` | 7 | `[P: (-136.6501, -232.5565), S: (192.7771, 419.5554)]` |
| `_box_dirty` | bool | `false` |
| `builds` | int | `7` |
| `last_build_us` | int | `8` |
| `worst_build_us` | int | `3618` |
| `total_build_us` | int | `10162` |

</details>

<details><summary>methods</summary>

- `setup(t)`
- `_lines()`
- `_chunk(c)`
- `is_lattice(c)`
- `_has(c)`
- `axis_of(c)`
- `_ax(axis)`
- `front_of(c, axis)`
- `_opts(c, axis)`
- `cloth_y(c, p)`
- `_bounds()`
- `_far(p)`
- `cover_at(p, torn_too)`
- `under(feet)`
- `over(burst)`
- `side_of(burst)`
- `shelters(burst, feet)`
- `torn_by(at, reach)`
- `hides(feet, at)`
- `hit(a, b, at)`
- `changed(c)`
- `changed_all()`
- `_deferred()`
- `owed()`
- `pay()`
- `pay_all()`
- `_style()`
- `_faction(team)`
- `_build_chunk(ck)`
- `_peg_ok(p)`
- `_wip_sig_now()`
- `_wip_owed()`
- `_build_wip()`
- `near(at, reach)`
- `meshes()`

</details>

### /root/Main/Trench/Nets/NetChunk_5_1
class `MeshInstance3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Trench/Nets/NetChunk_3_2
class `MeshInstance3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Trench/Nets/NetChunk_6_8
class `MeshInstance3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Trench/Nets/NetChunk_2_5
class `MeshInstance3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Trench/Rats
class `Node3D` · script `res://scripts/world/trench_rats.gd`  
48 properties · 59 methods · signals: none

<details><summary>properties</summary>

| property | type | value at dump |
|---|---|---|
| `game` | Object | `<Node3D>` |
| `runs` | Object | `<Node3D>` |
| `rats` | Array | `Array[10]` |
| `_b_hole` | 36 | `[(18.8968, -0.963641, -228.5001), (14.947, -0.971576, -233.9` |
| `_b_door` | 36 | `[(19.09265, -1.2, -228.5949), (15.16255, -1.2, -234.0987), (` |
| `_b_nrm` | 35 | `[(-0.900049, 0.435788), (-0.899991, 0.435908), (-0.334445, -` |
| `_b_want` | 30 | `[3, 1, 2, 1, 1, 1, 1, 3, 3, 1, 3, 3, 3, 3, 2, 1, 3, 2, 1, 1,` |
| `_b_ready` | 32 | `[0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0,` |
| `_b_chunk` | Array | `Array[31]` |
| `_b_alive` | 29 | `[1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1,` |
| `_b_key` | Dictionary | `Dict[31]` |
| `_door_grid` | Dictionary | `Dict[31]` |
| `_mm` | Object | `<MultiMesh>` |
| `_mmi` | Object | `<MultiMeshInstance3D>` |
| `_holes` | Object | `<MultiMesh>` |
| `_holes_mi` | Object | `<MultiMeshInstance3D>` |
| `_mat` | Object | `<ShaderMaterial>` |
| `_hole_mat` | Object | `<ShaderMaterial>` |
| `_finding_home` | bool | `false` |
| `_rng` | Object | `<RandomNumberGenerator>` |
| `_chunk_seen` | Dictionary | `Dict[9]` |
| `_redo` | Array | `Array[0]` |
| `_redo_at` | int | `0` |
| `_redo_hot` | int | `0` |
| `_scan_at` | float | `76.827` |
| `_rehome_at` | float | `77.608` |
| `_sync_at` | float | `77.133` |
| `_log_at` | float | `0.0` |
| `_holes_due` | float | `inf` |
| `_first_fill` | bool | `false` |
| `_threats` | 38 | `[]` |
| `_food` | 36 | `[]` |
| `_last_pos` | Dictionary | `Dict[0]` |
| `_sound_seen` | Dictionary | `Dict[0]` |
| `_next` | int | `0` |
| `_dirty` | bool | `false` |
| `_buf` | 32 | `[-0.60539942979813, 0.0, -0.91839301586151, -62.103424072265` |
| `plans` | int | `25` |
| `plan_us` | int | `1474` |
| `scares` | int | `0` |
| `heard_n` | int | `0` |
| `uploads` | int | `24` |
| `_stage` | String | `` |
| `_stage_at` | Vector3 | `(inf, inf, inf)` |
| `_stage_t` | float | `0.0` |
| `_stage_every` | float | `7.0` |
| `_stage_zoom` | float | `7.5` |
| `_staged` | bool | `false` |

</details>

<details><summary>methods</summary>

- `now()`
- `setup(g, r, map_seed)`
- `_build_draw()`
- `_find_burrows(first)`
- `_key(p)`
- `_evict(r)`
- `_add_burrow(i, ck, ready_at)`
- `_upload_holes()`
- `_live(b, t)`
- `_rehome(t)`
- `_spare(fx, reach)`
- `_home_on(r, b, t)`
- `_out_already(r, b, t)`
- `_focus()`
- `_view_reach()`
- `_on_screen(p)`
- `_nrm(p)`
- `_tangent(p, side)`
- `_lane_at(p)`
- `_along(p, side, lane, step)`
- `_across(p)`
- `_yaw_of(dir)`
- `_wall_seen(p)`
- `_set_leg(r, from, yaw, t, dur, dist, rise, act, ease)`
- `_stride(pace)`
- `_ease_s(u, ease)`
- `pos_at(r, t)`
- `_run_on(r, t, pace)`
- `_step_to(r, t, to, pace)`
- `_idle(r, t, food)`
- `idle_step()`
- `_decide(r, t)`
- `_decide_in(r, t)`
- `_decide_out(r, t)`
- `_decide_flee(r, t)`
- `_decide_home(r, t)`
- `_hole_along(p, side, reach, t)`
- `_door_near(q, t, r)`
- `_at_door(r, t)`
- `_go_in(r, t)`
- `_nearest_burrow(p)`
- `_scan(t)`
- `_frighten(r, t, from, loud)`
- `_blocked(p, side)`
- `_danger_at(p, extra)`
- `_food_near(p)`
- `heard(at, loud)`
- `_upload()`
- `out_count()`
- `burrow_count()`
- `summary()`
- `_hash2(a, b)`
- `rat_mesh()`
- `_band(idx, a, b, n)`
- `_cap(idx, ring, tip, n)`
- `hole_mesh()`
- `_stage_args()`
- `_process(delta)`
- `_stage_frame()`

</details>

### /root/Main/Trench/Rats/Rats
class `MultiMeshInstance3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Trench/Rats/RatHoles
class `MultiMeshInstance3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Helipads
class `Node3D` · script `res://scripts/world/helipad.gd`  
3 properties · 8 methods · signals: none

<details><summary>properties</summary>

| property | type | value at dump |
|---|---|---|
| `_mats` | Dictionary | `Dict[0]` |
| `pads` | Array | `Array[0]` |
| `spots` | 36 | `[]` |

</details>

<details><summary>methods</summary>

- `mark(at, team)`
- `nearest(to, _team)`
- `move(from, to)`
- `clear()`
- `_material(team)`
- `_shared_tex()`
- `_band(t, lo, hi, soft)`
- `_step(limit, t, soft)`

</details>

### /root/Main/Walls
class `Node3D` · script `res://scripts/world/wall_net.gd`  
4 properties · 28 methods · signals: none

<details><summary>properties</summary>

| property | type | value at dump |
|---|---|---|
| `game` | Object | `<Node3D>` |
| `trench` | Object | `<Node3D>` |
| `segs` | Dictionary | `Dict[0]` |
| `_dirty` | bool | `false` |

</details>

<details><summary>methods</summary>

- `setup(g, t)`
- `has(c)`
- `team_of(c)`
- `target_at(c)`
- `cell_of_body(body)`
- `face_normal(c)`
- `can_place(c)`
- `raise_wall(c, team)`
- `_rebuild_around(c)`
- `_arms(c)`
- `_drawn_arms(c)`
- `_rebuild(c)`
- `_slab(batch, mat, at, size, top, chamfer, from)`
- `_wire_run(batch, mat, start, dir, length, top, _c)`
- `_bracket(batch, mat, mid, d, top)`
- `_spall(batch, mid, arms, h, bite, trim)`
- `_lone_axis(c)`
- `_centre(c)`
- `_volumes(arms, h)`
- `_register(c, s, arms, h)`
- `_drop_boxes(s)`
- `_evict(c)`
- `_rects_near(c)`
- `take_blast(at, radius, power)`
- `_crumble(c)`
- `hits_on(c)`
- `demolish(c)`
- `tally()`

</details>

### /root/Main/Tunnels
class `Node3D` · script `res://scripts/world/tunnel_net.gd`  
34 properties · 106 methods · signals: none

<details><summary>properties</summary>

| property | type | value at dump |
|---|---|---|
| `game` | Object | `<Node3D>` |
| `trench` | Object | `<Node3D>` |
| `cells` | Dictionary | `Dict[0]` |
| `entrances` | Array | `Array[0]` |
| `fixtures` | Dictionary | `Dict[0]` |
| `tmap` | Object | `<Node>` |
| `cover` | Object | `<Node>` |
| `view_below` | bool | `false` |
| `fog` | Object | `<RefCounted>` |
| `dig` | Object | `<RefCounted>` |
| `_mat` | Object | `<null>` |
| `_mat_above` | Object | `<null>` |
| `_cells_node` | Object | `<Node3D>` |
| `_lamps` | Object | `<Node3D>` |
| `_body` | Object | `<StaticBody3D>` |
| `_plate` | Object | `<MeshInstance3D>` |
| `_foot` | Object | `<null>` |
| `_dust` | Object | `<GPUParticles3D>` |
| `_plan` | Object | `<null>` |
| `_plan_hash` | int | `-1` |
| `_tick_t` | float | `0.023819` |
| `_lamp_lights` | Array | `Array[0]` |
| `_lamp_seed` | 32 | `[]` |
| `_cell_mesh` | Dictionary | `Dict[0]` |
| `_cell_shapes` | Dictionary | `Dict[0]` |
| `_lamp_at` | Dictionary | `Dict[0]` |
| `_rubble` | Dictionary | `Dict[0]` |
| `collapsed` | int | `0` |
| `blown` | int | `0` |
| `_lamp_pool` | Array | `Array[0]` |
| `_gutter` | Dictionary | `Dict[0]` |
| `vents` | int | `0` |
| `_spotted_traps` | Dictionary | `Dict[0]` |
| `_traps_dirty` | bool | `true` |

</details>

<details><summary>methods</summary>

- `setup(g, tr)`
- `key_of(c)`
- `is_key(k)`
- `cell_of_key(k)`
- `fixture_key(c)`
- `is_fixture(k)`
- `centre_of(c)`
- `centre_of_key(k)`
- `cell_of(p)`
- `has(c)`
- `staked(c)`
- `below(p)`
- `under_deck(p)`
- `set_river(w)`
- `in_cut(p)`
- `same_storey(a, b)`
- `reaches(at, s)`
- `storey_below(from, at)`
- `apart(a_below, b_below)`
- `fx_layer(at)`
- `relayer(n, layer)`
- `relight(l, layer)`
- `team_of(c)`
- `can_plan(c, team, pending)`
- `can_hold(c)`
- `_joins(c, team, pending)`
- `plan_cell(c, team)`
- `dig_crew()`
- `dig_speed()`
- `shaft_speed()`
- `erase_at(c)`
- `diggable(k)`
- `fixture_anchor(c)`
- `_face_from(c, from)`
- `dig_stand(k, i, from)`
- `dig_focus(k, i, from)`
- `_fourth_side(c, n)`
- `_on_work_finished(k, meta)`
- `open(c, team)`
- `finish_now(c, team)`
- `finish_entrance_now(e)`
- `clear()`
- `sync_entrances()`
- `sync_fixtures()`
- `_make_fixture(c, team, meta)`
- `fixture_error(at, team)`
- `plan_fixture(at, team, meta, work, crew)`
- `finish_fixture_now(f)`
- `fixture_at(c)`
- `dumps_of(team)`
- `quarters_of(team)`
- `aid_posts_of(team)`
- `_make_entrance(team, c, cellar, off, on_trench, toward, landing)`
- `build_entrance(at, team)`
- `build_exit(c, team)`
- `exit_dig_stand(c, i)`
- `exit_dig_focus(c, _i)`
- `dig_from_below(k)`
- `entrance_at(p, team)`
- `entrance_for(c, near)`
- `ladder_for(a, b)`
- `blow_charge(c)`
- `_is_hatch_cell(c)`
- `collapse(list, team, notify)`
- `_make_rubble(c)`
- `_drop_rubble(c)`
- `rubble_count()`
- `in_channel(p, inset)`
- `line_in_channel(a, b, inset)`
- `cell_near(p)`
- `nearest_channel_point(p, inset)`
- `cell_route(a, b)`
- `capacity_for(e)`
- `_distances_from(a)`
- `bounds()`
- `material()`
- `material_above()`
- `hole_material()`
- `push_box(v, n, cl, centre, size, col, kind, basis, kind_cut, inner)`
- `_mesh_of(v, n, cl, mat)`
- `_refresh_cell(c)`
- `_framed_join(c, d)`
- `_drop_cell_nodes(c)`
- `_make_cover_all()`
- `_shape(centre, size)`
- `_lamp(c)`
- `register_light(l)`
- `_pool_lamp(c)`
- `_make_cover(walls, earth)`
- `_make_plate()`
- `_make_dust()`
- `_make_footprints()`
- `_redraw_plan()`
- `set_view(below_now)`
- `_douse()`
- `_notification(what)`
- `_process(delta)`
- `_any_work()`
- `fixture_staked(c)`
- `_level_tick()`
- `blast_below(at, radius)`
- `_gutter_k(i, now)`
- `spring_traps_near(at)`
- `traps_changed()`
- `spotted_traps(team)`
- `first_spotted_trap_on(route, team)`

</details>

### /root/Main/Tunnels/TunnelMap
class `Node` · script `res://scripts/ai/tunnel_map.gd`  
149 properties · 198 methods · signals: none

<details><summary>properties</summary>

| property | type | value at dump |
|---|---|---|
| `net` | Object | `<Node3D>` |
| `_surface` | Object | `<Node>` |
| `last_trap_stop` | bool | `false` |
| `trap_stops` | int | `0` |
| `path_refused` | int | `0` |
| `_route_team` | int | `-1` |
| `N` | int | `84` |
| `CN` | int | `28` |
| `HN` | int | `42` |
| `ORIGIN` | float | `-21.0` |
| `idle_weights` | bool | `false` |
| `_push_row` | Dictionary | `Dict[0]` |
| `_row_hash` | Dictionary | `Dict[0]` |
| `grids` | Dictionary | `Dict[0]` |
| `_active` | Object | `<null>` |
| `mass_pathing` | bool | `false` |
| `water_detours` | bool | `false` |
| `_coarse_grids` | Dictionary | `Dict[0]` |
| `_active_coarse` | Object | `<null>` |
| `_coarse_walkable` | 29 | `[]` |
| `_coarse_rep` | 32 | `[]` |
| `_coarse_links` | 30 | `[]` |
| `_coarse_components` | 30 | `[]` |
| `_active_team` | int | `0` |
| `_coarse_cache` | Dictionary | `Dict[0]` |
| `fine_budget` | int | `3` |
| `veh_budget` | int | `2` |
| `fine_spent_us` | int | `0` |
| `path_fine_worst_us` | int | `0` |
| `path_fine_total_us` | int | `0` |
| `want_exact` | bool | `false` |
| `last_path_deferred` | bool | `false` |
| `last_path_failed` | bool | `false` |
| `last_path_ok` | bool | `false` |
| `last_path_partial` | bool | `false` |
| `path_direct` | int | `0` |
| `path_coarse` | int | `0` |
| `path_cache_hits` | int | `0` |
| `path_fine` | int | `0` |
| `path_local_repair` | int | `0` |
| `path_exact_rescue` | int | `0` |
| `path_defer` | int | `0` |
| `path_coarse_rejects` | int | `0` |
| `path_disconnected` | int | `0` |
| `path_mass_direct` | int | `0` |
| `path_mass_reject` | int | `0` |
| `solid` | 29 | `[]` |
| `veh_solid` | 29 | `[]` |
| `veh_only` | 29 | `[]` |
| `block_mask` | 29 | `[]` |
| `inf_only` | 29 | `[]` |
| `clearance` | 32 | `[]` |
| `_veh_grid` | Object | `<null>` |
| `veh_paths` | int | `0` |
| `veh_fallbacks` | int | `0` |
| `drivable` | float | `0.0` |
| `sight_block` | 29 | `[]` |
| `danger` | Dictionary | `Dict[0]` |
| `hazard` | 32 | `[]` |
| `hazard_owner` | int | `-1` |
| `fire` | Dictionary | `Dict[0]` |
| `defilade` | 29 | `[]` |
| `_bounds` | float | `19.9` |
| `_dirty` | Dictionary | `Dict[0]` |
| `_applied` | Dictionary | `Dict[0]` |
| `_next_push` | Dictionary | `Dict[0]` |
| `_fire_t` | float | `0.0` |
| `_boxes` | Array | `Array[0]` |
| `_danger_seen` | 30 | `[]` |
| `_danger_sweep_id` | int | `0` |
| `_danger_dx` | 30 | `[]` |
| `_danger_dy` | 30 | `[]` |
| `_danger_parent_dx` | 30 | `[]` |
| `_danger_parent_dy` | 30 | `[]` |
| `_danger_weight` | 33 | `[]` |
| `_danger_jobs` | Dictionary | `Dict[0]` |
| `_danger_job_order` | Array | `Array[0]` |
| `_danger_job_cursor` | int | `0` |
| `big` | bool | `false` |
| `_mb_n` | int | `0` |
| `_mb_near` | 29 | `[]` |
| `_sb_n` | int | `0` |
| `_sb_solid` | 29 | `[]` |
| `_sb_tight` | 29 | `[]` |
| `_hier_node` | 30 | `[]` |
| `_hull_node` | 30 | `[]` |
| `build_ms` | Dictionary | `Dict[0]` |
| `path_window` | int | `0` |
| `path_long` | int | `0` |
| `path_partial` | int | `0` |
| `path_leg_fix` | int | `0` |
| `_lanes` | Array | `Array[0]` |
| `box_index` | Object | `<null>` |
| `_comp_alias` | Dictionary | `Dict[0]` |
| `sync_spent_us` | int | `0` |
| `_route_short` | bool | `false` |
| `_fine_cache` | Dictionary | `Dict[0]` |
| `VN` | int | `0` |
| `_hull_graph` | Object | `<null>` |
| `_hull_rep` | 32 | `[]` |
| `_hull_room` | 32 | `[]` |
| `_hull_comp` | 30 | `[]` |
| `_hull_alias` | Dictionary | `Dict[0]` |
| `_hull_next_label` | int | `0` |
| `_hull_refused` | Dictionary | `Dict[0]` |
| `_hull_unreachable` | bool | `false` |
| `_hull_miss` | 21 | `` |
| `_hull_exact_cells` | int | `0` |
| `_hull_exact_reached` | bool | `false` |
| `_hull_partial` | bool | `false` |
| `_hull_refuge` | Dictionary | `Dict[0]` |
| `_hull_relabel_active` | bool | `false` |
| `_hull_relabel_start` | int | `-1` |
| `_hull_relabel_queue` | 30 | `[]` |
| `_hull_relabel_head` | int | `0` |
| `_hull_relabel_mark` | 30 | `[]` |
| `_hull_relabel_pass` | int | `0` |
| `_hull_relabel_us` | int | `0` |
| `_hull_relabel_slices` | int | `0` |
| `hull_route_partial` | int | `0` |
| `hull_relabels` | int | `0` |
| `hull_routes` | int | `0` |
| `hull_route_us` | int | `0` |
| `hull_route_worst_us` | int | `0` |
| `hull_route_misses` | int | `0` |
| `hull_route_refused` | int | `0` |
| `hull_build_ms` | float | `0.0` |
| `hull_exact_n` | int | `0` |
| `hull_exact_us` | int | `0` |
| `hull_exact_worst_us` | int | `0` |
| `_fire_live` | Dictionary | `Dict[0]` |
| `_fire_seen` | Dictionary | `Dict[0]` |
| `_hull_merged` | 29 | `[]` |
| `_hier_merged` | 29 | `[]` |
| `_hier_bn` | int | `0` |
| `_nonunit` | Dictionary | `Dict[0]` |
| `_danger_touch` | Dictionary | `Dict[0]` |
| `_danger_spare` | Dictionary | `Dict[0]` |
| `_danger_spare_touch` | Dictionary | `Dict[0]` |
| `_hazard_live` | 30 | `[]` |
| `_hazard_seen` | 29 | `[]` |
| `_wmark` | 30 | `[]` |
| `_wmark_id` | int | `0` |
| `_big_pass` | Dictionary | `Dict[0]` |
| `_big_pass_team` | int | `-1` |
| `_win` | Object | `<null>` |
| `_win_veh` | Object | `<null>` |
| `_win_partial` | bool | `false` |
| `win_us` | 30 | `[0, 0, 0, 0]` |

</details>

<details><summary>methods</summary>

- `setup(n, surface)`
- `_sync()`
- `find_path_team(from, to, team)`
- `floor_clear(p, r)`
- `line_clear(a, b, r, legs)`
- `leg_floor(p, r)`
- `cell_for(p)`
- `floor_near(p, c, toward)`
- `off_walls(p, r, c)`
- `_refuse(out)`
- `find_path(from, to)`
- `_find_path_old(from, to)`
- `walk_clear(a, b)`
- `sight_clear(a, b)`
- `is_solid_world(p)`
- `nearest_free(p)`
- `covers(p)`
- `exposure_at(_team, _p)`
- `route_risk(_team, _a, _b)`
- `fire_at_point(_team, _p)`
- `apply_weights(_team)`
- `update_danger(_team, _threats, _focus)`
- `queue_danger_update(_team, _threats, _focus)`
- `stamp_fire(_team, _at, _weight)`
- `stamp_hazard(_p, _w, _radius)`
- `clear_hazard(_owner)`
- `_notification(what)`
- `hier_kept()`
- `build(boxes, bounds, carve, block)`
- `release_step()`
- `_build_vehicle_grid()`
- `_block(r, clip)`
- `close_to_hulls(r)`
- `_block_veh(r, clip)`
- `_block_band(pts, clip)`
- `_block_cliff(pts, hw, clip, hws, lanes)`
- `_ramp_lanes(block)`
- `_lanes_near(lanes, rect)`
- `_in_lanes(c, lanes)`
- `_block_oriented(at, basis, size)`
- `_oriented_bounds(at, basis, size)`
- `carve_lane(a, b, hw)`
- `shut_lane(a, b, hw)`
- `_carve(r)`
- `_spine(centre)`
- `_carve_spine(r)`
- `_rebuild_vehicle_region(i0, j0, i1, j1)`
- `open_rects(rects, boxes)`
- `_still_solid(p, boxes, r)`
- `_breach_boxes(boxes, lo, hi, padding, sight)`
- `dig_update(boxes, carve, region, block, veh)`
- `rebuild_vehicle_patch(region)`
- `_open_sight(rects, boxes)`
- `_still_blocks_sight(p, boxes)`
- `_grid_for(team)`
- `prepare_mass_pathing(_teams)`
- `_coarse_id(c)`
- `_ensure_coarse_topology()`
- `_build_coarse_components()`
- `_comp_root(label)`
- `_comp_of(id)`
- `open_hierarchy_region(centre, radius)`
- `_coarse_connected(aid, bid)`
- `_coarse_link_live(aid, bid, a, b)`
- `_merge_components(aid, bid)`
- `_coarse_union_root(parent, at)`
- `_coarse_grid_for(team)`
- `_set_hierarchy_field_weight(ci, cj, weight)`
- `_stamp_solid(c, s)`
- `_stamp_sight(c, s)`
- `fine_to_world(i, j)`
- `world_to_fine(p)`
- `world_to_coarse(p)`
- `coarse_to_world(i, j)`
- `world_to_hier(p)`
- `hier_to_world(i, j)`
- `_hier_rep_for(i, j)`
- `covers(p)`
- `is_solid_world(p)`
- `nearest_free(p)`
- `_via_the_ways(from, to, first)`
- `find_path(from, to)`
- `_buried(to)`
- `_find_path_inner(from, to)`
- `fine_key(a, b)`
- `fine_key_10(a, b)`
- `_fine_key(a, b)`
- `_find_fine_path(from, to)`
- `search_half(a, b, wide)`
- `_bound_search(a, b, grid, blocked, wide)`
- `_close_cell(grid, blocked, x, y, closed)`
- `_release_bound(closed, grid)`
- `_find_fine_path_uncached(from, to)`
- `_nearest_free_coarse(p)`
- `_coarse_cache_key(a, b)`
- `warm_coarse()`
- `warm_grids(teams)`
- `coarse_route(from, to, _team)`
- `led_length(from, to)`
- `sight_clear(a, b)`
- `_find_coarse_path(from, to)`
- `_sidestep(a, b)`
- `path_telemetry()`
- `is_vehicle_blocked(p)`
- `use_vehicle_grid()`
- `use_hull_hierarchy()`
- `room_at(p)`
- `drive_clear(a, b)`
- `_hull_line_clear(ax, az, bx, bz)`
- `_hull_line_room(ax, az, bx, bz, need)`
- `drive_reach(from, dir, max_d)`
- `nearest_free_vehicle(p)`
- `hull_route_line()`
- `_road_field()`
- `hull_road_k(x, z)`
- `_hull_block_spot(bi, bj)`
- `hull_road_weights()`
- `_build_hull_hierarchy()`
- `_hull_place(g, ci, cj)`
- `_hull_link_ok(a, b)`
- `_hull_comp_of(id)`
- `_rebuild_hull_region(i0, j0, i1, j1)`
- `_hull_entry(p, spots, radii)`
- `_hull_nearest_in(p, comp)`
- `_find_hull_route(start, goal)`
- `_road_marks(flat)`
- `_road_pull_ok(road, on_road, at, j, ax, az, flat)`
- `_hull_pull(start, flat)`
- `hull_route_round(from, to, spots, radii)`
- `_in_spots(x, z, spots, radii)`
- `find_vehicle_path(from, to)`
- `_find_vehicle_path_exact(from, to, start, goal, wide)`
- `_probe_hull_print(from, to, start, goal, hier_us, ex_us, exact, wide)`
- `_probe_hull_rescue(from, to, start, goal, hier_us)`
- `_probe_hull_weights(a, b)`
- `_hull_relabel_begin(from)`
- `hull_relabel_due()`
- `_hull_merged_at(id)`
- `step_hull_relabel(budget_us)`
- `walk_clear(a, b)`
- `update_danger(team, threats, focus)`
- `queue_danger_update(team, threats, focus)`
- `step_danger_updates(max_threats, budget_us)`
- `pending_danger_threats()`
- `_empty_danger_field()`
- `_commit_danger(team, field)`
- `_remove_danger_job(team)`
- `_accumulate_danger_threat(field, tc)`
- `_ensure_danger_stencil()`
- `_unique_threat_cells(threats, focus)`
- `stamp_fire(team, at, weight)`
- `decay_fire(delta)`
- `fire_at_point(team, p)`
- `route_risk(team, a, b)`
- `apply_weights(team)`
- `_push_due(team)`
- `_push_rows(team, j0, j1)`
- `idle_push_weights(budget_us)`
- `stamp_hazard(p, w, radius)`
- `clear_hazard(owner)`
- `clear_defilade()`
- `stamp_defilade(p)`
- `stamp_defilade_cells(cells)`
- `exposure_at(team, p)`
- `_coarse_clear(a, b)`
- `_reset_big()`
- `_mark(i0, j0, i1, j1)`
- `_init_solid_big()`
- `_near_runs()`
- `_build_vehicle_grid_big()`
- `_union(parent, a, b)`
- `_hull_pid(id)`
- `_build_hull_hierarchy_big(t0)`
- `_split_hull_block(bi, bj)`
- `_hier_pid(id)`
- `_hier_block_merged(bi, bj)`
- `_ensure_coarse_topology_big()`
- `_split_hier_blocks(i0, j0, i1, j1)`
- `_danger_buffer(team)`
- `_accumulate_danger_threat_big(field, touch, tc)`
- `_commit_danger_big(team, field, touch)`
- `_push_weights_big(team)`
- `_idle_push_big(deadline_us)`
- `_big_pass_start(team)`
- `_big_pass_step(team, deadline_us)`
- `_window_grid(veh)`
- `_window_rect(a, b, half)`
- `_load_window(g, rect, blocked)`
- `_weight_window(g, rect, team)`
- `_weight_window_inner(g, rect, team)`
- `_room_window(g, rect)`
- `window_raw_path(a, b, team, half)`
- `_big_half(a, b, wide)`
- `_window_fine(a, b)`
- `_toward(a, b)`
- `_window_hull(a, b, wide)`
- `_find_big(from, to)`
- `_leg_fix(from, pts, idx)`

</details>

### /root/Main/Tunnels/TunnelCover
class `Node` · script `res://scripts/ai/cover_system.gd`  
21 properties · 30 methods · signals: none

<details><summary>properties</summary>

| property | type | value at dump |
|---|---|---|
| `points` | Array | `Array[0]` |
| `moving` | Array | `Array[0]` |
| `_solids` | Array | `Array[0]` |
| `_solid_at` | Dictionary | `Dict[0]` |
| `_solid_at_n` | int | `0` |
| `_bounds` | float | `300.0` |
| `_bins` | Dictionary | `Dict[0]` |
| `_cur_box` | int | `-1` |
| `_cur_window` | Vector3 | `(0.0, 0.0, 0.0)` |
| `_scope` | Array | `Array[0]` |
| `_scoped` | bool | `false` |
| `_of_box` | Dictionary | `Dict[0]` |
| `_scope_grid` | Dictionary | `Dict[0]` |
| `_scope_grid_ok` | bool | `true` |
| `_trench_solids` | Array | `Array[0]` |
| `_solid_bins` | Dictionary | `Dict[0]` |
| `_solid_bins_ok` | bool | `true` |
| `_dug_at` | int | `-1` |
| `_dug_list` | Array | `Array[0]` |
| `_dug_prev` | Object | `<null>` |
| `_binned` | int | `0` |

</details>

<details><summary>methods</summary>

- `generate(boxes, bounds, extra, extra_points, sliced)`
- `rebuild_boxes(all_boxes, ids)`
- `_take_out(p)`
- `_grid_add(s)`
- `_scope_build()`
- `set_solids(hit)`
- `_set_solid(s, b)`
- `_generate_for_box(b)`
- `_tree_slot(b)`
- `add_static(pts)`
- `remove_static(pts)`
- `_try_add(pos, normal, kind, lean, hw, top, edge, thick, standoff)`
- `_blocked(p)`
- `_bin_solids()`
- `_scope_to(hit)`
- `_scope_within(list, zone)`
- `_dedupe()`
- `update_trench(boxes, pts)`
- `_unbin_all(list)`
- `_old_refile()`
- `_index()`
- `_bin_key(p)`
- `_bin(p)`
- `_unbin(p)`
- `_reindex_solids()`
- `near(at, radius, team)`
- `attach(who, slots, team)`
- `detach(who)`
- `release_all_for(who)`
- `_now()`

</details>

### /root/Main/Tunnels/Cells
class `Node3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Tunnels/Lamps
class `Node3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Tunnels/TunnelBody
class `StaticBody3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Tunnels/Plate
class `MeshInstance3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Tunnels/Dust
class `GPUParticles3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/RoofView
class `Node` · script `res://scripts/ui/roof_view.gd`  
21 properties · 29 methods · signals: none

<details><summary>properties</summary>

| property | type | value at dump |
|---|---|---|
| `watcher` | int | `0` |
| `game` | Object | `<Node3D>` |
| `_resting` | Dictionary | `Dict[0]` |
| `_seen` | Dictionary | `Dict[0]` |
| `_clock` | float | `8.33333333333331` |
| `_seen_arena` | Object | `<Node3D>` |
| `_ranked` | Dictionary | `Dict[0]` |
| `_ghost` | Object | `<RefCounted>` |
| `_pins` | Dictionary | `Dict[0]` |
| `_kept` | Dictionary | `Dict[0]` |
| `old_pass` | bool | `false` |
| `_grid` | Dictionary | `Dict[70]` |
| `_order` | Dictionary | `Dict[29]` |
| `_grid_n` | int | `29` |
| `_grid_first` | Object | `<RefCounted>` |
| `_grid_last` | Object | `<RefCounted>` |
| `_live` | Dictionary | `Dict[0]` |
| `_low` | Dictionary | `Dict[0]` |
| `_xrayed` | Dictionary | `Dict[0]` |
| `_roofless` | Dictionary | `Dict[0]` |
| `_line_tick` | int | `0` |

</details>

<details><summary>methods</summary>

- `setup(g)`
- `deck_house(b)`
- `_opens(b)`
- `roof_over_upper(b)`
- `pin(b)`
- `unpin(b)`
- `shut(b)`
- `kept(b)`
- `pinned(b)`
- `update(delta)`
- `_update_all(delta)`
- `_step(b, in_it, delta)`
- `_index()`
- `_reset_index()`
- `set_alpha(m, alpha)`
- `set_ghost(m, pair, alpha)`
- `_roof_materials(b)`
- `_collect(n, out, seen)`
- `_rank(b)`
- `_set_roof_part_alpha(part, alpha, b)`
- `_set_surface_alpha_own(mesh, alpha)`
- `_update_xray()`
- `_update_xray_live()`
- `_xray_one(s, b)`
- `_tint(s)`
- `_line_pass()`
- `open_now()`
- `is_open(b)`
- `roofless_now()`

</details>

### /root/Main/CollapseFX
class `Node3D` · script `res://scripts/fx/collapse_fx.gd`  
4 properties · 19 methods · signals: none

<details><summary>properties</summary>

| property | type | value at dump |
|---|---|---|
| `_falls` | Array | `Array[0]` |
| `_shivers` | Array | `Array[0]` |
| `_sinks` | Array | `Array[0]` |
| `_fallers` | Array | `Array[0]` |

</details>

<details><summary>methods</summary>

- `_ready()`
- `shake(nodes, origin, reach)`
- `_box(n)`
- `unshake(sh, keep)`
- `burst(area, y, count, span, mat, rng, up, out, floor_y, wave_from, wave_reach, wave_span, flat_shards, bias, unit_mesh)`
- `_fracture_shard_mesh()`
- `_shard_tri(st, a, b, c, normal)`
- `busy()`
- `drop(nodes, at, floor_y, toward)`
- `_process(delta)`
- `_tick_sinks(delta)`
- `_gone(n)`
- `_fall(n, sk)`
- `_unbody(n)`
- `_tick_fallers(delta)`
- `_tick_shivers(delta)`
- `_tick_falls(delta)`
- `_integrate(f, delta)`
- `_write(f)`

</details>

### /root/Main/CollapseFX/BlastDebris
class `Node3D` · script `res://scripts/fx/blast_debris.gd`  
32 properties · 56 methods · signals: none

<details><summary>properties</summary>

| property | type | value at dump |
|---|---|---|
| `record` | bool | `false` |
| `recorded` | 32 | `[]` |
| `recorded_tag` | 29 | `[]` |
| `dry` | bool | `false` |
| `game` | Object | `<Node3D>` |
| `_tmat` | Object | `<ShaderMaterial>` |
| `_pages` | Array | `Array[3]` |
| `_fill` | Array | `Array[3]` |
| `_until` | Array | `Array[3]` |
| `_ringing` | Array | `Array[3]` |
| `_box` | Array | `Array[3]` |
| `_page` | 30 | `[0, 0, 0]` |
| `_tpages` | Array | `Array[40]` |
| `_tfill` | 30 | `[0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,` |
| `_tuntil` | 33 | `[-1.0, -1.0, -1.0, -1.0, -1.0, -1.0, -1.0, -1.0, -1.0, -1.0,` |
| `_tringing` | 29 | `[0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,` |
| `_tpage` | int | `-1` |
| `_jobs` | Array | `Array[0]` |
| `_rng` | Object | `<RandomNumberGenerator>` |
| `_ray` | Object | `<PhysicsRayQueryParameters3D>` |
| `_wall_cols` | Dictionary | `Dict[0]` |
| `_puffs` | Array | `Array[0]` |
| `_puff_next` | float | `inf` |
| `_s_tl` | float | `0.0` |
| `_s_n` | Vector3 | `(0.0, 1.0, 0.0)` |
| `_s_live` | bool | `true` |
| `_s_sink` | float | `-1.0` |
| `_t_vel` | Vector3 | `(0.0, 0.0, 0.0)` |
| `_t_air` | int | `0` |
| `_t_tag` | int | `0` |
| `_t_edge` | bool | `false` |
| `_in_room` | bool | `false` |

</details>

<details><summary>methods</summary>

- `tag_of(i)`
- `_arg_f(key, fallback)`
- `now()`
- `of(g)`
- `on_blast(g, at, gy, n, size, kind, shock, spray, seat, room)`
- `_ready()`
- `_exit_tree()`
- `material()`
- `_trail_material()`
- `puffs()`
- `_set_scene(snow, wind, dust)`
- `prewarm_resources()`
- `burst(at, gy, n, size, kind, shock, spray, seat, room)`
- `_role()`
- `_power(kind, size, shock)`
- `_scene()`
- `_in_view(c, r)`
- `_scan(at, gy, n, size, kind, shock, seat)`
- `_ground(out, at, gy, kind, size, shock, share)`
- `_tracked(kind)`
- `_desert()`
- `_wall_colour(house, at)`
- `_claim_trails(ground, view, far)`
- `lay(shape, at, yaw, size, tint, style, heat, flip)`
- `owed()`
- `drain(budget_us)`
- `_build(j)`
- `_ground_under(j)`
- `_deal(j, i, space)`
- `_tame(j, i, at, vel, k0, clr, hero, rogue, sa, sb)`
- `_room(at, d, half)`
- `_lies_out(at, vel, k, floor_h, sa, sb)`
- `_in_map(j, at, vel, k, sa, sb)`
- `_hash01(a, b, c)`
- `_size_of(shape)`
- `_lay_trail(j, shape, scale, at, vel, tl, kind, heat, amount, sink, body, fire, air)`
- `_slices(at, vel, k, fly, rests, w0, grow, lin, hang)`
- `_trail_page(j, vel)`
- `_spark(j, i)`
- `_write_trail(j, p, at, vel, r1, r2, cd, lasts)`
- `_claim(fam)`
- `_expire(fam, page)`
- `_expire_trails(page)`
- `_land_puffs()`
- `_men_near(at)`
- `_strike_test(j, shape, scale, at, vel, k, tl)`
- `_strike(s_obj, at, v_imp, weight, reach)`
- `_solve(space, j, at, vel, k, clr, hero, sa, sb)`
- `_on_thing(j, p)`
- `_push_off(space, p, half)`
- `_land_time(y0, vy0, k, floor_h)`
- `_fly(at, vel, k, t)`
- `_vel_at(vel, k, t)`
- `_path(p0, v0, k, tl, bnc, keep, skid, t)`
- `chain()`
- `kit()`

</details>

### /root/Main/CollapseFX/BlastDebris/Pieces0_0
class `MultiMeshInstance3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/CollapseFX/BlastDebris/Pieces0_1
class `MultiMeshInstance3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/CollapseFX/BlastDebris/Pieces0_2
class `MultiMeshInstance3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/CollapseFX/BlastDebris/Pieces0_3
class `MultiMeshInstance3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/CollapseFX/BlastDebris/Pieces0_4
class `MultiMeshInstance3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/CollapseFX/BlastDebris/Pieces1_0
class `MultiMeshInstance3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/CollapseFX/BlastDebris/Pieces1_1
class `MultiMeshInstance3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/CollapseFX/BlastDebris/Pieces1_2
class `MultiMeshInstance3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/CollapseFX/BlastDebris/Pieces1_3
class `MultiMeshInstance3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/CollapseFX/BlastDebris/Pieces1_4
class `MultiMeshInstance3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/CollapseFX/BlastDebris/Pieces2_0
class `MultiMeshInstance3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/CollapseFX/BlastDebris/Pieces2_1
class `MultiMeshInstance3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/CollapseFX/BlastDebris/Pieces2_2
class `MultiMeshInstance3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/CollapseFX/BlastDebris/Pieces2_3
class `MultiMeshInstance3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/CollapseFX/BlastDebris/Pieces2_4
class `MultiMeshInstance3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/CollapseFX/BlastDebris/Trails0
class `MultiMeshInstance3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/CollapseFX/BlastDebris/Trails1
class `MultiMeshInstance3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/CollapseFX/BlastDebris/Trails2
class `MultiMeshInstance3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/CollapseFX/BlastDebris/Trails3
class `MultiMeshInstance3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/CollapseFX/BlastDebris/Trails4
class `MultiMeshInstance3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/CollapseFX/BlastDebris/Trails5
class `MultiMeshInstance3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/CollapseFX/BlastDebris/Trails6
class `MultiMeshInstance3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/CollapseFX/BlastDebris/Trails7
class `MultiMeshInstance3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/CollapseFX/BlastDebris/Trails8
class `MultiMeshInstance3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/CollapseFX/BlastDebris/Trails9
class `MultiMeshInstance3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/CollapseFX/BlastDebris/Trails10
class `MultiMeshInstance3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/CollapseFX/BlastDebris/Trails11
class `MultiMeshInstance3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/CollapseFX/BlastDebris/Trails12
class `MultiMeshInstance3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/CollapseFX/BlastDebris/Trails13
class `MultiMeshInstance3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/CollapseFX/BlastDebris/Trails14
class `MultiMeshInstance3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/CollapseFX/BlastDebris/Trails15
class `MultiMeshInstance3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/CollapseFX/BlastDebris/Trails16
class `MultiMeshInstance3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/CollapseFX/BlastDebris/Trails17
class `MultiMeshInstance3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/CollapseFX/BlastDebris/Trails18
class `MultiMeshInstance3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/CollapseFX/BlastDebris/Trails19
class `MultiMeshInstance3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/CollapseFX/BlastDebris/Trails20
class `MultiMeshInstance3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/CollapseFX/BlastDebris/Trails21
class `MultiMeshInstance3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/CollapseFX/BlastDebris/Trails22
class `MultiMeshInstance3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/CollapseFX/BlastDebris/Trails23
class `MultiMeshInstance3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/CollapseFX/BlastDebris/Trails24
class `MultiMeshInstance3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/CollapseFX/BlastDebris/Trails25
class `MultiMeshInstance3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/CollapseFX/BlastDebris/Trails26
class `MultiMeshInstance3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/CollapseFX/BlastDebris/Trails27
class `MultiMeshInstance3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/CollapseFX/BlastDebris/Trails28
class `MultiMeshInstance3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/CollapseFX/BlastDebris/Trails29
class `MultiMeshInstance3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/CollapseFX/BlastDebris/Trails30
class `MultiMeshInstance3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/CollapseFX/BlastDebris/Trails31
class `MultiMeshInstance3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/CollapseFX/BlastDebris/Trails32
class `MultiMeshInstance3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/CollapseFX/BlastDebris/Trails33
class `MultiMeshInstance3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/CollapseFX/BlastDebris/Trails34
class `MultiMeshInstance3D` · script `-`  
0 properties · 0 methods · signals: none

### None
class `None` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Snowfall
class `Node3D` · script `res://scripts/fx/snowfall.gd`  
10 properties · 12 methods · signals: none

<details><summary>properties</summary>

| property | type | value at dump |
|---|---|---|
| `wind` | Vector2 | `(-1.423609, 2.209009)` |
| `size_scale` | float | `1.0` |
| `density` | float | `1.0` |
| `speed` | float | `1.0` |
| `alpha` | float | `1.0` |
| `_near` | Object | `<GPUParticles3D>` |
| `_haze` | Object | `<GPUParticles3D>` |
| `_layers` | Array | `Array[2]` |
| `_at` | Vector3 | `(-108.0, 0.0, -252.0)` |
| `_reach` | float | `53.0010586084972` |

</details>

<details><summary>methods</summary>

- `setup(preset)`
- `follow(at, view_m)`
- `set_size(k)`
- `set_density(k)`
- `set_speed(k)`
- `set_alpha(k)`
- `_apply(restart)`
- `take_wind()`
- `set_tint(k)`
- `set_falling(on)`
- `_layer(n, fall, size, a0, depth_off)`
- `_flake_texture()`

</details>

### /root/Main/Snowfall/Flakes2477
class `GPUParticles3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Snowfall/Flakes7429
class `GPUParticles3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Supply
class `Node` · script `res://scripts/logistics/supply_net.gd`  
79 properties · 316 methods · signals: supply_changed, bought, fob_built, fob_lost, fob_captured, delivered, ammo_truck_delivered, radar_called, tank_called, main_lorry_made, crossings_changed, base_relinked, site_called_off, manpower_changed, town_taken, lorry_lost

<details><summary>properties</summary>

| property | type | value at dump |
|---|---|---|
| `game` | Object | `<Node3D>` |
| `cfg` | Object | `<RefCounted>` |
| `supply` | Array | `Array[2]` |
| `gates` | Array | `Array[2]` |
| `fobs` | Array | `Array[2]` |
| `posts` | Array | `Array[0]` |
| `facilities` | Array | `Array[1]` |
| `links` | Dictionary | `Dict[2]` |
| `_live` | Dictionary | `Dict[2]` |
| `_runs` | Dictionary | `Dict[2]` |
| `_going_home` | Array | `Array[0]` |
| `extra_trucks` | 30 | `[0, 2]` |
| `_lost_own` | Dictionary | `Dict[0]` |
| `_main_fob` | Dictionary | `Dict[2]` |
| `_main_lorry_due` | Dictionary | `Dict[0]` |
| `link_to_gate` | bool | `false` |
| `main_lorries_made` | int | `0` |
| `_t` | float | `0.06666666666667` |
| `_base_roads` | int | `414` |
| `_gate_roads` | Array | `Array[8]` |
| `_cut_sections` | int | `0` |
| `_wrecks` | Array | `Array[0]` |
| `_tally` | Object | `<CanvasLayer>` |
| `_had_base` | Dictionary | `Dict[2]` |
| `river` | Object | `<null>` |
| `rock_roads` | Object | `<null>` |
| `_cross_sig` | String | `` |
| `_cross_t` | float | `0.0` |
| `rerouted` | int | `0` |
| `cut_by_water` | int | `0` |
| `_rg_pts` | 35 | `[(-283.6431, -99.76328), (-256.3225, -112.1563), (-229.1613,` |
| `_rg_adj` | Array | `Array[417]` |
| `_rg_built` | bool | `true` |
| `_road_cost` | float | `inf` |
| `_route_flat` | Dictionary | `Dict[0]` |
| `_haul_len` | Dictionary | `Dict[1]` |
| `strikes` | Dictionary | `Dict[0]` |
| `nukes` | Dictionary | `Dict[0]` |
| `_prod_frame` | int | `2765` |
| `_prod_counts` | Dictionary | `Dict[1]` |
| `spurs` | int | `0` |
| `_road_owed` | Dictionary | `Dict[0]` |
| `roads_retried` | int | `0` |
| `relinked` | int | `0` |
| `sites_called_off` | int | `0` |
| `_fob_trucks` | Dictionary | `Dict[1]` |
| `_fob_ammo` | Dictionary | `Dict[0]` |
| `_digger_paid` | Dictionary | `Dict[0]` |
| `_digger_force` | Dictionary | `Dict[0]` |
| `_ammo_paid` | Dictionary | `Dict[0]` |
| `_ammo_force` | Dictionary | `Dict[0]` |
| `_calls` | Dictionary | `Dict[0]` |
| `_arriving` | Dictionary | `Dict[0]` |
| `_joiner_calls` | Dictionary | `Dict[0]` |
| `_last_radar_spot` | Dictionary | `Dict[0]` |
| `fsupply` | Dictionary | `Dict[0]` |
| `fmen` | Dictionary | `Dict[0]` |
| `camp_purses` | Dictionary | `Dict[0]` |
| `camp_men` | Dictionary | `Dict[0]` |
| `camp_spent` | Dictionary | `Dict[0]` |
| `camp_men_spent` | Dictionary | `Dict[0]` |
| `earned` | Dictionary | `Dict[0]` |
| `manpower` | Array | `Array[2]` |
| `men_lost` | Dictionary | `Dict[0]` |
| `men_bought` | Dictionary | `Dict[0]` |
| `men_back` | Dictionary | `Dict[0]` |
| `points` | Object | `<Node>` |
| `rts_conquest` | Object | `<Node>` |
| `_posted` | Dictionary | `Dict[0]` |
| `_posted_f` | int | `-1` |
| `unit_buys` | Dictionary | `Dict[0]` |
| `shared_buys` | Dictionary | `Dict[0]` |
| `_unit_turn` | Dictionary | `Dict[0]` |
| `towns` | Array | `Array[1]` |
| `town_seconds` | Dictionary | `Dict[0]` |
| `_own_free` | Dictionary | `Dict[0]` |
| `lorry_refunds` | int | `0` |
| `lorry_refunded` | float | `0.0` |
| `lorries_lost_total` | int | `0` |

</details>

<details><summary>methods</summary>

- `rule_on(flag)`
- `had_base(team)`
- `since_tick()`
- `_hud_text()`
- `_ours()`
- `announce(at, rows)`
- `setup(g)`
- `survival_rules()`
- `campaign_rules()`
- `hunt_rules()`
- `_dry_gate(gate, out)`
- `_campaign_rear(t)`
- `_lay_gate_roads()`
- `_road_between(from, to, width)`
- `_bowed(from, to, width, houses, dry, flat)`
- `_route(from, to, depth, houses)`
- `_road_graph()`
- `_rg_vertex(index, p)`
- `_rg_near(p, bx)`
- `_road_way(from, to, bx)`
- `_route_across(from, to, _depth, houses)`
- `_no_route(from, to, houses)`
- `_obstacles(from, to)`
- `_square(at, side)`
- `_hits(from, to, bx)`
- `_unpack(houses)`
- `_first_hit(from, to, houses)`
- `_in_any(p, houses)`
- `_grade(roads, skip, owe)`
- `_grade_run(roads, skip, owe)`
- `_regrade(cleared)`
- `_owe_regrade(cleared, owe)`
- `_patches(feet)`
- `_publish_roads(roads, owe)`
- `_pay_road()`
- `off_road(p, pad)`
- `off_supply_road(p, pad)`
- `rect_clear_of_supply_roads(rect, pad)`
- `road_words()`
- `haul_path(f)`
- `_haul_home(f)`
- `_append_road_points(into, roads)`
- `min_spacing()`
- `spacing_raw()`
- `enemy_spacing()`
- `own_depot_clear()`
- `own_spacing()`
- `start_lane()`
- `placement_error(at, team, own_rule, ignore_cap)`
- `_on_trench(rect)`
- `rock_error(at, ground)`
- `_forget_tops()`
- `_road_up_error(at, team)`
- `ground_y(at)`
- `base_ground(at, team)`
- `_has_base(team)`
- `can_place(at, team, own_rule)`
- `base_cap()`
- `_zone_limit()`
- `at_base_cap(team)`
- `cap_words(team)`
- `bases_counted(team)`
- `men_near(at, team, r)`
- `nearest_man(at, team, enough)`
- `digger_stakes(team)`
- `can_stake(s, team)`
- `stakers(team)`
- `stake_error(at, team)`
- `area_value(at)`
- `delivery_base(f)`
- `delivery_game(f)`
- `haul_length(f)`
- `haul_k_at(metres)`
- `haul_near_k_at(metres)`
- `haul_k(f)`
- `rate_at(at, team, guess)`
- `delivery_value(f)`
- `delivery_load(f)`
- `ammo_load()`
- `run_secs(metres)`
- `ammo_haul_k_at(metres)`
- `ammo_for(f)`
- `fob_cost()`
- `fob_price_at(team, at)`
- `fob_price(team)`
- `fobs_owned(team)`
- `build_facility(at, team, kind)`
- `on_facility_lost(f)`
- `_on_produced(who, kind, unit)`
- `_produce(who, kind, unit)`
- `strikes_ready(team)`
- `stock_strike(team, n)`
- `take_strike(team)`
- `nukes_ready(team)`
- `stock_nuke(team, n)`
- `take_nuke(team)`
- `nuke_pending(team)`
- `scud_over_cap(team)`
- `hinds_over_pads(team, force)`
- `aircraft_unit(u)`
- `train_at(team, at, unit, cost)`
- `train(team, kind, unit, cost, below, want)`
- `cancel_unit(team, t)`
- `_rfind_mine(p, unit, mine)`
- `_cancel_call(team, kind, t)`
- `_cancel_ammo_truck(team)`
- `producer(team, kind, need_room, below, prefer_force, own_only, want)`
- `_pad_taken(f)`
- `shed_force(team, layer_force)`
- `ally_force(team, force)`
- `allies_apart(team)`
- `counts_for(bf, mine)`
- `own_base_error(team, f, force)`
- `quarters(team)`
- `adopt_quarters(q)`
- `researched(team, force)`
- `tech_open(team, force)`
- `radar_feed(team, force)`
- `facility_count(team, kind, force)`
- `prod_sheds(team)`
- `price_factor(team)`
- `unit_price(team, tool)`
- `speed_factor(team, kind)`
- `cycle_of(team, kind)`
- `prod_note(team)`
- `build_fob(at, team, own_rule)`
- `dug_hosts()`
- `build_post(at, team)`
- `build_outpost(at, team, front, base, found)`
- `outpost_error(at, team)`
- `_ring_points(at, r)`
- `post_error(at, team)`
- `_nearest_node(at, team, skip)`
- `_haul_now(f)`
- `_spur_for(f, entrance, parent)`
- `_road_fallbacks(f, parent)`
- `on_fob_built(f, owe)`
- `has_road(f)`
- `no_road(f)`
- `_house_road(f, parent)`
- `_tick_road_retry(step)`
- `relink_orphans(f)`
- `relink_reach()`
- `_nearest_live(at, team, skip, guess)`
- `_relink_base(f, publish, owe)`
- `_mend_near(f, owe)`
- `_river_road(from, to, width, obs)`
- `_grid_road(rr, from, to, width, obs)`
- `_painted(roads)`
- `_land_runs(roads)`
- `_crossings_of(roads)`
- `_crossings_ok(link)`
- `_wet_cut(link)`
- `_apron_at(at, team)`
- `_way(from, to)`
- `_way_guess(from, to, tips)`
- `_nearest_by_road(at, team, skip, live_only, guess)`
- `_chain_order()`
- `on_crossings_changed()`
- `water_cut_bases(team)`
- `lay_tank_bridge(at, axis, team, army)`
- `_crossing_opened(was, now)`
- `_reroute(f, shorter_only)`
- `_length_of(roads)`
- `_divert_lorries()`
- `_drives_on(f, truck)`
- `_way_back(v, f, inbound)`
- `_route_cut(pts, skip)`
- `_claim_ground(f)`
- `call_off_site(o)`
- `_stand_down(o)`
- `_new_run(slot)`
- `fob_count(team, force)`
- `force_used(team)`
- `force_cap(team)`
- `has_force_room(team, weight)`
- `truck_cap(team)`
- `extra_lorries()`
- `trucks_bought(team)`
- `fob_trucks(f)`
- `lorries_of(f)`
- `own_lorry_lost(f)`
- `lorries_lost(team)`
- `lorry_wanted(team)`
- `truck_error(team, f)`
- `ammo_truck_error(team, f)`
- `ammo_truck_base(team)`
- `buy_ammo_truck(team, f)`
- `_deliver_ammo_truck(f)`
- `_tick_ammo_trucks()`
- `instant_ammo_truck()`
- `call_lead()`
- `radar_of(team)`
- `radar_error(team, at)`
- `call_radar(at, team)`
- `tank_call_error(team, kind)`
- `no_men_words(team, n)`
- `_tool_of(kind)`
- `call_tank(team, kind, cost)`
- `pending_calls(team)`
- `joiner_called(team, kind)`
- `_joiner_out(team)`
- `pending_calls_of(team, kind)`
- `call_head_kind(team)`
- `call_progress(team)`
- `_tick_calls(step)`
- `_gate_clear(gate)`
- `ammo_points(team)`
- `ammo_points_of(g, team, below)`
- `ammo_trucks(team)`
- `truck_base(team)`
- `buy_truck(team, f)`
- `on_fob_lost(f, quiet)`
- `_rebake_roads()`
- `_recompute_live()`
- `is_live(f)`
- `articulation_points(team)`
- `camp_who(team, force)`
- `camp_balance(team, f, men)`
- `_camp_note(team, f, amount, men)`
- `side_balance(team)`
- `forces_of(team)`
- `_parse_stand_in()`
- `split(team)`
- `two_forces()`
- `purses_of(team)`
- `force_of(team, force)`
- `_spread(team, delta)`
- `mine_now(o)`
- `mine(game, o)`
- `squad_force(sq)`
- `purse_words(team)`
- `spend(team, amount, force)`
- `credit(team, amount, force)`
- `earned_total(team)`
- `balance(team, force)`
- `manpower_enabled()`
- `men_for(trainer, unit)`
- `men_for_tool(t)`
- `men(team, force)`
- `men_pools_of(team)`
- `_men_cap_force(team)`
- `_spread_men(team, delta)`
- `men_max(team, force)`
- `men_base_rate(team)`
- `point_rate(team)`
- `village_share()`
- `towns_posted()`
- `posted_towns()`
- `town_posted(i)`
- `town_bonus_each()`
- `towns_bonus(n)`
- `town_step(k)`
- `point_bonus_each()`
- `point_bonus_text()`
- `_mirror_towns(step)`
- `_mirror_many(t, ps)`
- `men_rate(team)`
- `has_men(team, n, force)`
- `spend_men(team, n, force)`
- `credit_men(team, n, force)`
- `men_eta(team, n)`
- `note_man_lost(team)`
- `men_summary(team)`
- `_tick_manpower(step)`
- `_physics_process(delta)`
- `base_capture_time()`
- `_tick_capture(step)`
- `capture_fob(f, team)`
- `_side_owns(team)`
- `_unit_payer(team, cost)`
- `_camp_force_in(f, team)`
- `_force_in(f, team)`
- `_build_towns()`
- `_town_unflagged(t)`
- `_one_flag_a_square()`
- `_raise_flag(t)`
- `_flag_spot(t)`
- `_sync_flags()`
- `flag_state(holder, taker, clock, need)`
- `town_word()`
- `towns_held(team)`
- `town_mul(team)`
- `town_note(team)`
- `town_state(team)`
- `town_held_s(team)`
- `town_summary(team)`
- `town_on(at)`
- `_tick_towns(step)`
- `town_rule(holder, taking, clock, by, step, need)`
- `_on_town_taken(t, old)`
- `_refresh_town_label(t)`
- `_tag_town(t)`
- `_tick_runs(delta)`
- `on_side_out(team)`
- `_size_runs(f, runs)`
- `_tick_run(f, run, delta)`
- `_at_base(f, run, truck, delta)`
- `_lose_run(f, run)`
- `_refund_lorry(f, bought)`
- `main_bases()`
- `hq_due(team, force)`
- `hq_due_now(team)`
- `_main_alive(key)`
- `_same_key(a, b)`
- `is_main_fob(f)`
- `_main_key(f)`
- `main_lorry_due(f)`
- `_check_main_lorry(f)`
- `_tick_main_lorry(delta)`
- `net_set_lorries(f, bought, own_lost)`
- `_deliver(f)`
- `_retire_wreck(truck)`
- `_despawn(truck)`
- `_tick_wrecks(delta)`
- `_spawn_truck(f)`

</details>

### /root/Main/Supply/DeliveryTally
class `CanvasLayer` · script `res://scripts/ui/delivery_tally.gd`  
3 properties · 15 methods · signals: none

<details><summary>properties</summary>

| property | type | value at dump |
|---|---|---|
| `game` | Object | `<Node3D>` |
| `_live` | Array | `Array[0]` |
| `_surface` | Object | `<Control>` |

</details>

<details><summary>methods</summary>

- `_ready()`
- `add(at, rows, k)`
- `clear()`
- `_process(delta)`
- `_tick_sound(e)`
- `_shown(e, r)`
- `_draw_all()`
- `_draw_one(font, origin, e)`
- `_draw_row(font, left, vw, row, shown, t, a)`
- `_haloed(font, at, s, size, col)`
- `_alpha(t)`
- `_ease(u)`
- `_base_at(at)`
- `_draw_pane(origin, e)`
- `_look_ink(col)`

</details>

### /root/Main/Supply/DeliveryTally/@Control@16764
class `Control` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Supply/CapturePoints
class `Node` · script `res://scripts/logistics/capture_points.gd`  
7 properties · 35 methods · signals: point_taken

<details><summary>properties</summary>

| property | type | value at dump |
|---|---|---|
| `net` | Object | `<Node>` |
| `game` | Object | `<Node3D>` |
| `points` | Array | `Array[3]` |
| `_shell_every` | float | `0.0` |
| `_shell_t` | float | `2.0` |
| `_shell_n` | int | `0` |
| `_shell_max` | int | `0` |

</details>

<details><summary>methods</summary>

- `ground_error(g, at, half)`
- `enabled()`
- `setup(n)`
- `_stage()`
- `_process(delta)`
- `site(g, plain)`
- `_site_map(g, plain)`
- `flat(p)`
- `ring_order(g)`
- `sides_of(g)`
- `three_sided(g)`
- `_walks(g, spots)`
- `homes(g, spots)`
- `race(g, spots)`
- `_three_fair(g, out)`
- `_site_campaign(g)`
- `slide_to_ground(g, want, taken)`
- `plan_sites(g)`
- `posts_take_towns(g)`
- `_site_villages(g)`
- `_find(g, ideal, across, a, b, taken, strict)`
- `_ok(g, p, taken, strict)`
- `held(team)`
- `worth(p, team)`
- `held_worth(team)`
- `all_worth(team)`
- `counts_for_flag(v)`
- `tick(step)`
- `_sync_flags()`
- `_on_taken(p, old)`
- `_news(p, old)`
- `blast(at, radius, power, ramming)`
- `pack(t)`
- `unpack(b)`
- `apply(arr)`

</details>

### /root/Main/Supply/CapturePoints/PointA
class `Node3D` · script `res://scripts/world/capture_post.gd`  
17 properties · 45 methods · signals: none

<details><summary>properties</summary>

| property | type | value at dump |
|---|---|---|
| `game` | Object | `<Node3D>` |
| `letter` | String | `A` |
| `facing` | Vector3 | `(-0.751431, 0.0, -0.659812)` |
| `runs` | Array | `Array[0]` |
| `crates` | Array | `Array[2]` |
| `flag` | Object | `<Node3D>` |
| `hits` | int | `0` |
| `breached` | int | `0` |
| `bare` | bool | `true` |
| `plain` | bool | `false` |
| `_sign` | Object | `<Node3D>` |
| `_sign_down` | bool | `false` |
| `_cans` | Array | `Array[2]` |
| `_bags` | Array | `Array[5]` |
| `_dress_bags` | Array | `Array[8]` |
| `_reach` | float | `7.2` |
| `_rng` | Object | `<RandomNumberGenerator>` |

</details>

<details><summary>methods</summary>

- `build(g, at, toward, letter_, seed_, kind, keep)`
- `_lay_ring()`
- `_run_clear(r)`
- `_register_run(r)`
- `_run_bags(r, out)`
- `_bag_xf(p, yaw, tilt, sc)`
- `_lay_dressing()`
- `_lay_loose(kind)`
- `_loose_spot(used, r)`
- `_off_cover(p, r)`
- `_bank_under(p, r)`
- `_off_road(p, r)`
- `_dry(p, r)`
- `_plinth_bags()`
- `_ground_free(at, r)`
- `_ours(bb)`
- `_box_by(a, b, at, r, gap)`
- `_crate_team()`
- `_make_crate(c)`
- `_jerrycans(at, along)`
- `_raise_flag()`
- `plinth_foot()`
- `_put_sign()`
- `_scar_ground(keep)`
- `_redraw()`
- `blast(at, radius, power, ramming, out)`
- `_knock(r, stand, at, ramming, rng)`
- `_smash(c, at, rng)`
- `_taken(skip)`
- `_near(list, at, r)`
- `_bag_cap(xf, burst)`
- `_box_cap(xf, size)`
- `_sign_cap()`
- `_hits(shape, list)`
- `_clear(s1, s2)`
- `_corners(r)`
- `_in_rect(p, r)`
- `_seg_rect_gap(a, b, r)`
- `_rect_gap(r1, r2)`
- `_seg_gap(p1, q1, p2, q2)`
- `_v2(v)`
- `_run_gap(r, at)`
- `_run_rect(r)`
- `integrity()`
- `box_ids()`

</details>

### /root/Main/Supply/CapturePoints/PointA/@MeshInstance3D@16765
class `MeshInstance3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Supply/CapturePoints/PointA/@MeshInstance3D@16767
class `MeshInstance3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Supply/CapturePoints/PointA/crate
class `Node3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Supply/CapturePoints/PointA/@Node3D@16773
class `Node3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Supply/CapturePoints/PointA/TownFlag
class `Node3D` · script `res://scripts/world/town_flag.gd`  
6 properties · 13 methods · signals: none

<details><summary>properties</summary>

| property | type | value at dump |
|---|---|---|
| `team` | int | `-1` |
| `height` | float | `0.0` |
| `want_team` | int | `-1` |
| `want_height` | float | `0.0` |
| `_fly` | Object | `<Node3D>` |
| `_cloth` | Object | `<MeshInstance3D>` |

</details>

<details><summary>methods</summary>

- `build(wind, snow)`
- `set_state(t, h)`
- `snap(t, h)`
- `_process(delta)`
- `_travel()`
- `_place()`
- `_apply_team()`
- `_mat_for(t)`
- `_pole_mesh(snow)`
- `_cyl(st, at, y0, y1, r0, r1, col)`
- `_box(st, c, size, col, top_col)`
- `_strand(st, a, b, w, col)`
- `_ball(st, c, r, col)`

</details>

### /root/Main/Supply/CapturePoints/PointA/sign
class `Node3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Supply/CapturePoints/PointA/bags0
class `MultiMeshInstance3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Supply/CapturePoints/PointA/bags1
class `MultiMeshInstance3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Supply/CapturePoints/PointA/bags2
class `MultiMeshInstance3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Supply/CapturePoints/PointA/bags3
class `MultiMeshInstance3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Supply/CapturePoints/PointA/bags4
class `MultiMeshInstance3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Supply/CapturePoints/PointB
class `Node3D` · script `res://scripts/world/capture_post.gd`  
17 properties · 45 methods · signals: none

<details><summary>properties</summary>

| property | type | value at dump |
|---|---|---|
| `game` | Object | `<Node3D>` |
| `letter` | String | `B` |
| `facing` | Vector3 | `(-0.503561, 0.0, -0.86396)` |
| `runs` | Array | `Array[16]` |
| `crates` | Array | `Array[4]` |
| `flag` | Object | `<Node3D>` |
| `hits` | int | `0` |
| `breached` | int | `0` |
| `bare` | bool | `false` |
| `plain` | bool | `false` |
| `_sign` | Object | `<Node3D>` |
| `_sign_down` | bool | `false` |
| `_cans` | Array | `Array[2]` |
| `_bags` | Array | `Array[5]` |
| `_dress_bags` | Array | `Array[14]` |
| `_reach` | float | `9.36175361633301` |
| `_rng` | Object | `<RandomNumberGenerator>` |

</details>

<details><summary>methods</summary>

- `build(g, at, toward, letter_, seed_, kind, keep)`
- `_lay_ring()`
- `_run_clear(r)`
- `_register_run(r)`
- `_run_bags(r, out)`
- `_bag_xf(p, yaw, tilt, sc)`
- `_lay_dressing()`
- `_lay_loose(kind)`
- `_loose_spot(used, r)`
- `_off_cover(p, r)`
- `_bank_under(p, r)`
- `_off_road(p, r)`
- `_dry(p, r)`
- `_plinth_bags()`
- `_ground_free(at, r)`
- `_ours(bb)`
- `_box_by(a, b, at, r, gap)`
- `_crate_team()`
- `_make_crate(c)`
- `_jerrycans(at, along)`
- `_raise_flag()`
- `plinth_foot()`
- `_put_sign()`
- `_scar_ground(keep)`
- `_redraw()`
- `blast(at, radius, power, ramming, out)`
- `_knock(r, stand, at, ramming, rng)`
- `_smash(c, at, rng)`
- `_taken(skip)`
- `_near(list, at, r)`
- `_bag_cap(xf, burst)`
- `_box_cap(xf, size)`
- `_sign_cap()`
- `_hits(shape, list)`
- `_clear(s1, s2)`
- `_corners(r)`
- `_in_rect(p, r)`
- `_seg_rect_gap(a, b, r)`
- `_rect_gap(r1, r2)`
- `_seg_gap(p1, q1, p2, q2)`
- `_v2(v)`
- `_run_gap(r, at)`
- `_run_rect(r)`
- `integrity()`
- `box_ids()`

</details>

### /root/Main/Supply/CapturePoints/PointB/@MeshInstance3D@16818
class `MeshInstance3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Supply/CapturePoints/PointB/@MeshInstance3D@16820
class `MeshInstance3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Supply/CapturePoints/PointB/crate
class `Node3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Supply/CapturePoints/PointB/@Node3D@16826
class `Node3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Supply/CapturePoints/PointB/@Node3D@16831
class `Node3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Supply/CapturePoints/PointB/@Node3D@16834
class `Node3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Supply/CapturePoints/PointB/TownFlag
class `Node3D` · script `res://scripts/world/town_flag.gd`  
6 properties · 13 methods · signals: none

<details><summary>properties</summary>

| property | type | value at dump |
|---|---|---|
| `team` | int | `-1` |
| `height` | float | `0.0` |
| `want_team` | int | `-1` |
| `want_height` | float | `0.0` |
| `_fly` | Object | `<Node3D>` |
| `_cloth` | Object | `<MeshInstance3D>` |

</details>

<details><summary>methods</summary>

- `build(wind, snow)`
- `set_state(t, h)`
- `snap(t, h)`
- `_process(delta)`
- `_travel()`
- `_place()`
- `_apply_team()`
- `_mat_for(t)`
- `_pole_mesh(snow)`
- `_cyl(st, at, y0, y1, r0, r1, col)`
- `_box(st, c, size, col, top_col)`
- `_strand(st, a, b, w, col)`
- `_ball(st, c, r, col)`

</details>

### /root/Main/Supply/CapturePoints/PointB/sign
class `Node3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Supply/CapturePoints/PointB/bags0
class `MultiMeshInstance3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Supply/CapturePoints/PointB/bags1
class `MultiMeshInstance3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Supply/CapturePoints/PointB/bags2
class `MultiMeshInstance3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Supply/CapturePoints/PointB/bags3
class `MultiMeshInstance3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Supply/CapturePoints/PointB/bags4
class `MultiMeshInstance3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Supply/CapturePoints/PointC
class `Node3D` · script `res://scripts/world/capture_post.gd`  
17 properties · 45 methods · signals: none

<details><summary>properties</summary>

| property | type | value at dump |
|---|---|---|
| `game` | Object | `<Node3D>` |
| `letter` | String | `C` |
| `facing` | Vector3 | `(0.073302, 0.0, -0.99731)` |
| `runs` | Array | `Array[4]` |
| `crates` | Array | `Array[3]` |
| `flag` | Object | `<Node3D>` |
| `hits` | int | `0` |
| `breached` | int | `0` |
| `bare` | bool | `true` |
| `plain` | bool | `false` |
| `_sign` | Object | `<Node3D>` |
| `_sign_down` | bool | `false` |
| `_cans` | Array | `Array[0]` |
| `_bags` | Array | `Array[5]` |
| `_dress_bags` | Array | `Array[11]` |
| `_reach` | float | `7.2` |
| `_rng` | Object | `<RandomNumberGenerator>` |

</details>

<details><summary>methods</summary>

- `build(g, at, toward, letter_, seed_, kind, keep)`
- `_lay_ring()`
- `_run_clear(r)`
- `_register_run(r)`
- `_run_bags(r, out)`
- `_bag_xf(p, yaw, tilt, sc)`
- `_lay_dressing()`
- `_lay_loose(kind)`
- `_loose_spot(used, r)`
- `_off_cover(p, r)`
- `_bank_under(p, r)`
- `_off_road(p, r)`
- `_dry(p, r)`
- `_plinth_bags()`
- `_ground_free(at, r)`
- `_ours(bb)`
- `_box_by(a, b, at, r, gap)`
- `_crate_team()`
- `_make_crate(c)`
- `_jerrycans(at, along)`
- `_raise_flag()`
- `plinth_foot()`
- `_put_sign()`
- `_scar_ground(keep)`
- `_redraw()`
- `blast(at, radius, power, ramming, out)`
- `_knock(r, stand, at, ramming, rng)`
- `_smash(c, at, rng)`
- `_taken(skip)`
- `_near(list, at, r)`
- `_bag_cap(xf, burst)`
- `_box_cap(xf, size)`
- `_sign_cap()`
- `_hits(shape, list)`
- `_clear(s1, s2)`
- `_corners(r)`
- `_in_rect(p, r)`
- `_seg_rect_gap(a, b, r)`
- `_rect_gap(r1, r2)`
- `_seg_gap(p1, q1, p2, q2)`
- `_v2(v)`
- `_run_gap(r, at)`
- `_run_rect(r)`
- `integrity()`
- `box_ids()`

</details>

### /root/Main/Supply/CapturePoints/PointC/crate
class `Node3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Supply/CapturePoints/PointC/@Node3D@16859
class `Node3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Supply/CapturePoints/PointC/@Node3D@16864
class `Node3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Supply/CapturePoints/PointC/TownFlag
class `Node3D` · script `res://scripts/world/town_flag.gd`  
6 properties · 13 methods · signals: none

<details><summary>properties</summary>

| property | type | value at dump |
|---|---|---|
| `team` | int | `-1` |
| `height` | float | `0.0` |
| `want_team` | int | `-1` |
| `want_height` | float | `0.0` |
| `_fly` | Object | `<Node3D>` |
| `_cloth` | Object | `<MeshInstance3D>` |

</details>

<details><summary>methods</summary>

- `build(wind, snow)`
- `set_state(t, h)`
- `snap(t, h)`
- `_process(delta)`
- `_travel()`
- `_place()`
- `_apply_team()`
- `_mat_for(t)`
- `_pole_mesh(snow)`
- `_cyl(st, at, y0, y1, r0, r1, col)`
- `_box(st, c, size, col, top_col)`
- `_strand(st, a, b, w, col)`
- `_ball(st, c, r, col)`

</details>

### /root/Main/Supply/CapturePoints/PointC/sign
class `Node3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Supply/CapturePoints/PointC/bags0
class `MultiMeshInstance3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Supply/CapturePoints/PointC/bags1
class `MultiMeshInstance3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Supply/CapturePoints/PointC/bags2
class `MultiMeshInstance3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Supply/CapturePoints/PointC/bags3
class `MultiMeshInstance3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Supply/CapturePoints/PointC/bags4
class `MultiMeshInstance3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Supply/RtsConquest
class `Node` · script `res://scripts/modes/rts_conquest.gd`  
17 properties · 41 methods · signals: news

<details><summary>properties</summary>

| property | type | value at dump |
|---|---|---|
| `game` | Object | `<Node3D>` |
| `net` | Object | `<Node>` |
| `start` | float | `150.0` |
| `tickets` | Array | `Array[2]` |
| `bleed` | Array | `Array[2]` |
| `lost` | Array | `Array[2]` |
| `out` | int | `-1` |
| `_charged` | Dictionary | `Dict[5]` |
| `_out_said` | Dictionary | `Dict[0]` |
| `_low_said` | Array | `Array[2]` |
| `_lead` | int | `-1` |
| `_hull_t` | float | `0.8` |
| `_classic` | bool | `true` |
| `_log_t` | float | `0.0` |
| `_clock` | float | `8.26666666666667` |
| `hud` | Object | `<CanvasLayer>` |
| `_town_flags` | Array | `Array[0]` |

</details>

<details><summary>methods</summary>

- `classic(cfg)`
- `flags_wanted()`
- `on(cfg)`
- `rts_on(cfg)`
- `front_on(cfg)`
- `of(g)`
- `start_tickets(cfg, half)`
- `setup(n)`
- `_stage_test()`
- `_flags()`
- `_war_towns()`
- `read_towns()`
- `flags_summary()`
- `speed(net_men)`
- `rule(holder, taker, clock, by, step, need)`
- `held(team)`
- `tick(step)`
- `_over()`
- `bleed_full_s()`
- `in_it(team)`
- `_per_side(v)`
- `best_other(team)`
- `_log_line()`
- `man_lost(who)`
- `hull_cost(v)`
- `_scan_hulls()`
- `_on_base_lost(f)`
- `_on_base_taken(_f, from_team)`
- `_charge_base(team)`
- `_on_flag(i, team, from_team)`
- `_say_state()`
- `_tell(team, ours, theirs)`
- `_me()`
- `alive(team, bases, men, fielded)`
- `reason(team)`
- `ai_pull(team)`
- `want_flags(team)`
- `summary(team)`
- `pack(b)`
- `skip(b)`
- `unpack(b)`

</details>

### /root/Main/Supply/RtsConquest/ConquestHud
class `CanvasLayer` · script `res://scripts/ui/conquest_hud.gd`  
7 properties · 18 methods · signals: none

<details><summary>properties</summary>

| property | type | value at dump |
|---|---|---|
| `cq` | Object | `<Node>` |
| `top` | float | `12.0` |
| `feed` | Array | `Array[0]` |
| `_plate` | Object | `<Control>` |
| `_sig` | String | `0\|150\|0\|1\|150\|0\|1\|-1:0:0\|-1:0:0\|-1:0:0` |
| `_rw` | float | `0.0` |
| `_rw_key` | int | `-1` |

</details>

<details><summary>methods</summary>

- `setup(c)`
- `_exit_tree()`
- `_on_news(words, tone)`
- `me()`
- `three()`
- `watching()`
- `side_word(t)`
- `word_col(t)`
- `others()`
- `_ui_on()`
- `_process(delta)`
- `plate_w()`
- `many()`
- `col_w(t)`
- `right_w()`
- `flags_mid(plate_w_now)`
- `_signature()`
- `_col(team)`

</details>

### /root/Main/Supply/RtsConquest/ConquestHud/@Control@16877
class `Control` · script `-`  
1 properties · 5 methods · signals: none

<details><summary>properties</summary>

| property | type | value at dump |
|---|---|---|
| `hud` | Object | `<CanvasLayer>` |

</details>

<details><summary>methods</summary>

- `_ready()`
- `_draw()`
- `_three_right(cq, f, c, b, start, y)`
- `_flag(p, at)`
- `_chevron(at, col)`

</details>

### /root/Main/Supply/SkirmishNote
class `CanvasLayer` · script `res://scripts/ui/skirmish_note.gd`  
13 properties · 31 methods · signals: none

<details><summary>properties</summary>

| property | type | value at dump |
|---|---|---|
| `game` | Object | `<Node3D>` |
| `live` | int | `0` |
| `c` | nil | `<CanvasLayer>` |
| `panel` | Object | `<Control>` |
| `edit` | Object | `<TextEdit>` |
| `name_edit` | Object | `<LineEdit>` |
| `asking` | bool | `false` |
| `toast` | Object | `<Control>` |
| `sent_n` | int | `0` |
| `head_parts` | Array | `Array[0]` |
| `_ctx` | Dictionary | `Dict[0]` |
| `_shot` | Object | `<null>` |
| `_was_paused` | bool | `false` |

</details>

<details><summary>methods</summary>

- `for_match(g)`
- `attach(g, host)`
- `of(g)`
- `report_word()`
- `mode_word()`
- `log_tag()`
- `map_words(g)`
- `context()`
- `notes_path()`
- `_save_war()`
- `setup(campaign)`
- `is_open()`
- `report_word()`
- `log_tag()`
- `_input(e)`
- `may_open()`
- `_battle_wants_l()`
- `_asks_name()`
- `text_top()`
- `open()`
- `send()`
- `_keep_shot(notes, n)`
- `cancel()`
- `_close()`
- `context()`
- `_puppet()`
- `_from_snap(s, at, me, units, men, hulls, near, radio)`
- `_clock_of(w, t)`
- `notes_path()`
- `_append(path, rec)`
- `_save_war()`

</details>

### /root/Main/Supply/SkirmishNote/@Control@16878
class `Control` · script `-`  
3 properties · 8 methods · signals: none

<details><summary>properties</summary>

| property | type | value at dump |
|---|---|---|
| `note` | Object | `<CanvasLayer>` |
| `age` | float | `99.0` |
| `hover` | String | `` |

</details>

<details><summary>methods</summary>

- `_ready()`
- `show_note()`
- `_process(delta)`
- `_close_rect()`
- `_send_rect()`
- `_gui_input(e)`
- `_notification(what)`
- `_draw()`

</details>

### /root/Main/Supply/SkirmishNote/@Control@16878/Words
class `TextEdit` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Supply/SkirmishNote/@Control@16878/Who
class `LineEdit` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Supply/SkirmishNote/@Control@16884
class `Control` · script `-`  
2 properties · 4 methods · signals: none

<details><summary>properties</summary>

| property | type | value at dump |
|---|---|---|
| `parts` | Array | `Array[0]` |
| `t` | float | `0.0` |

</details>

<details><summary>methods</summary>

- `_ready()`
- `say(words)`
- `_process(delta)`
- `_draw()`

</details>

### /root/Main/Supply/SkirmishNote/ReportGuide
class `CanvasLayer` · script `res://scripts/ui/report_guide.gd`  
13 properties · 23 methods · signals: none

<details><summary>properties</summary>

| property | type | value at dump |
|---|---|---|
| `note` | Object | `<CanvasLayer>` |
| `game` | Object | `<Node3D>` |
| `card` | Object | `<Control>` |
| `name_edit` | Object | `<LineEdit>` |
| `mode` | String | `` |
| `asking` | bool | `false` |
| `_pending` | bool | `false` |
| `_clear_t` | float | `0.0` |
| `_was_paused` | bool | `false` |
| `_side_t` | float | `-1.0` |
| `_look_t` | float | `0.0` |
| `_moving` | bool | `false` |
| `_move_to` | Vector2 | `(0.0, 0.0)` |

</details>

<details><summary>methods</summary>

- `arm(n)`
- `of(g)`
- `note_of(g)`
- `tutorial(g, on)`
- `seen()`
- `_ready()`
- `_first_time()`
- `_process(delta)`
- `_clear()`
- `words()`
- `show_first()`
- `put_away()`
- `show_side(on)`
- `side_spot(sz)`
- `_cover(r, lit, keys)`
- `_standing()`
- `_on_parts(r, stand)`
- `_tutorial()`
- `_lit()`
- `_keys_rect()`
- `side_rect()`
- `_side_watch(delta, snap)`
- `_input(e)`

</details>

### /root/Main/Supply/SkirmishNote/ReportGuide/@Control@16885
class `Control` · script `-`  
10 properties · 9 methods · signals: none

<details><summary>properties</summary>

| property | type | value at dump |
|---|---|---|
| `guide` | Object | `<CanvasLayer>` |
| `age` | float | `99.0` |
| `hover` | bool | `false` |
| `lines` | Array | `Array[0]` |
| `wide` | float | `520.0` |
| `body_px` | int | `13` |
| `body_h` | float | `20.0` |
| `keys_y` | float | `0.0` |
| `name_y` | float | `0.0` |
| `give` | float | `1.0` |

</details>

<details><summary>methods</summary>

- `_ready()`
- `show_card()`
- `shade()`
- `_wrap(s, w)`
- `_process(delta)`
- `_ok_rect()`
- `_gui_input(e)`
- `_notification(what)`
- `_draw()`

</details>

### /root/Main/Supply/FOB0
class `Node3D` · script `res://scripts/logistics/fob.gd`  
59 properties · 98 methods · signals: none

<details><summary>properties</summary>

| property | type | value at dump |
|---|---|---|
| `game` | Object | `<Node3D>` |
| `net` | Object | `<Node>` |
| `team` | int | `0` |
| `force` | int | `-1` |
| `hp` | float | `1440.0` |
| `invulnerable` | bool | `false` |
| `last_hit_ms` | int | `0` |
| `ammo` | float | `0.0` |
| `capture_team` | int | `-1` |
| `capture_t` | float | `0.0` |
| `defenders` | int | `8` |
| `contested` | bool | `false` |
| `halted` | bool | `false` |
| `builders` | int | `0` |
| `pad_cells` | Array | `Array[1]` |
| `site_cell` | 6 | `(49, 16)` |
| `_growing` | bool | `false` |
| `pad_left` | int | `0` |
| `built` | bool | `true` |
| `_boxes` | Array | `Array[0]` |
| `bunker` | Object | `<null>` |
| `house_b` | nil | `<null>` |
| `house` | Object | `<null>` |
| `dug` | Object | `<null>` |
| `hesco` | Object | `<RefCounted>` |
| `post` | bool | `false` |
| `outpost` | Object | `<null>` |
| `facing` | Vector2 | `(0.0, 0.0)` |
| `og` | bool | `true` |
| `_lay` | Dictionary | `Dict[19]` |
| `_door` | Vector3 | `(0.75, 0.0, -19.55)` |
| `evicted` | int | `0` |
| `_here` | Array | `Array[0]` |
| `_lanes_owed` | bool | `false` |
| `_here_checked` | bool | `false` |
| `_readout` | Object | `<Node3D>` |
| `_site` | Object | `<null>` |
| `_structure` | Object | `<Node3D>` |
| `_rng` | Object | `<RandomNumberGenerator>` |
| `_dish` | Object | `<null>` |
| `_dish_tilt` | Object | `<null>` |
| `_dish_want_yaw` | float | `0.0` |
| `_dish_want_tilt` | float | `0.0` |
| `_dish_dwell` | float | `0.0` |
| `ammo_train_t` | float | `-1.0` |
| `digger_train_t` | float | `-1.0` |
| `_reload_line` | Dictionary | `Dict[0]` |
| `_stoves` | Object | `<null>` |
| `_paints` | Array | `Array[1]` |
| `_cloths` | Array | `Array[1]` |
| `_capture_label` | Object | `<null>` |
| `tag_words` | String | `` |
| `tag_ink` | Color | `(1.0, 1.0, 1.0, 1.0)` |
| `tag_bar` | Color | `(0.0, 0.0, 0.0, 0.0)` |
| `_smoke_t` | float | `0.0` |
| `_batches` | Dictionary | `Dict[0]` |
| `_section` | String | `` |
| `_sections` | Dictionary | `Dict[1]` |
| `_shed_next` | int | `0` |

</details>

<details><summary>methods</summary>

- `build_work()`
- `crew_on()`
- `ammo_max()`
- `ammo_drain()`
- `ammo_warn()`
- `ammo_low()`
- `max_hp()`
- `faction()`
- `model_for(f, dug_in)`
- `layout_for(f)`
- `layout()`
- `shed_order()`
- `_v(a)`
- `delivery_point()`
- `set_door(off)`
- `traffic_rect()`
- `pad()`
- `foot_half(main)`
- `door_off(main)`
- `door()`
- `pad_for(main)`
- `road_rect()`
- `fix_on()`
- `west_fill()`
- `in_zone(p, pad)`
- `issue_gap(p)`
- `issue_point(from)`
- `approach_point(from, clear)`
- `_ring_point(from, out)`
- `_ring_at(c, h, side, u)`
- `crew_points()`
- `_evict()`
- `_evict_ok(c, rects, room, map)`
- `_register_west_fill(arena)`
- `lanes()`
- `pump_lanes(fobs)`
- `_clear_of_map(ls)`
- `_find_lanes()`
- `_alley_lanes(rects, off)`
- `pockets_of(map, margin)`
- `_seg_hits(r, a, b)`
- `setup(g, n, in_team, at)`
- `_stake()`
- `count_builders()`
- `set_halted(on)`
- `on_cell_built(_cell)`
- `_raise(owe)`
- `deliver(crates)`
- `tick(delta, connected)`
- `training_ammo_truck()`
- `ammo_train_cycle()`
- `ammo_train_progress()`
- `ammo_train_left()`
- `can_issue()`
- `issue()`
- `ammo_fraction()`
- `crates()`
- `reload_turn(who, cost)`
- `leave_reload_line(who)`
- `readout_point()`
- `_refresh_readout()`
- `take_blast(amount, _from)`
- `integrity()`
- `_crumble()`
- `_drop_section_boxes(name)`
- `_exit_tree()`
- `release()`
- `_build_site()`
- `_build_structure()`
- `_light_stoves()`
- `style_key()`
- `earth_tint()`
- `_earth_material(src)`
- `_snow_material(src, tint)`
- `_snow_cap_material()`
- `_place_snow(half)`
- `_lay_winter()`
- `_canvas_spec(lay, name)`
- `_canvas_material(spec)`
- `_accent()`
- `in_capture_zone(p)`
- `being_taken_by(t)`
- `capture_left()`
- `change_team(t)`
- `_refresh_capture_label()`
- `_tag_capture(on)`
- `_begin_growth()`
- `_grow()`
- `site_words()`
- `_end_growth()`
- `_process(delta)`
- `_smoke(delta)`
- `_register_boxes()`
- `_physics_box(centre, size, parent)`
- `_box(under, at, size, mat, basis)`
- `_flush(under)`
- `section_node(name)`
- `_mat(col, rough, metallic)`

</details>

### /root/Main/Supply/FOB0/Structure
class `Node3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Supply/FOB0/Structure/mastSection
class `Node3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Supply/FOB1
class `Node3D` · script `res://scripts/logistics/fob.gd`  
59 properties · 98 methods · signals: none

<details><summary>properties</summary>

| property | type | value at dump |
|---|---|---|
| `game` | Object | `<Node3D>` |
| `net` | Object | `<Node>` |
| `team` | int | `1` |
| `force` | int | `-1` |
| `hp` | float | `1440.0` |
| `invulnerable` | bool | `false` |
| `last_hit_ms` | int | `0` |
| `ammo` | float | `0.0` |
| `capture_team` | int | `-1` |
| `capture_t` | float | `0.0` |
| `defenders` | int | `8` |
| `contested` | bool | `false` |
| `halted` | bool | `false` |
| `builders` | int | `0` |
| `pad_cells` | Array | `Array[1]` |
| `site_cell` | 6 | `(113, 139)` |
| `_growing` | bool | `false` |
| `pad_left` | int | `0` |
| `built` | bool | `true` |
| `_boxes` | Array | `Array[0]` |
| `bunker` | Object | `<null>` |
| `house_b` | nil | `<null>` |
| `house` | Object | `<null>` |
| `dug` | Object | `<null>` |
| `hesco` | Object | `<RefCounted>` |
| `post` | bool | `false` |
| `outpost` | Object | `<null>` |
| `facing` | Vector2 | `(0.0, 0.0)` |
| `og` | bool | `true` |
| `_lay` | Dictionary | `Dict[19]` |
| `_door` | Vector3 | `(-0.75, 0.0, 19.55)` |
| `evicted` | int | `0` |
| `_here` | Array | `Array[0]` |
| `_lanes_owed` | bool | `false` |
| `_here_checked` | bool | `false` |
| `_readout` | Object | `<Node3D>` |
| `_site` | Object | `<null>` |
| `_structure` | Object | `<Node3D>` |
| `_rng` | Object | `<RandomNumberGenerator>` |
| `_dish` | Object | `<null>` |
| `_dish_tilt` | Object | `<null>` |
| `_dish_want_yaw` | float | `0.0` |
| `_dish_want_tilt` | float | `0.0` |
| `_dish_dwell` | float | `0.0` |
| `ammo_train_t` | float | `-1.0` |
| `digger_train_t` | float | `-1.0` |
| `_reload_line` | Dictionary | `Dict[0]` |
| `_stoves` | Object | `<null>` |
| `_paints` | Array | `Array[1]` |
| `_cloths` | Array | `Array[1]` |
| `_capture_label` | Object | `<null>` |
| `tag_words` | String | `` |
| `tag_ink` | Color | `(1.0, 1.0, 1.0, 1.0)` |
| `tag_bar` | Color | `(0.0, 0.0, 0.0, 0.0)` |
| `_smoke_t` | float | `0.0` |
| `_batches` | Dictionary | `Dict[0]` |
| `_section` | String | `` |
| `_sections` | Dictionary | `Dict[1]` |
| `_shed_next` | int | `0` |

</details>

<details><summary>methods</summary>

- `build_work()`
- `crew_on()`
- `ammo_max()`
- `ammo_drain()`
- `ammo_warn()`
- `ammo_low()`
- `max_hp()`
- `faction()`
- `model_for(f, dug_in)`
- `layout_for(f)`
- `layout()`
- `shed_order()`
- `_v(a)`
- `delivery_point()`
- `set_door(off)`
- `traffic_rect()`
- `pad()`
- `foot_half(main)`
- `door_off(main)`
- `door()`
- `pad_for(main)`
- `road_rect()`
- `fix_on()`
- `west_fill()`
- `in_zone(p, pad)`
- `issue_gap(p)`
- `issue_point(from)`
- `approach_point(from, clear)`
- `_ring_point(from, out)`
- `_ring_at(c, h, side, u)`
- `crew_points()`
- `_evict()`
- `_evict_ok(c, rects, room, map)`
- `_register_west_fill(arena)`
- `lanes()`
- `pump_lanes(fobs)`
- `_clear_of_map(ls)`
- `_find_lanes()`
- `_alley_lanes(rects, off)`
- `pockets_of(map, margin)`
- `_seg_hits(r, a, b)`
- `setup(g, n, in_team, at)`
- `_stake()`
- `count_builders()`
- `set_halted(on)`
- `on_cell_built(_cell)`
- `_raise(owe)`
- `deliver(crates)`
- `tick(delta, connected)`
- `training_ammo_truck()`
- `ammo_train_cycle()`
- `ammo_train_progress()`
- `ammo_train_left()`
- `can_issue()`
- `issue()`
- `ammo_fraction()`
- `crates()`
- `reload_turn(who, cost)`
- `leave_reload_line(who)`
- `readout_point()`
- `_refresh_readout()`
- `take_blast(amount, _from)`
- `integrity()`
- `_crumble()`
- `_drop_section_boxes(name)`
- `_exit_tree()`
- `release()`
- `_build_site()`
- `_build_structure()`
- `_light_stoves()`
- `style_key()`
- `earth_tint()`
- `_earth_material(src)`
- `_snow_material(src, tint)`
- `_snow_cap_material()`
- `_place_snow(half)`
- `_lay_winter()`
- `_canvas_spec(lay, name)`
- `_canvas_material(spec)`
- `_accent()`
- `in_capture_zone(p)`
- `being_taken_by(t)`
- `capture_left()`
- `change_team(t)`
- `_refresh_capture_label()`
- `_tag_capture(on)`
- `_begin_growth()`
- `_grow()`
- `site_words()`
- `_end_growth()`
- `_process(delta)`
- `_smoke(delta)`
- `_register_boxes()`
- `_physics_box(centre, size, parent)`
- `_box(under, at, size, mat, basis)`
- `_flush(under)`
- `section_node(name)`
- `_mat(col, rough, metallic)`

</details>

### /root/Main/Supply/FOB1/Structure
class `Node3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Supply/FOB1/Structure/mastSection
class `Node3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Supply/BARRACKS0
class `Node3D` · script `res://scripts/logistics/facility.gd`  
65 properties · 83 methods · signals: finished, produced

<details><summary>properties</summary>

| property | type | value at dump |
|---|---|---|
| `game` | Object | `<Node3D>` |
| `net` | Object | `<Node>` |
| `team` | int | `1` |
| `force` | int | `-1` |
| `kind` | int | `0` |
| `hp` | float | `700.0` |
| `built` | bool | `false` |
| `_footprint` | 7 | `[P: (95.20578, 233.7656), S: (13.0, 13.0)]` |
| `_footprint_kept` | bool | `true` |
| `pad_cells` | Array | `Array[1]` |
| `pad_left` | int | `1` |
| `_cycle_t` | float | `0.0` |
| `_clock_on` | bool | `false` |
| `queue` | Array | `Array[0]` |
| `queue_paid` | 35 | `[]` |
| `last_paid` | Vector2 | `(-1.0, -1.0)` |
| `queue_force` | 30 | `[]` |
| `last_force` | int | `-1` |
| `cancel_force` | int | `-1` |
| `auto` | bool | `false` |
| `rally` | Vector3 | `(inf, inf, inf)` |
| `rally_sent` | int | `0` |
| `rally_seq` | int | `0` |
| `_boxes` | Array | `Array[0]` |
| `_site` | Object | `<Node3D>` |
| `site_cell` | 6 | `(111, 150)` |
| `_growing` | bool | `true` |
| `_structure` | Object | `<Node3D>` |
| `_factory_visual` | Object | `<null>` |
| `_barracks_visual` | Object | `<RefCounted>` |
| `_research_visual` | Object | `<null>` |
| `_medic_visual` | Object | `<null>` |
| `_docks` | Object | `<null>` |
| `_silo_visual` | Object | `<null>` |
| `silo` | Object | `<null>` |
| `medic_tent` | Object | `<null>` |
| `_rng` | Object | `<RandomNumberGenerator>` |
| `_door` | Object | `<null>` |
| `_door_leaves` | Array | `Array[0]` |
| `_fans` | Array | `Array[0]` |
| `_turbines` | Array | `Array[0]` |
| `_dishes` | Array | `Array[0]` |
| `_radar_tilt` | Object | `<null>` |
| `_windsock` | Object | `<null>` |
| `_radar_time` | float | `7.31210033333333` |
| `_stacks` | Array | `Array[0]` |
| `_door_t` | float | `0.0` |
| `_door_want` | bool | `false` |
| `_door_hold` | float | `0.0` |
| `_departures` | Array | `Array[0]` |
| `host` | Object | `<Node3D>` |
| `builders` | int | `0` |
| `_offline` | Object | `<null>` |
| `tag_words` | String | `` |
| `tag_ink` | Color | `(0.98, 0.7, 0.36, 1.0)` |
| `tag_high` | float | `5.04999995231628` |
| `medics` | Array | `Array[0]` |
| `net_medics` | int | `-1` |
| `net_patients` | int | `-1` |
| `_smoke_t` | float | `0.0` |
| `evicted` | int | `0` |
| `evict_failed` | int | `0` |
| `_batches` | Dictionary | `Dict[0]` |
| `_bands` | Dictionary | `Dict[4]` |
| `_shed_next` | int | `0` |

</details>

<details><summary>methods</summary>

- `cost(k)`
- `max_hp()`
- `unit_cost(k)`
- `cycle_time()`
- `_own_unit_men()`
- `_own_unit_cost()`
- `@rally_setter(v)`
- `setup(g, n, in_team, in_kind, at)`
- `shed_ground(at, kind)`
- `stands_alone(kind)`
- `shed_ground_error(g, at, kind)`
- `placement_error(g, at, team, kind)`
- `_stake()`
- `build_work()`
- `work_for(k)`
- `on_cell_built(_cell)`
- `_raise(owe)`
- `supplied()`
- `orphaned()`
- `host_for(g, at, team, reach, force)`
- `order(unit, paid, men, by_force)`
- `cancel_at(i)`
- `queued()`
- `_count_builders()`
- `site_done()`
- `site_words()`
- `lock_words()`
- `_refresh_offline()`
- `tick(delta)`
- `spawn_point()`
- `door_point()`
- `patient_count()`
- `medic_count()`
- `medic_room()`
- `vehicle_exit_point()`
- `register_departure(vehicle)`
- `departure_active()`
- `_begin_growth()`
- `_grow()`
- `_end_growth()`
- `_process(delta)`
- `_set_running(on)`
- `progress()`
- `take_blast(amount, _from)`
- `integrity()`
- `_smoke(delta)`
- `_crumble()`
- `release()`
- `_build_site()`
- `_build_structure()`
- `_build_barracks()`
- `_build_medic_tent()`
- `_build_factory()`
- `_build_chimney_smoke(tops)`
- `_build_helipad()`
- `_build_windsock(at)`
- `_build_research()`
- `_build_silo()`
- `_flag_at(at, yaw, w, h)`
- `_build_marking()`
- `_register_boxes()`
- `_evict(size, at)`
- `_evict_all()`
- `_evict_clear(at, rects, r, map)`
- `_register_kit_solids(v)`
- `_hull_at()`
- `hull_size()`
- `_hull()`
- `docks_work_point()`
- `footprint_rect()`
- `blast_gap(at)`
- `target_centre()`
- `_docks_settle()`
- `_evict_docks()`
- `_build_docks_site(peg, tape)`
- `_box(under, at, size, mat, basis)`
- `_flush(under)`
- `_band_for(y)`
- `_prune_parts()`
- `_bandify_loose()`
- `_stands_at(n)`
- `_band_node(name)`
- `_mat(col, rough, metallic)`

</details>

### /root/Main/Supply/BARRACKS0/Site
class `Node3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Supply/BARRACKS0/Site/@MeshInstance3D@17902
class `MeshInstance3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Supply/BARRACKS0/Site/@MeshInstance3D@17903
class `MeshInstance3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Supply/BARRACKS0/Site/@MeshInstance3D@17904
class `MeshInstance3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Supply/BARRACKS0/Structure
class `Node3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Supply/BARRACKS0/Structure/roof
class `Node3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Supply/BARRACKS0/Structure/mid
class `Node3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Supply/BARRACKS0/Structure/low
class `Node3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Supply/BARRACKS0/Structure/upper
class `Node3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/RtsCommander
class `Node` · script `res://scripts/logistics/rts_commander.gd`  
75 properties · 181 methods · signals: none

<details><summary>properties</summary>

| property | type | value at dump |
|---|---|---|
| `game` | Object | `<Node3D>` |
| `net` | Object | `<Node>` |
| `engineer` | Object | `<RefCounted>` |
| `fires` | Object | `<RefCounted>` |
| `armour` | Object | `<RefCounted>` |
| `generals` | Dictionary | `Dict[2]` |
| `_t` | float | `0.73333333333333` |
| `_plan` | Dictionary | `Dict[2]` |
| `pictures` | Dictionary | `Dict[1]` |
| `opponents` | Dictionary | `Dict[1]` |
| `ops` | Object | `<RefCounted>` |
| `air` | Object | `<RefCounted>` |
| `nuke_ai` | nil | `<RefCounted>` |
| `ground` | Object | `<RefCounted>` |
| `tunnel` | Object | `<RefCounted>` |
| `_due` | Dictionary | `Dict[1]` |
| `_task` | Dictionary | `Dict[1]` |
| `_cost` | Dictionary | `Dict[1]` |
| `_pass_us` | Dictionary | `Dict[1]` |
| `_step_us` | Dictionary | `Dict[1]` |
| `_step_acc` | Dictionary | `Dict[1]` |
| `_pass_started` | Dictionary | `Dict[1]` |
| `_pass_period` | Dictionary | `Dict[1]` |
| `_attacks` | Dictionary | `Dict[1]` |
| `_last_note` | Dictionary | `Dict[1]` |
| `_last_expand` | Dictionary | `Dict[0]` |
| `_last_best` | Dictionary | `Dict[0]` |
| `_last_sites` | Dictionary | `Dict[0]` |
| `_last_why` | Dictionary | `Dict[0]` |
| `_spend_note` | Dictionary | `Dict[1]` |
| `front_off` | bool | `false` |
| `hook_off` | bool | `false` |
| `war` | Object | `<RefCounted>` |
| `scout` | Object | `<RefCounted>` |
| `build_once_off` | bool | `false` |
| `mounted` | nil | `<RefCounted>` |
| `empty_base` | nil | `<RefCounted>` |
| `hq_home` | nil | `<RefCounted>` |
| `brain` | Object | `<RefCounted>` |
| `knows` | nil | `<RefCounted>` |
| `book` | nil | `<RefCounted>` |
| `_book_closed` | bool | `false` |
| `_prof_t` | float | `0.0` |
| `foe` | Object | `<RefCounted>` |
| `economy` | Object | `<RefCounted>` |
| `strikes_seen` | Dictionary | `Dict[0]` |
| `_beaten_since` | Dictionary | `Dict[0]` |
| `_fort` | Dictionary | `Dict[0]` |
| `_fort_truck` | Dictionary | `Dict[0]` |
| `lorries_back` | Dictionary | `Dict[0]` |
| `answers` | Dictionary | `Dict[0]` |
| `lorries_held` | Dictionary | `Dict[0]` |
| `_hit_t` | Dictionary | `Dict[0]` |
| `_scatter_t` | float | `0.9` |
| `_earned_hist` | Dictionary | `Dict[1]` |
| `_income_rate` | Dictionary | `Dict[1]` |
| `_scout_bearing` | Dictionary | `Dict[0]` |
| `_last_attack` | Dictionary | `Dict[0]` |
| `_expand_blocked` | Dictionary | `Dict[0]` |
| `_stakes` | Dictionary | `Dict[0]` |
| `_stake_failed` | Dictionary | `Dict[0]` |
| `_party_ok` | Dictionary | `Dict[0]` |
| `_party_lost` | Dictionary | `Dict[0]` |
| `_leap_looked` | Dictionary | `Dict[0]` |
| `_last_leap` | Dictionary | `Dict[0]` |
| `leaps` | Dictionary | `Dict[0]` |
| `_docks_scan` | Dictionary | `Dict[0]` |
| `_aa_alive` | Dictionary | `Dict[0]` |
| `_aa_lost_t` | Dictionary | `Dict[0]` |
| `_hub` | Dictionary | `Dict[1]` |
| `_hub_rival` | Dictionary | `Dict[0]` |
| `_hub_asked` | Dictionary | `Dict[1]` |
| `_fought` | Dictionary | `Dict[0]` |
| `_hooks` | Dictionary | `Dict[0]` |
| `_map_t` | Dictionary | `Dict[1]` |

</details>

<details><summary>methods</summary>

- `_owns_base(team)`
- `setup(g)`
- `_general_kind(team)`
- `note_death(who)`
- `note_air_strike(b)`
- `strike_threat(team)`
- `_pic(team)`
- `_make_picture(team)`
- `opponent(team)`
- `note_lorry_lost(team, at, truck, truck_id)`
- `road_hot(team, f)`
- `_near_path(p, path, r)`
- `_armour_threat(team)`
- `_queued_class(team, kind)`
- `_anti_armour_want(team)`
- `_answer_armour(team, p)`
- `_lorry_hold(team)`
- `_surrenders(team)`
- `_can_buy(team)`
- `_beaten(team)`
- `_strongest_other(team)`
- `runs(team)`
- `on_side_out(team)`
- `_strength_of(team)`
- `_fortified_far(team)`
- `_base_distance(team, at)`
- `_fort_truck_of(team, trucks, at)`
- `_fort_spot(at, bearing)`
- `_truck_away(a)`
- `_answer_air(team)`
- `_answer_tank(team, p)`
- `_tank_answer_due(team)`
- `_restore_lorry(team)`
- `note_hit(f, from, amount)`
- `_log_hit(f, from, amount)`
- `general(team)`
- `effective(team)`
- `close_book()`
- `_exit_tree()`
- `_physics_process(delta)`
- `idle_step(budget_us)`
- `_step_team(team)`
- `one_army(team)`
- `_run_step(team, step)`
- `_track_income(team)`
- `income_rate(team)`
- `_plan_team(team)`
- `_take_production(team)`
- `intel(team)`
- `threat_at(picture, at, r)`
- `_behind_the_line(team, at)`
- `_gk(team)`
- `_deal(team, p)`
- `_man_nests(team)`
- `_man_towers(team)`
- `_man_bunkers(team)`
- `_executors(team, p)`
- `_scout_point(team)`
- `_is_attack(task)`
- `_deliberate_attack(team, p, jobs, free, from_at)`
- `_jobs(team, picture, p)`
- `_storm_targets(team, picture, p)`
- `_nearest_enemy_cell(team)`
- `_flat(v)`
- `_garrison_point(team, f)`
- `_screen_point(team, focus, from, taken)`
- `_open_work_near(team, at, r)`
- `_interdict_points(team)`
- `_feint_target(team, jobs)`
- `_assign(sq, job)`
- `_post_line(sq, f, at)`
- `_post_screen(sq, at)`
- `_post_cells(sq, cells, centre)`
- `post_stance(team, at, m)`
- `_release_line(sq)`
- `_release_if_line(sq)`
- `_lines_held(team)`
- `_assign_tunnel_party(sq, job, was)`
- `_party_key(sq, m, face)`
- `_replace_losses(team, p)`
- `_open_first_base(team, picture, p)`
- `_first_barracks(team, p)`
- `_relink(team, picture, p)`
- `_by_radar(team)`
- `_may_build(team, kind)`
- `_wants_radar(team, p)`
- `ceiling(team, p)`
- `at_ceiling(team, p)`
- `_start_base(team, at)`
- `staking_party(team)`
- `stake_point(team)`
- `_advance_stake(team)`
- `_stake_short_site(team, at)`
- `_avoided(team, at)`
- `_consider_leap(team, picture, p)`
- `_place_facility(team, kind, p, only)`
- `_staking(team, kind)`
- `_first_squad_quick(team, shed)`
- `_order_infantry(team, p, urgent, hold, room)`
- `_order_armour(team, p, hold, tank_first, only_role)`
- `_order_radar(team, hold)`
- `_radar_site(team)`
- `_order_ammo_truck(team)`
- `thin_bases(team, p)`
- `bases_dry(team, p)`
- `ammo_short(team, p)`
- `_place_ammo_trucks(team)`
- `pad_aircraft(team)`
- `_specialist_want(team, p)`
- `_engineer_want(team)`
- `_aircraft(team)`
- `_can_produce(team, trainer, unit)`
- `bridge_tanks(team)`
- `_docks_site(team)`
- `_docks_spots(team, arena)`
- `_air_defence_want(team)`
- `_air_seen(team)`
- `_order_unit(team, trainer, unit, hold)`
- `_class_count(team, kind)`
- `_pick_weighted(team, weights, trainer)`
- `_unit_allowed(team, trainer, unit)`
- `_standing(team, trainer)`
- `_unit_tool(trainer, unit)`
- `_unit_cost(trainer, unit, team)`
- `_best_site(team, picture, p, choosy, bridge, ignore_cap)`
- `_site_seen_ok(team, at, pre)`
- `_bridges(at, bridge, reach)`
- `_spaced_ok(at, team, spacing)`
- `_road_ok(at)`
- `_site_score(team, at, picture, home, away, p, spacing, opening, front, pre)`
- `_site_pre(team)`
- `_facility_site(team, kind)`
- `_shed_site(team, kind)`
- `_ring_site(team, kind, bases, keep_off)`
- `forward_kind(kind)`
- `_hub_order(team, kind, bases)`
- `_hub_proj(team, at)`
- `forward_hub(team)`
- `_forward_hub(team, now)`
- `base_contested(team, f)`
- `_has_base(team)`
- `_bases(team)`
- `_unbuilt(team)`
- `_has_dark_base(team)`
- `_dark_bases(team)`
- `_men(team)`
- `armour_short(team)`
- `tank_want(team)`
- `tank_short(team)`
- `tank_in_reach(team, hold)`
- `tank_cost(team)`
- `_tanks(team)`
- `_hulls(team)`
- `battery_unit(team)`
- `_batteries(team)`
- `_stocked_base(team, from)`
- `_my_squads(team)`
- `_nearest(pool, to)`
- `_team_centre(team)`
- `_gate_of(team)`
- `_enemy_of(team)`
- `_enemy_ground(team)`
- `_forward_bearing(team)`
- `front_line(team)`
- `line_frame(ours, theirs, spacing)`
- `_known_enemy_ground(team)`
- `_line_score(at, front, s)`
- `_hook_state(team, at)`
- `_hook_point(team, at, back, sgn)`
- `_open_side(team, at, back)`
- `_known_line_near(team, p, r)`
- `_flank_sign(c, at, want)`
- `_flank_job(team, sq, target, at, back, sgn, by)`
- `_fallback_focus(team)`
- `_now()`
- `summary(team)`
- `_summary_own(team)`
- `mind_summary(team)`
- `_mind_summary_own(team)`
- `_print_map(team)`
- `_work_state(team)`

</details>

### /root/Main/BloodMist
class `MultiMeshInstance3D` · script `res://scripts/fx/blood_mist.gd`  
21 properties · 21 methods · signals: none

<details><summary>properties</summary>

| property | type | value at dump |
|---|---|---|
| `_mm` | Object | `<MultiMesh>` |
| `_mat` | Object | `<ShaderMaterial>` |
| `_cur_d` | int | `0` |
| `_cur_p` | int | `300` |
| `_now` | float | `0.0` |
| `_live_until` | float | `-1.0` |
| `_dies` | 32 | `[-1.0, -1.0, -1.0, -1.0, -1.0, -1.0, -1.0, -1.0, -1.0, -1.0,` |
| `_rng` | Object | `<RandomNumberGenerator>` |
| `_style` | int | `-1` |
| `_sun_dir` | Vector3 | `(inf, inf, inf)` |
| `_wind` | Vector3 | `(inf, inf, inf)` |
| `_box_a` | 16 | `[P: (0.0, 0.0, 0.0), S: (0.0, 0.0, 0.0)]` |
| `_box_b` | 16 | `[P: (0.0, 0.0, 0.0), S: (0.0, 0.0, 0.0)]` |
| `_has_a` | bool | `false` |
| `_has_b` | bool | `false` |
| `_window_end` | float | `0.0` |
| `_warm` | bool | `false` |
| `_burst` | nil | `<Node3D>` |
| `_burst_made` | bool | `true` |
| `_dust` | nil | `<Node3D>` |
| `_sun_ray` | Object | `<PhysicsRayQueryParameters3D>` |

</details>

<details><summary>methods</summary>

- `_dust_share(fallback)`
- `of(g)`
- `drop(g)`
- `spray(g, at, dir, dmg, s)`
- `_init()`
- `_ready()`
- `_make_burst()`
- `_make_dust(host, st)`
- `_exit_tree()`
- `_notification(what)`
- `_share_noise()`
- `_look_up()`
- `_spray(at, dir, dmg, s)`
- `_in_shade(p)`
- `_jitter(r)`
- `_put(at, vel, kind, size, grow, life, alpha, drag, fall, shade)`
- `_fit()`
- `_process(delta)`
- `warm_speck(at)`
- `warm_end()`
- `live_count()`

</details>

### /root/Main/Command
class `Node3D` · script `res://scripts/ui/command.gd`  
257 properties · 716 methods · signals: none

<details><summary>properties</summary>

| property | type | value at dump |
|---|---|---|
| `_hc_alerts` | Object | `<CanvasLayer>` |
| `_nuke_clock` | Object | `<CanvasLayer>` |
| `game` | Object | `<Node3D>` |
| `trench` | Object | `<Node3D>` |
| `net_mouse` | nil | `<null>` |
| `net_says` | nil | `<null>` |
| `stage_pointer` | Vector2 | `(inf, inf)` |
| `spectating` | bool | `false` |
| `out_watching` | bool | `false` |
| `team` | int | `0` |
| `force` | int | `0` |
| `orders_only` | bool | `false` |
| `claim_hulls` | bool | `false` |
| `free_strikes` | bool | `false` |
| `build_mode` | bool | `false` |
| `tool` | int | `5` |
| `sandbags` | int | `240` |
| `selected` | int | `0` |
| `squad_held` | bool | `false` |
| `verb` | int | `1` |
| `selected_men` | Array | `Array[8]` |
| `selected_vehicles` | Array | `Array[0]` |
| `_boxing` | bool | `false` |
| `_box_from` | Vector2 | `(838.3333, 481.6667)` |
| `_box_to` | Vector2 | `(838.3333, 481.6667)` |
| `_overlay` | Object | `<Control>` |
| `_site_tags` | Object | `<Control>` |
| `_ui_overlay` | Object | `<Control>` |
| `_reticle` | Object | `<Control>` |
| `_pointer_marks` | Object | `<Control>` |
| `_picking` | Object | `<null>` |
| `_pick_radius` | float | `26.0` |
| `_aiming` | nil | `<null>` |
| `_aim_smoke` | bool | `false` |
| `smoke_screens` | int | `0` |
| `_aim_air` | bool | `false` |
| `_circle_air` | bool | `false` |
| `air_circles` | int | `0` |
| `_dropping` | Array | `Array[0]` |
| `_aim_radius` | float | `22.0` |
| `_fire_press` | Vector2 | `(inf, inf)` |
| `_fire_from` | Vector3 | `(inf, inf, inf)` |
| `_fire_drag` | bool | `false` |
| `_fire_bat` | nil | `<null>` |
| `_standing` | Array | `Array[0]` |
| `_standing_scan` | float | `76.561` |
| `_fire_left` | bool | `false` |
| `_fire_all` | bool | `false` |
| `tos_plan` | Object | `<null>` |
| `_fire_pulses` | Array | `Array[0]` |
| `_fire_on_unit` | Object | `<null>` |
| `_panel` | Object | `<CanvasLayer>` |
| `_build_ring` | Object | `<Control>` |
| `_ride_menu` | Object | `<Control>` |
| `_fort_menu` | Object | `<Control>` |
| `_fort_b` | nil | `<null>` |
| `_fort_men` | Array | `Array[0]` |
| `_block_look` | int | `-1` |
| `_block_click` | Vector3 | `(inf, inf, inf)` |
| `_ride_at` | Object | `<null>` |
| `_stance_menu` | Object | `<Control>` |
| `_ghosts` | Object | `<Node3D>` |
| `_ghost_plan` | Array | `Array[0]` |
| `_pend_men` | Dictionary | `Dict[0]` |
| `_pend_hulls` | Dictionary | `Dict[0]` |
| `_ghost_at` | Vector3 | `(inf, inf, inf)` |
| `_ghost_face` | Vector3 | `(0.0, 0.0, 0.0)` |
| `_ghost_sel` | int | `0` |
| `_ghost_ms` | int | `0` |
| `_defend_press` | Vector3 | `(inf, inf, inf)` |
| `_defend_screen` | Vector2 | `(inf, inf)` |
| `_defend_face` | Vector3 | `(0.0, 0.0, 0.0)` |
| `_defend_hulls` | bool | `false` |
| `_defend_ms` | int | `73433` |
| `_arrival_cache` | Dictionary | `Dict[0]` |
| `_arrival_frame` | int | `-1` |
| `_arrival_left` | int | `0` |
| `_squad_bar` | Object | `<null>` |
| `_unit_marks` | Object | `<CanvasLayer>` |
| `_unit_roster` | Object | `<CanvasLayer>` |
| `_hull_ghosts` | Object | `<Node3D>` |
| `_hull_ghost_plan` | Array | `Array[0]` |
| `_hull_ghost_face` | Vector3 | `(0.0, 0.0, 0.0)` |
| `_hull_ghost_ms` | int | `0` |
| `_nest_face` | Vector3 | `(0.0, 0.0, 0.0)` |
| `_nest_press` | Vector2 | `(inf, inf)` |
| `_nest_ghost` | Object | `<null>` |
| `_nest_ghost_mat` | Object | `<null>` |
| `_nest_xray_mat` | Object | `<null>` |
| `_nest_ok` | bool | `true` |
| `_nest_appear` | float | `1.0` |
| `_nest_site` | Dictionary | `Dict[0]` |
| `_nest_site_from` | 6 | `(-9999, -9999)` |
| `_nest_asked` | Vector3 | `(inf, inf, inf)` |
| `_nest_ghost_gun` | Object | `<null>` |
| `_nest_ghost_lip` | bool | `false` |
| `_nest_why` | String | `` |
| `_rts_sidebar` | Object | `<CanvasLayer>` |
| `order_drag` | nil | `<RefCounted>` |
| `_hold_was_live` | bool | `false` |
| `atgm_drag` | nil | `<RefCounted>` |
| `way_back_drag` | nil | `<null>` |
| `_dragging` | bool | `false` |
| `_erasing` | bool | `false` |
| `_rpress` | Vector2 | `(0.0, 0.0)` |
| `_rdrag` | bool | `false` |
| `_rdrag_far` | bool | `false` |
| `_last_click` | Dictionary | `Dict[0]` |
| `_from` | 6 | `(-9999, -9999)` |
| `_hover` | 6 | `(-9999, -9999)` |
| `_brush_raw` | 35 | `[]` |
| `_erase_path` | 35 | `[]` |
| `_brush` | Dictionary | `Dict[0]` |
| `_brush_flags` | 29 | `[]` |
| `_brush_ok` | bool | `false` |
| `_brush_cost` | int | `0` |
| `_brush_kind` | int | `0` |
| `_brush_style` | int | `0` |
| `_brush_flip` | bool | `false` |
| `_brush_t` | float | `0.0` |
| `_brush_gaps` | Array | `Array[0]` |
| `_brush_gaps_shown` | bool | `false` |
| `_brush_fits` | Dictionary | `Dict[1]` |
| `_brush_hand` | int | `0` |
| `_defence_raw` | 35 | `[]` |
| `_defence_face` | Vector2 | `(0.0, 0.0)` |
| `_defence_kit` | int | `255` |
| `_defence` | Object | `<RefCounted>` |
| `_defence_works` | Object | `<RefCounted>` |
| `_ghost` | Object | `<MeshInstance3D>` |
| `_marks` | Object | `<MeshInstance3D>` |
| `_ink` | Object | `<MeshInstance3D>` |
| `_ghost_mat` | Object | `<StandardMaterial3D>` |
| `_fob_menu` | Object | `<Control>` |
| `_post_panel` | Object | `<Control>` |
| `_tent_menu` | Object | `<Control>` |
| `_site_menu` | Object | `<Control>` |
| `_trench_bar` | Object | `<Control>` |
| `_hover_plate` | Object | `<CanvasLayer>` |
| `_dossier` | Object | `<CanvasLayer>` |
| `_army_bar` | Object | `<null>` |
| `_help_panel` | Object | `<CanvasLayer>` |
| `_guide` | Object | `<CanvasLayer>` |
| `_tutorial` | Object | `<null>` |
| `_glow` | Object | `<MeshInstance3D>` |
| `build_mask` | Object | `<Node3D>` |
| `_glow_mat` | Object | `<StandardMaterial3D>` |
| `_glow_key` | String | `` |
| `_glow_t` | float | `0.0` |
| `selected_fob` | Object | `<null>` |
| `selected_facility` | Object | `<null>` |
| `selected_radar` | Object | `<null>` |
| `_rally_was_up` | bool | `false` |
| `_rearm_was_up` | bool | `false` |
| `_pen_was_up` | bool | `false` |
| `_why_was_up` | bool | `false` |
| `detonated` | int | `0` |
| `ceases` | int | `0` |
| `_strike` | bool | `false` |
| `_strike_from` | Vector3 | `(inf, inf, inf)` |
| `_strike_press` | Vector2 | `(inf, inf)` |
| `_strike_drag` | bool | `false` |
| `_strike_was_up` | bool | `false` |
| `_strike_to_fixed` | Vector3 | `(inf, inf, inf)` |
| `_strike_blind_t` | float | `-1000000000.0` |
| `_strike_clicks` | nil | `<RefCounted>` |
| `_nuke` | bool | `false` |
| `_nuke_from` | Vector3 | `(inf, inf, inf)` |
| `_nuke_press` | Vector2 | `(inf, inf)` |
| `_nuke_drag` | bool | `false` |
| `_my_nuke_target` | Vector3 | `(inf, inf, inf)` |
| `_sf_aim` | Object | `<null>` |
| `_ride_sent` | Array | `Array[0]` |
| `_left_ground_at` | float | `72.3` |
| `_left_told` | int | `0` |
| `_squad_tap` | Dictionary | `Dict[0]` |
| `_held_with` | Dictionary | `Dict[1]` |
| `net_held` | nil | `<null>` |
| `standing_said` | int | `1` |
| `_riders_off` | bool | `false` |
| `direct_plan` | nil | `<null>` |
| `mount_top_tool` | nil | `<null>` |
| `go_codes` | nil | `<null>` |
| `lens` | nil | `<null>` |
| `_rocket_wait` | Array | `Array[0]` |
| `_placing` | int | `0` |
| `_secure_r` | float | `18.0` |
| `_sec_press` | Vector2 | `(inf, inf)` |
| `_sec_from` | Vector3 | `(inf, inf, inf)` |
| `_sec_drag` | bool | `false` |
| `_standing_pressed` | bool | `false` |
| `_standing_dragged` | bool | `false` |
| `_stand_frame` | int | `2772` |
| `_stand_men` | Array | `Array[0]` |
| `standing_preview_up` | bool | `false` |
| `_sec_plan` | Array | `Array[0]` |
| `_sec_plan_at` | Vector3 | `(inf, inf, inf)` |
| `_sec_plan_r` | float | `-1.0` |
| `_sec_plan_ms` | int | `0` |
| `_sec_plan_sel` | int | `-1` |
| `_sec_plan_thing` | nil | `<null>` |
| `secure_plan_us` | int | `0` |
| `_drone_aim` | bool | `false` |
| `_shift_press` | Vector2 | `(inf, inf)` |
| `ghost_plan_us` | int | `0` |
| `_badges` | Dictionary | `Dict[8]` |
| `_markers_mode` | int | `2` |
| `_bubbles` | Object | `<RefCounted>` |
| `_bubbles_were_live` | bool | `true` |
| `marker_probe` | nil | `<null>` |
| `markers_drawn` | int | `0` |
| `_markers_note_until` | float | `0.0` |
| `_markers_note` | String | `` |
| `_line_rows` | int | `1` |
| `_line_lay` | Dictionary | `Dict[0]` |
| `_line_pieces` | Array | `Array[0]` |
| `_line_cost` | int | `0` |
| `_line_ghost` | Array | `Array[0]` |
| `_net_ghost` | Object | `<null>` |
| `_net_ghost_mat` | Object | `<null>` |
| `_net_ghost_key` | String | `` |
| `_bg` | Object | `<null>` |
| `_bg_span` | Object | `<null>` |
| `_bg_tank` | Object | `<null>` |
| `_bg_mat` | Object | `<null>` |
| `_bg_xray` | Object | `<null>` |
| `_bg_plan` | Dictionary | `Dict[0]` |
| `_bg_asked` | Vector3 | `(inf, inf, inf)` |
| `_bg_who` | Object | `<null>` |
| `_bg_wait` | float | `0.0` |
| `_bg_age` | float | `0.0` |
| `_bg_appear` | float | `0.0` |
| `_bg_ok` | bool | `true` |
| `_bg_words` | String | `` |
| `_bg_words_at` | Vector3 | `(inf, inf, inf)` |
| `_bg_words_ok` | bool | `false` |
| `_brush_lines` | Array | `Array[0]` |
| `_brush_keep` | 29 | `[]` |
| `_stake_hover` | 6 | `(-9999, -9999)` |
| `_unstake_press` | Vector2 | `(inf, inf)` |
| `_unstake_path` | 35 | `[]` |
| `_unstake_at` | Vector3 | `(inf, inf, inf)` |
| `_op_place` | nil | `<null>` |
| `_op_base` | Object | `<null>` |
| `_op_was_up` | bool | `false` |
| `_bk_ghost` | Object | `<null>` |
| `_bk_ghost_mat` | Object | `<null>` |
| `_bk_ghost_key` | String | `` |
| `_bk_ghost_t` | float | `-1.0` |
| `_ringed` | Array | `Array[8]` |
| `_line_open` | bool | `false` |
| `_bands` | Array | `Array[0]` |
| `_arcs` | Array | `Array[0]` |
| `_pit_press` | Vector3 | `(inf, inf, inf)` |
| `_pit_face` | Vector3 | `(0.0, 0.0, 0.0)` |
| `_bk_flip_key` | 12 | `(inf, inf, inf, inf)` |
| `_bk_flip_was` | bool | `false` |

</details>

<details><summary>methods</summary>

- `_trainers()`
- `@_aiming_setter(v)`
- `order_drag_of()`
- `atgm_drag_of()`
- `way_back_drag_of()`
- `setup(g)`
- `_open_help()`
- `hover_target()`
- `is_gesturing()`
- `console_width()`
- `panel_rects(with_foot)`
- `select_units(men, hulls, additive)`
- `tool_hull(t)`
- `name_of(t)`
- `tool_note(t)`
- `tool_label(t)`
- `budget()`
- `charge(amount)`
- `refund(amount)`
- `area_tool()`
- `unit_tool(t)`
- `tool_available(t)`
- `is_free_tool(t)`
- `price_of(t)`
- `strikes_ready()`
- `medic_roll(t)`
- `ring_items()`
- `ring_item(t, have)`
- `queue_state(t)`
- `_truck_target()`
- `_fob_buy(f)`
- `_fob_buy_digger(f)`
- `_fob_buy_ammo(f)`
- `_post_buy_runner(f)`
- `_post_buy_medevacs(f)`
- `_fob_dismissed()`
- `_post_train(f, role)`
- `_gun_word(n, word)`
- `_drop_fob()`
- `_man_for_click()`
- `_vehicle_for_click()`
- `_fob_under_mouse()`
- `_post_under_mouse()`
- `_facility_under_mouse()`
- `_rally_click()`
- `_radar_rally_click()`
- `_area_why_up()`
- `_draw_area_why()`
- `_men_gold()`
- `_draw_board_why()`
- `_draw_pit_why()`
- `_pit_hull(pit, hulls)`
- `_draw_rally()`
- `_has_place(cam, at)`
- `_draw_rally_line(cam, from, to, green, shade)`
- `_draw_radar_rally()`
- `_refresh_glow(delta)`
- `_glow_mesh(hosts, r_in, r_out)`
- `tool_locked(t)`
- `_unfinished_shed(kind, mine)`
- `_shed_orphaned(kind, mine)`
- `_cap_weight(t)`
- `_buy_unit(t, play_ring_sound, below)`
- `_log_buy(t, ok, price)`
- `_shed_held(t)`
- `_buy_unit_now(t, play_ring_sound, below)`
- `_draw_casualty_points()`
- `ambulance_why(f)`
- `train_ambulance(f)`
- `medevac_why(f)`
- `train_medevac(f)`
- `_nearest_own_base()`
- `ring_on_b()`
- `open_ring(at)`
- `_ring_refresh()`
- `_ring_chose(t)`
- `_sidebar_chose(t)`
- `_sidebar_cancel(t)`
- `cancel_unit(t)`
- `_ring_dismissed(stop_building)`
- `my_squads()`
- `_mine(o)`
- `selected_squad()`
- `my_vehicles()`
- `my_men()`
- `_aboard_aircraft(m)`
- `_unhandled_input(e)`
- `_alone_before()`
- `_alone_after(before)`
- `_squad_word(sq)`
- `_ended_by_hand(sq, rec)`
- `_order_sig(m)`
- `_take_input(e)`
- `_open_drone_panel(m, e)`
- `_begin_drone_pick(m, e)`
- `_begin_pick()`
- `_relaunch()`
- `_fly_fpv()`
- `_stand_down()`
- `_pick_input(e)`
- `_drop_input(e)`
- `_drop_click(v)`
- `_can_drop(h)`
- `_commit_drop(at)`
- `_drop_plan(at, hinds)`
- `_drop_spot(c, ahead, across, i, n)`
- `_threat_toward(from, team)`
- `_drop_mark(im, at, col)`
- `_grad_under_mouse()`
- `_mortar_under_mouse()`
- `_mortar_click(t)`
- `_nearest_holdable()`
- `_dismount_key()`
- `_guns_off()`
- `_drawn_on(n)`
- `held_gunners()`
- `_nest_under_mouse()`
- `_nest_click(n)`
- `_renet_click(at)`
- `_holding_ammo_truck()`
- `_truck_follow_click()`
- `_truck_follow(m)`
- `_reserve_lorry(v)`
- `_reserve_click()`
- `_grad_click(v)`
- `_begin_fire_mission()`
- `ugv_card()`
- `_ugvs_held()`
- `ugv_card_press()`
- `detonate_ugv(v)`
- `stake_ied(at, to, look, yaw)`
- `detonate_ied(id)`
- `fire_card()`
- `_ceasable_held()`
- `_war_aiming(holder)`
- `fire_card_cease()`
- `_campaign_cease(bats)`
- `fire_card_press()`
- `smoke_card()`
- `smoke_card_press()`
- `air_card()`
- `air_card_press()`
- `_aim_again(bat)`
- `_smoke_pair_held(ready)`
- `_commit_smoke(g, at)`
- `_commit_fire_mission(at)`
- `_campaign_fire(g, at, all)`
- `_let_go_batteries()`
- `_standing_live()`
- `_holds_battery(l)`
- `_tos_plan()`
- `_tos_held()`
- `_open_tos_plan(v)`
- `_commit_tos_plan(v, pts)`
- `_takes_circle(l)`
- `_aim_refusal(l, at)`
- `_aim_note(l, at)`
- `_give_circle(l, at, r)`
- `_gun_target_under_mouse(bat)`
- `_give_unit(l, u)`
- `_commit_fire_unit(at)`
- `_puts_down_on_press(l)`
- `_card_batteries()`
- `_batteries_held()`
- `_fire_press_on(to, e)`
- `_fire_motion()`
- `_fire_release()`
- `_begin_airstrike()`
- `_end_airstrike()`
- `strike_point_ok(at)`
- `toggle_airstrike()`
- `airstrike_active()`
- `_strike_lane()`
- `_laid(from, to, up, dragged)`
- `_strike_blind(lane)`
- `strike_lane(from, to, up, dragged)`
- `lane_up_screen(from, to, up)`
- `_px_metres(at, px)`
- `stage_strike_lane(from, to)`
- `_strike_input(e)`
- `_commit_airstrike(from, to)`
- `_draw_strike_lane(im)`
- `_draw_strike_words()`
- `nukes_ready()`
- `_armed_silo()`
- `silo_flow()`
- `_begin_sf()`
- `sf_aiming()`
- `_draw_sf_words()`
- `_commit_sf(at)`
- `toggle_nuke()`
- `_end_nuke()`
- `nuke_active()`
- `_nuke_lane()`
- `_nuke_input(e)`
- `_commit_nuke(at, heading)`
- `_draw_nuke_rings(im)`
- `_draw_nuke_target(im)`
- `_draw_nuke_words()`
- `_my_operators()`
- `_radio_from(m)`
- `_additive(e)`
- `_order_at(at)`
- `_man_under_mouse()`
- `my_casualties()`
- `_casualty_under_mouse()`
- `_rescue_click(cas)`
- `my_prisoners()`
- `_prisoner_under_mouse()`
- `_free_click(pr)`
- `_hover_free_target()`
- `_enemy_prisoner_under_mouse()`
- `_take_click(pr)`
- `_hover_take_target()`
- `_enemy_under_mouse()`
- `_enemy_vehicle_under_mouse()`
- `_enemy_house_under_mouse()`
- `_looked_into(b)`
- `_den_of(t)`
- `_over_ground(b, sq)`
- `_den_for(sq, den)`
- `_wall_under_mouse()`
- `_force_fire()`
- `_hover_attack_target()`
- `_attack_target_under_mouse()`
- `_enemy_bunker_under_mouse()`
- `_structure_under_mouse()`
- `_selection_can_attack(t)`
- `_attack_under_mouse_click()`
- `_attack_cue_click()`
- `_attack_click(t)`
- `attack_goal_of(m)`
- `_squads_attack_as_order(sqs, t, is_house)`
- `_watchers_in(b, sq)`
- `_squad_attack(sq, t, is_house)`
- `_attack_mark_at(t)`
- `_work_under_mouse()`
- `_mine_to_build(c)`
- `_site_at(p)`
- `_build_click(c)`
- `_salvage_click(v)`
- `_held_engineers()`
- `_wreck_under_mouse()`
- `_digger_work_under_mouse()`
- `_held_diggers()`
- `_squads_to_work(men, at)`
- `_log_crew(men, at, how)`
- `_site_tool(t)`
- `_held_squad_men()`
- `_repair_under_mouse()`
- `_gear_under_mouse()`
- `_gear_click(v)`
- `_gear_order(v)`
- `_repair_click(t)`
- `_repair_order(t)`
- `_vehicle_under_mouse()`
- `_mountable_under_mouse()`
- `_falling_under_mouse()`
- `_transport_under_mouse()`
- `_transport_click(v)`
- `_mounted_now(v)`
- `_mount_under_way(v)`
- `_pickup_click(b)`
- `_offer_ride(v)`
- `_ride_seats(v)`
- `_ride_chose(what)`
- `_cover_click(v)`
- `_bay_for_click(v)`
- `_cover_hull(v)`
- `_ride_dismissed()`
- `_load(v)`
- `_unload(v)`
- `unload_hull(v)`
- `_boarding_before()`
- `_boarding_after(before)`
- `_voice_unit()`
- `_say(act)`
- `_net_send(fn, args)`
- `_net_commit()`
- `_post_click()`
- `_click_select(_at, additive)`
- `_box_select(a, b, additive)`
- `_select_squad_of(m, additive)`
- `squad_click()`
- `hull_holds_squad()`
- `squad_for_hull_click(veh, alt)`
- `_pick_squad_of(m, additive)`
- `_pick_mark(e, additive)`
- `_pick_kind(e, additive)`
- `hold_units(squads, hulls, additive, look)`
- `_box_to_squads()`
- `held_squads()`
- `_our_squad(sq)`
- `_ours_formed(sq)`
- `_hold_squad(sq, additive)`
- `select_squad(sq, look, additive)`
- `select_squads(sqs, look, additive)`
- `create_squad()`
- `_one_squad_held()`
- `assign_group(n)`
- `_group_on_map(n, sq)`
- `dismount_squad(sq)`
- `mount_squad(sq)`
- `detach_hull(v)`
- `disband_squad(sq)`
- `make_leader(m)`
- `set_formation(sq, shape)`
- `set_assault_play(sq, i)`
- `set_standing(sq, k)`
- `set_ammo_orders(x, which, value)`
- `cycle_standing(sq)`
- `_standing_secure_men()`
- `_secure_cap()`
- `_standing_press_on(to)`
- `_standing_release()`
- `_standing_cancel()`
- `_squad_key(e)`
- `_expand_to_squads()`
- `_pend(men, hulls, at)`
- `_man_line_end(m)`
- `_pend_at(book, k, now_end)`
- `squad_end_of(m)`
- `_order_squads_to(at, face, skip)`
- `_squad_points(at, face, skip)`
- `_ghost_men_plan(at, face)`
- `_follow_selection()`
- `_camera_follow_target()`
- `_prune_selection()`
- `set_digger_auto(v, on)`
- `land_hull(v)`
- `order_way_back(pts, mode)`
- `order_held_to(at)`
- `_order_vehicles_to(at, face)`
- `_claim(v)`
- `_hull_spot(to, i)`
- `_hull_plan(to, hulls_in, face)`
- `_hull_ghost_turn(v, spot, face)`
- `_wheel_arrival(v, spot)`
- `_hull_stage(v, spot, plan, ahead)`
- `_seg_hits_box(p, q, half)`
- `_hull_ground(p, to, hull)`
- `stamp_his(things)`
- `_order_men_to(at, face, spots)`
- `_riders_held()`
- `_net_held_less(riders)`
- `_ride_of(m)`
- `_order_men_now(at, face, spots)`
- `_move_past_held(at)`
- `_squads_up(at, sqs, taken)`
- `_sent_up_alone(up_sqs)`
- `_plan_for(at, face)`
- `_apply_plan(plan)`
- `_parl_floor_plan(pl, to, men, f)`
- `_men_plan(at, men_in, face)`
- `_line_spots(to, face, n)`
- `_standable(p, to)`
- `_default_face(to, men)`
- `_slot_face(slot, face)`
- `_any_defending(men)`
- `_selection_key()`
- `_men_key(men)`
- `_order_plan(at, wire)`
- `_free_slot_at(p, m)`
- `_stance_click(who)`
- `stance_rows()`
- `_open_wheel(by_key)`
- `open_wheel_by_key()`
- `_hull_wheel_click()`
- `wheel_rows()`
- `_stance_chose(st)`
- `_set_stance(st)`
- `mount_top_tool_of()`
- `mount_top_up()`
- `mount_top_offered()`
- `mount_top(v)`
- `_draw_mount_top()`
- `launchers_on_top()`
- `get_off_top()`
- `direct_plan_of()`
- `_with_hand(fn, args)`
- `direct_card()`
- `direct_card_press(which)`
- `go_codes_of()`
- `lens_of()`
- `_give(fn, args)`
- `_give_here(fn, args)`
- `_any_field()`
- `_direct_first()`
- `_hulls_first()`
- `hull_hand(take)`
- `direct_posture(p)`
- `direct_rule(r)`
- `direct_field(at, r)`
- `direct_field_clear()`
- `direct_get_him(cas)`
- `direct_bound(at, fire_at, r)`
- `direct_breach(b, idx)`
- `direct_blow(b, at, normal)`
- `hull_direct(turn_on)`
- `hull_pop()`
- `hull_shell(at)`
- `hull_cease()`
- `_direct_cease_hand()`
- `direct_rows()`
- `direct_row_chose(i)`
- `set_direct(turn_on)`
- `_stand_ins_direct(men, turn_on)`
- `_direct_men_for_order()`
- `_direct_plan(at, face, dm)`
- `_send_direct(at, face, dm, wire)`
- `_order_direct(at, face, wire)`
- `direct_throw(kind, at)`
- `direct_rocket(at)`
- `_rocket_now(s, at)`
- `_rocket_wait_tick()`
- `direct_suppress(at, r)`
- `direct_cease()`
- `order_rows()`
- `held_recons()`
- `recon_rows()`
- `recon_order(on)`
- `recon_drone(op, at)`
- `_begin_drone_aim()`
- `_end_drone_aim()`
- `_drone_aim_input(e)`
- `_draw_drone_aim(im)`
- `_draw_drone_words()`
- `scope_order()`
- `scope_net(op, at, zero)`
- `held_atgms()`
- `atgm_row()`
- `atgm_order(set_up)`
- `atgm_place(at, face)`
- `_right_tail()`
- `_order_chose(i)`
- `placing_order()`
- `_end_placing()`
- `_place_input(e)`
- `_sec_motion()`
- `_secure_thing_under()`
- `_commit_attack(at)`
- `_attack_point(at)`
- `_commit_secure(at, r, thing)`
- `_order_attack(at)`
- `_order_secure(at, r, thing, lay)`
- `_secure_plan(at, r, men_in, thing)`
- `_plan_teams(men)`
- `_team_plan(cand, teams, c, r, face, thing)`
- `_pos_of(grp, face)`
- `_pos_q(P, n)`
- `_pos_pick(poss, teams)`
- `_pos_pair(P, Q)`
- `_flat_dist(a, b)`
- `_covers_from(p, face)`
- `_update_secure_ghosts(men)`
- `_draw_placing(im)`
- `_draw_secure_preview(im)`
- `_queue_click()`
- `_queue_move(at)`
- `_draw_routes(im)`
- `_route_leg(im, a, b, col)`
- `_shift_click(e)`
- `_defend_press_on(to)`
- `_hulls_face_at(to)`
- `_defend_motion()`
- `_defend_release()`
- `_update_hull_ghosts()`
- `_plain_plan(to, hulls_in)`
- `_hulls_sent()`
- `_hull_arrival(v, spot)`
- `_update_ghosts(busy)`
- `_ghost_point(busy)`
- `_plain_click_point(busy)`
- `_ghost_disc(im, at, r, col)`
- `_post_mark(im, at, col)`
- `_draw_stance_chip()`
- `order_tunnel(down, hatch)`
- `_hatch_under_mouse()`
- `known_hatch_at(p)`
- `hatch_known(hatch)`
- `_hatch_click(hatch)`
- `_hatch_way(hatch)`
- `_hover_hatch_target()`
- `held_on_storey(below)`
- `blow_charge(cell)`
- `_cover_at(to, slots)`
- `_order_in_channel(at)`
- `_channel_spots(to, n)`
- `_order_below(at)`
- `_below_plan(at, men_in, face)`
- `_storey_target(at, direct)`
- `_house_roof_point(from, dir)`
- `_house_storey(at)`
- `_house_storey_slots(b, to, bodies)`
- `_roof_spot(b, to, i)`
- `_direct_held()`
- `_slots_near(to, men)`
- `_in_left_line(p, left)`
- `_best_slot_for(m, to, slots, taken, face)`
- `_open_spot(to, i)`
- `_capture_target()`
- `_capture_click()`
- `_garrison_click(b, ask)`
- `_garrison(b, men, fortify)`
- `_garrison_block(b, men)`
- `_take_block(b, men, bodies, look, at)`
- `_block_target(ob, db)`
- `_block_aim(blk)`
- `_fort_chose(what)`
- `_fort_begun(b)`
- `_fortified(b)`
- `_tower_click(t)`
- `_medic_click(at)`
- `_dug_click(f, at, face)`
- `_dug_point(b)`
- `_own_dug_under_mouse()`
- `_dug_marks(im, b)`
- `_dug_post(im, at, w, col)`
- `_bunker_click(b)`
- `_window_slots(b)`
- `_door_spots(b)`
- `_spare_spot(b, i)`
- `_is_selected(who)`
- `redraw_men_overlay()`
- `_note_now(word)`
- `unit_ui_on()`
- `toggle_unit_ui()`
- `_pick_note(word)`
- `_draw_badges()`
- `_gauge_live()`
- `_draw_gauges(cam, badge_scale)`
- `_drawn(n)`
- `_one_badge(cam, who, at, up, glyph, is_vehicle, team, now, seen, display_scale)`
- `_rank_of(who)`
- `_draw_unit_markers(cam, badge_scale)`
- `_draw_note()`
- `_draw_markers_note(now)`
- `release_stuck_input()`
- `cancel_build()`
- `_abort_drag()`
- `_undo_click()`
- `_commit()`
- `brush_ready()`
- `brush_active()`
- `defence_active()`
- `defence_works()`
- `brush_status()`
- `_brush_front()`
- `_brush_each(kind)`
- `_brush_tick(delta)`
- `_brush_path(raw)`
- `_brush_lay()`
- `step_brush_style(by)`
- `set_brush_style(style)`
- `set_brush_kind(kind)`
- `flip_brush()`
- `_remake_brush(preview)`
- `_fit()`
- `_commit_brush()`
- `_stamp_outline()`
- `_stamp_at(c)`
- `_stamp_ok(pts)`
- `_brush_stamp()`
- `_brush_erase(path, structures)`
- `_ghost_brush(v, n, cl)`
- `_ghost_seg(v, n, cl, a, b, w, col)`
- `line_tool_active()`
- `stroke_active()`
- `_line_job()`
- `_line_opts()`
- `_tool_of_job(job)`
- `_line_erasable(L, laid)`
- `_line_price(L)`
- `_remake_line()`
- `_commit_line()`
- `_line_erase(path)`
- `_ghost_line(v, n, cl)`
- `_ghost_line_erase(v, n, cl)`
- `_place_line_ghosts(traps)`
- `_place_net_ghost()`
- `_line_status()`
- `_nest_tool()`
- `_nest_aiming()`
- `_nest_facing(c)`
- `_nest_snap()`
- `_lip_site_ok()`
- `_nest_motion()`
- `_commit_nest()`
- `_open_nest_ok(c)`
- `_ghost_nest(v, n, cl)`
- `_draw_nest_why()`
- `_nest_ghost_node()`
- `_nest_gun_ghost()`
- `_place_nest_ghost(at, yaw, ok, lip, base_yaw)`
- `_tick_nest_ghost(delta)`
- `_on_river(at)`
- `_held_bridge_tank(at, free_only)`
- `_tick_bridge_ghost(delta)`
- `_bridge_ghost_hide()`
- `_bridge_ghost_node(bl)`
- `_show_bridge_ghost(bl, plan, delta)`
- `_draw_bridge_why()`
- `_place_at(c)`
- `_erase_at(c)`
- `_structure_under(p)`
- `_site_owner(c)`
- `_erase_px()`
- `_may_erase(o)`
- `_may_demolish(o)`
- `_ally_force()`
- `_ally_owns(o)`
- `_structure_rect(o)`
- `_demolish(o, how)`
- `_paid_for(o)`
- `_stake_at(p)`
- `cancel_stake(key)`
- `stake_refund(key)`
- `erase_stakes(path)`
- `undo_stroke()`
- `can_undo_stroke()`
- `_stake_key()`
- `_open_site(o)`
- `_site_cancel(o)`
- `cancel_site(o)`
- `site_refund(o)`
- `_clear_site_orders(foot)`
- `_erasable_at(c, o)`
- `_ghost_erase(v, n, cl)`
- `_ghost_structure(v, n, cl, o)`
- `_structures_along(path)`
- `_brush_split()`
- `_brush_take(dense, a, b, ea, eb, tries)`
- `_corners(pts)`
- `_dashed_square(im, at, h, col)`
- `_commit_area()`
- `op_place()`
- `_commit_outpost()`
- `_op_link(post, base)`
- `_crew_site(c)`
- `_can_crew(br)`
- `_area_error(at, pit_yaw, bk_flip)`
- `ground_error(t, at, side)`
- `mask_tool()`
- `_area_pad()`
- `_can_place(c)`
- `_tunnel_plan(line)`
- `_commit_tunnel(line)`
- `_ghost_sandbags(v, n, cl, at, why)`
- `_ghost_area(v, n, cl)`
- `_ghost_docks(v, n, cl, at, col)`
- `_ghost_radar(v, n, cl, at, col)`
- `_ghost_spacing(v, n, cl)`
- `_ghost_dashes(v, n, cl, at, r, col)`
- `_ghost_pit(v, n, cl, at, why)`
- `_ghost_tower(v, n, cl, at, why)`
- `_ghost_bunker(v, n, cl, at, why)`
- `_refresh_ghost()`
- `_process(_delta)`
- `_sync_rings()`
- `_draw_supply(im)`
- `_line(im, a, b, col)`
- `_gather_aircraft(im, brackets)`
- `_draw_aircraft_only(im)`
- `_draw_markers()`
- `_offer_pointer(board, hatch, medic, free, take, build, house, attack)`
- `_draw_lines(im, sq, ops, brackets)`
- `_draw_box()`
- `_area_ring(im, at, r, col)`
- `_fire_dots(im, c, r, dot)`
- `_draw_standing(im)`
- `_draw_gun_mark(im, u, ok)`
- `_draw_smoke_plan(im, at, r, ok)`
- `_draw_fire_circle(im, at, r, ok)`
- `_draw_fire_words()`
- `_hover_board_target()`
- `_board_under_mouse()`
- `_hover_build_target()`
- `_working_men()`
- `_hover_garrison_target()`
- `_means_upstairs(b, at, direct)`
- `_hover_medic_target()`
- `_board_chevrons(im, at, up)`
- `_across(r, u, a, b)`
- `_medic_cross(im, at)`
- `_take_mark(im, at)`
- `_free_mark(im, at)`
- `_garrison_house(im, at, col)`
- `_attack_reticle(im, at, col, k)`
- `_hammer(im, at, col, k)`
- `_drone_bracket(im, at, col)`
- `_line_begin(im)`
- `_never_empty(im, n)`
- `_bar(im, from, to, across, w, col)`
- `_dashed_ring(im, at, r, col)`
- `_holds_body(b)`
- `_mortar_held(mt)`
- `_drone_held(d)`
- `_my_mortars()`
- `_queue_attack_arcs(t)`
- `_deck_at(at)`
- `_arc_dots(im, from, to, col)`
- `_band_ring(im, at, r, col)`
- `_solid_ring(im, at, r, col)`
- `_ring(im, at, r, col)`
- `pointer()`
- `reticle_up()`
- `_ground_under_mouse()`
- `_floor_under_mouse()`
- `_area_at()`
- `_pit_motion()`
- `_pit_yaw()`
- `_bunker_flip(at)`
- `_dump_below(at)`
- `_plane_y()`
- `_on_this_storey(m)`
- `_cell_under_mouse()`

</details>

### /root/Main/Command/@MeshInstance3D@17231
class `MeshInstance3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Command/@MeshInstance3D@17232
class `MeshInstance3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Command/OrderInk
class `MeshInstance3D` · script `res://scripts/ui/order_ink.gd`  
21 properties · 26 methods · signals: none

<details><summary>properties</summary>

| property | type | value at dump |
|---|---|---|
| `_im` | Object | `<ImmediateMesh>` |
| `_edge` | Object | `<ShaderMaterial>` |
| `_ink` | Object | `<ShaderMaterial>` |
| `_open` | bool | `false` |
| `_drew` | bool | `true` |
| `_game` | Object | `<Node3D>` |
| `_prepped` | bool | `true` |
| `_cam` | Object | `<Camera3D>` |
| `_ortho` | bool | `true` |
| `_f` | Vector3 | `(-0.577353, -0.577345, -0.577353)` |
| `_right` | Vector3 | `(0.707107, 0.0, -0.707107)` |
| `_up` | Vector3 | `(-0.408244, 0.816501, -0.408244)` |
| `_eye` | Vector3 | `(-67.65587, 36.63469, -211.3692)` |
| `_ppm` | float | `25.0` |
| `_ground` | int | `12` |
| `_inks` | Array | `Array[3]` |
| `_born` | Dictionary | `Dict[8]` |
| `_frame` | int | `773` |
| `_clock` | float | `8.48212433333332` |
| `_wants` | Array | `Array[0]` |
| `strokes` | int | `11` |

</details>

<details><summary>methods</summary>

- `_init()`
- `palette(style, autumn, below)`
- `ink(kind, a)`
- `begin(game)`
- `_prep()`
- `end()`
- `age(key, to)`
- `wiped(a)`
- `_px(p)`
- `_seen(p)`
- `_quad(p00, p10, p11, p01, u0, u1, v0, v1, k, col)`
- `seg(a, b, col, cut_a, cut_b, code, len_px)`
- `_reach(ab, d)`
- `_axes(c, r, least)`
- `_mark(c, ab, col, filled)`
- `dot(c, col, r)`
- `ring(c, col, r)`
- `_mark_r(kind)`
- `mark(at, kind, col, r)`
- `order(from, to, col, kind, marked, clear, r, key)`
- `want(from, to, col, kind, key, marked, clear)`
- `flush()`
- `_flat(a, b)`
- `_group(gr)`
- `routes(cl)`
- `leg(from, to, col, from_r)`

</details>

### /root/Main/Command/@CanvasLayer@17233
class `CanvasLayer` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Command/@CanvasLayer@17233/SiteTags
class `Control` · script `res://scripts/ui/site_tags.gd`  
6 properties · 24 methods · signals: none

<details><summary>properties</summary>

| property | type | value at dump |
|---|---|---|
| `command` | Object | `<Node3D>` |
| `_born` | Dictionary | `Dict[0]` |
| `_done_at` | Dictionary | `Dict[0]` |
| `_shape` | Dictionary | `Dict[0]` |
| `_sig` | 33 | `[-67.6558685302734, 36.634693145752, -211.369201660156, 0.57` |
| `_items` | Array | `Array[1]` |

</details>

<details><summary>methods</summary>

- `ui_look_changed()`
- `_ready()`
- `_game()`
- `_allowed(g)`
- `_process(_delta)`
- `_gather(g, now)`
- `_take(out, seen, o, built, cell, men, halted, t, now, open_on)`
- `_draw()`
- `outline(o, done)`
- `place(cam, it, s)`
- `draw_tag(c, m, done, men, tone, alpha, s)`
- `draw_ammo(c, m, ammo, tone, alpha, s)`
- `_pill(si, w)`
- `new_look()`
- `_round_box(b, r)`
- `_rim(pen, b, r)`
- `_ink(tone)`
- `_man_w(s, tone)`
- `_body(si, tw, tone)`
- `_arc(si, pct, tone)`
- `_solid(pen, poly, cols, feather)`
- `_circle(m, r, steps)`
- `_flat(col, n)`
- `_man(pen, m, s, col)`

</details>

### /root/Main/Command/@CanvasLayer@17233/PostMarks
class `Control` · script `res://scripts/ui/post_marks.gd`  
6 properties · 9 methods · signals: none

<details><summary>properties</summary>

| property | type | value at dump |
|---|---|---|
| `command` | Object | `<Node3D>` |
| `_hp` | Dictionary | `Dict[0]` |
| `_hurt` | Dictionary | `Dict[0]` |
| `_runs` | Dictionary | `Dict[0]` |
| `_items` | Array | `Array[0]` |
| `_sig` | 33 | `[]` |

</details>

<details><summary>methods</summary>

- `_init(cmd)`
- `_ready()`
- `_game()`
- `_allowed(g)`
- `_process(_delta)`
- `_gather(g, cam)`
- `_say_run(net, f, ammo, supply)`
- `_put(cam, at, word, ink, bar)`
- `_draw()`

</details>

### /root/Main/Command/@CanvasLayer@17233/WorldTags
class `Control` · script `res://scripts/ui/world_tags.gd`  
3 properties · 11 methods · signals: none

<details><summary>properties</summary>

| property | type | value at dump |
|---|---|---|
| `command` | Object | `<Node3D>` |
| `_items` | Array | `Array[0]` |
| `_sig` | 33 | `[]` |

</details>

<details><summary>methods</summary>

- `_init(cmd)`
- `_ready()`
- `_game()`
- `_allowed(g)`
- `_process(_delta)`
- `_gather(g, cam)`
- `_put(cam, at, lines, bar)`
- `_draw()`
- `_width(line, px)`
- `_pane(p, lines, bar)`
- `side_ink(c)`

</details>

### /root/Main/Command/@CanvasLayer@17233/@Control@17235
class `Control` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Command/@CanvasLayer@17236
class `CanvasLayer` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Command/@CanvasLayer@17236/@Control@17237
class `Control` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Command/@CanvasLayer@17236/AttackReticle
class `Control` · script `res://scripts/ui/attack_reticle.gd`  
14 properties · 16 methods · signals: none

<details><summary>properties</summary>

| property | type | value at dump |
|---|---|---|
| `command` | nil | `<Node3D>` |
| `_want` | nil | `<null>` |
| `_want_frame` | int | `2772` |
| `_up` | float | `0.0` |
| `_over_key` | nil | `<null>` |
| `_clock` | float | `8.48212433333332` |
| `_swap_at` | float | `-100.0` |
| `_fire_at` | float | `-100.0` |
| `_fire_pending` | bool | `false` |
| `_echo_world` | Vector3 | `(inf, inf, inf)` |
| `_echo_px` | Vector2 | `(inf, inf)` |
| `_arrow_off` | bool | `false` |
| `_drawn` | bool | `false` |
| `_drawn_at` | Vector2 | `(inf, inf)` |

</details>

<details><summary>methods</summary>

- `_ready()`
- `offer(t)`
- `is_up()`
- `fire(t)`
- `_process(delta)`
- `_notification(what)`
- `_allowed()`
- `_key(t)`
- `_middle(t)`
- `_depth_point(t)`
- `_arrow(off)`
- `_draw()`
- `_bite(age)`
- `_ticks(at, r0, r1, w, col, a)`
- `_out_cubic(x)`
- `_out_back(x)`

</details>

### /root/Main/Command/@CanvasLayer@17236/PointerMarks
class `Control` · script `res://scripts/ui/pointer_marks.gd`  
15 properties · 15 methods · signals: none

<details><summary>properties</summary>

| property | type | value at dump |
|---|---|---|
| `command` | nil | `<Node3D>` |
| `_want` | int | `0` |
| `_want_key` | nil | `<null>` |
| `_want_frame` | int | `2772` |
| `_kind` | int | `0` |
| `_key` | nil | `<null>` |
| `_up` | float | `0.0` |
| `_clock` | float | `8.48212433333332` |
| `_swap_at` | float | `-100.0` |
| `_fire_at` | float | `-100.0` |
| `_fire_pending` | bool | `false` |
| `_arrow_off` | bool | `false` |
| `_drawn` | bool | `false` |
| `_drawn_at` | Vector2 | `(inf, inf)` |
| `bites` | int | `0` |

</details>

<details><summary>methods</summary>

- `_ready()`
- `offer(kind, key)`
- `is_up()`
- `shown()`
- `_input(e)`
- `bite()`
- `_process(delta)`
- `_notification(what)`
- `_allowed()`
- `_arrow(off)`
- `_draw()`
- `paint(ci, kind, at, k, a, heat)`
- `_stroke(ci, at, k, pts, w, col, a)`
- `_bite(age)`
- `_out_cubic(x)`

</details>

### /root/Main/Command/DronePanel
class `CanvasLayer` · script `res://scripts/ui/drone_panel.gd`  
12 properties · 12 methods · signals: pick_area_requested, fly_requested, launch_requested, stand_down_requested, closed

<details><summary>properties</summary>

| property | type | value at dump |
|---|---|---|
| `_dim` | Color | `(0.77, 0.79, 0.81, 1.0)` |
| `op` | Object | `<null>` |
| `_root` | Object | `<Control>` |
| `_panel` | Object | `<PanelContainer>` |
| `_title` | Object | `<Label>` |
| `_status` | Object | `<Label>` |
| `_pips` | Object | `<Control>` |
| `_note` | Object | `<Label>` |
| `_pick` | Object | `<Button>` |
| `_fly` | Object | `<Button>` |
| `_again` | Object | `<Button>` |
| `_down` | Object | `<Button>` |

</details>

<details><summary>methods</summary>

- `_ready()`
- `_box(fill, edge)`
- `_rule()`
- `_button(text, primary)`
- `_flat(fill, edge)`
- `_draw_pips()`
- `open(operator, at)`
- `close()`
- `_process(_delta)`
- `_refresh()`
- `_on_backdrop(e)`
- `_unhandled_key_input(e)`

</details>

### /root/Main/Command/DronePanel/@Control@17238
class `Control` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Command/DronePanel/@Control@17238/@PanelContainer@17239
class `PanelContainer` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Command/@CanvasLayer@17251
class `CanvasLayer` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Command/@CanvasLayer@17251/BuildRing
class `Control` · script `res://scripts/ui/build_ring.gd`  
12 properties · 32 methods · signals: chose, refresh, dismissed

<details><summary>properties</summary>

| property | type | value at dump |
|---|---|---|
| `open` | bool | `false` |
| `_centre` | Vector2 | `(0.0, 0.0)` |
| `_items` | Array | `Array[0]` |
| `_cats` | Array | `Array[0]` |
| `_cat` | int | `-1` |
| `_slices` | Array | `Array[0]` |
| `_hot` | int | `-1` |
| `_building` | bool | `false` |
| `_in` | float | `0.0` |
| `_r_in` | float | `78.0` |
| `_r_out` | float | `182.0` |
| `_poll` | float | `0.0` |

</details>

<details><summary>methods</summary>

- `_k(c)`
- `_ready()`
- `update_items(items)`
- `show_at(at, items, building)`
- `close()`
- `_process(delta)`
- `_span_of_cat()`
- `_cat_a0(cat)`
- `_rebuild(replay_animation)`
- `_in_cat(cat)`
- `_has_current(cat)`
- `_at(p)`
- `_gui_input(e)`
- `_cancel()`
- `_take(i)`
- `_draw()`
- `_draw_slice(font, i, r_in, r_out, fade)`
- `_draw_training(font, s, at, a0, a1, r_in, ro, fade)`
- `_draw_branch(font, s, at, dim)`
- `_draw_leaf(font, s, i, at, a0, a1, r_in, ro, ok)`
- `_draw_hub(font)`
- `_wedge(c, ri, ro, a0, a1, col)`
- `_wedge_edge(c, ri, ro, a0, a1, col, w)`
- `_ring_poly(c, ri, ro, a0, a1)`
- `_room_at(px, py, ri, ro, a0, a1)`
- `_fit(font, s, size, room)`
- `_widest(font, lines, size)`
- `_centred(font, at, s, size, col)`
- `has_glyph(tool)`
- `_icon(at, tool, col, ok, k)`
- `_man(at, k, c, w)`
- `_poly(at, k, pts)`

</details>

### /root/Main/Command/@CanvasLayer@17251/RideMenu
class `Control` · script `res://scripts/ui/ride_menu.gd`  
7 properties · 14 methods · signals: chose, dismissed

<details><summary>properties</summary>

| property | type | value at dump |
|---|---|---|
| `_row` | Object | `<HBoxContainer>` |
| `_cover` | Object | `<Button>` |
| `_mount` | Object | `<Button>` |
| `_off` | Object | `<Button>` |
| `_fix` | Object | `<Button>` |
| `_panel` | Object | `<PanelContainer>` |
| `_after_until` | float | `0.0` |

</details>

<details><summary>methods</summary>

- `_init()`
- `_button(text)`
- `pane_on(panel)`
- `dress(b)`
- `open_at(at, seats, aboard, repair, cover)`
- `open_after(at)`
- `_process(_delta)`
- `close()`
- `is_open()`
- `_on_cover()`
- `_on_mount()`
- `_on_dismount()`
- `_on_repair()`
- `_unhandled_input(e)`

</details>

### /root/Main/Command/@CanvasLayer@17251/RideMenu/@PanelContainer@17252
class `PanelContainer` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Command/@CanvasLayer@17251/FortifyMenu
class `Control` · script `res://scripts/ui/fortify_menu.gd`  
3 properties · 7 methods · signals: chose, dismissed

<details><summary>properties</summary>

| property | type | value at dump |
|---|---|---|
| `_panel` | Object | `<PanelContainer>` |
| `_hold` | Object | `<Button>` |
| `_fort` | Object | `<Button>` |

</details>

<details><summary>methods</summary>

- `_init()`
- `_button(text)`
- `open_at(at, cost, afford)`
- `close()`
- `is_open()`
- `_pick(what)`
- `_unhandled_input(e)`

</details>

### /root/Main/Command/@CanvasLayer@17251/FortifyMenu/@PanelContainer@17258
class `PanelContainer` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Command/@CanvasLayer@17251/StanceMenu
class `Control` · script `res://scripts/ui/stance_menu.gd`  
3 properties · 12 methods · signals: chose, dismissed

<details><summary>properties</summary>

| property | type | value at dump |
|---|---|---|
| `_panel` | Object | `<Control>` |
| `_t` | float | `1.0` |
| `_wheel` | Object | `<null>` |

</details>

<details><summary>methods</summary>

- `unit_row(st)`
- `_init()`
- `open_at(at, current, men, rows, orders)`
- `open_wheel(at, inner, outer, lit, off, men, by_key)`
- `close()`
- `is_open()`
- `_process(delta)`
- `_step(delta)`
- `_pick(i)`
- `_unhandled_input(e)`
- `glyph(c, stance, m, u, col, w)`
- `_tool_glyph(c, id, m, u, col, w)`

</details>

### /root/Main/Command/@CanvasLayer@17251/StanceMenu/@Control@17262
class `Control` · script `-`  
7 properties · 4 methods · signals: none

<details><summary>properties</summary>

| property | type | value at dump |
|---|---|---|
| `menu` | Object | `<Control>` |
| `current` | int | `-1` |
| `men` | int | `0` |
| `hover` | int | `-1` |
| `home` | Vector2 | `(0.0, 0.0)` |
| `orders` | bool | `false` |
| `rows` | Array | `Array[2]` |

</details>

<details><summary>methods</summary>

- `_row_at(p)`
- `_gui_input(e)`
- `_notification(what)`
- `_draw()`

</details>

### /root/Main/Command/@CanvasLayer@17251/FobMenu
class `Control` · script `res://scripts/ui/fob_menu.gd`  
16 properties · 25 methods · signals: buy_requested, ammo_requested, digger_requested, dismissed

<details><summary>properties</summary>

| property | type | value at dump |
|---|---|---|
| `game` | Object | `<null>` |
| `fob` | Object | `<null>` |
| `_panel` | Object | `<PanelContainer>` |
| `_state` | Array | `Array[2]` |
| `_ammo` | Array | `Array[2]` |
| `_lorries` | Array | `Array[2]` |
| `_each` | Array | `Array[2]` |
| `_worth` | Array | `Array[2]` |
| `_meter` | Object | `<Control>` |
| `_pips` | Object | `<Control>` |
| `_buy` | Object | `<Button>` |
| `_buy_ammo` | Object | `<Button>` |
| `_buy_digger` | Object | `<Button>` |
| `_rally` | Object | `<Button>` |
| `_t` | float | `0.0` |
| `_title` | Object | `<Label>` |

</details>

<details><summary>methods</summary>

- `_init()`
- `_label(text, font, px, c)`
- `_gap(h)`
- `_row(col, words)`
- `_say(row, text, tone)`
- `_buy_row(col, words)`
- `_offer(b, cost, why)`
- `open_on(g, f)`
- `close()`
- `is_open()`
- `tutorial_control(key)`
- `_process(delta)`
- `refresh()`
- `_training_rows()`
- `_place()`
- `_on_buy()`
- `_campaign_fob()`
- `_rally_refresh()`
- `_on_rally()`
- `_rally_here(c)`
- `_on_buy_ammo()`
- `_digger_offered()`
- `_on_buy_digger()`
- `_unhandled_input(e)`
- `_zone_line()`

</details>

### /root/Main/Command/@CanvasLayer@17251/FobMenu/@PanelContainer@17301
class `PanelContainer` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Command/@CanvasLayer@17251/OutpostPanel
class `Control` · script `res://scripts/ui/outpost_panel.gd`  
13 properties · 19 methods · signals: runner_requested, medevacs_requested, dismissed

<details><summary>properties</summary>

| property | type | value at dump |
|---|---|---|
| `game` | Object | `<null>` |
| `fob` | Object | `<null>` |
| `_panel` | Object | `<PanelContainer>` |
| `_fed` | Array | `Array[2]` |
| `_trench` | Array | `Array[2]` |
| `_health` | Array | `Array[2]` |
| `_ammo` | Array | `Array[2]` |
| `_runners` | Array | `Array[2]` |
| `_medics` | Array | `Array[2]` |
| `_buy_runner` | Object | `<Button>` |
| `_train` | Array | `Array[4]` |
| `_buy_medics` | Object | `<Button>` |
| `_t` | float | `0.0` |

</details>

<details><summary>methods</summary>

- `_init()`
- `_label(text, font, px, c)`
- `_gap(h)`
- `_row(col, words)`
- `_say(row, text, tone)`
- `_buy_row(col, words)`
- `_offer(b, price, why)`
- `open_on(g, f)`
- `close()`
- `is_open()`
- `_process(delta)`
- `men_of(post)`
- `refresh()`
- `_place()`
- `garrison_of(post)`
- `_on_train(role)`
- `_on_runner()`
- `_on_medics()`
- `_unhandled_input(e)`

</details>

### /root/Main/Command/@CanvasLayer@17251/OutpostPanel/@PanelContainer@17347
class `PanelContainer` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Command/@CanvasLayer@17251/TentMenu
class `Control` · script `res://scripts/ui/tent_menu.gd`  
10 properties · 13 methods · signals: dismissed

<details><summary>properties</summary>

| property | type | value at dump |
|---|---|---|
| `game` | Object | `<null>` |
| `command` | Object | `<null>` |
| `tent` | Object | `<null>` |
| `_panel` | Object | `<PanelContainer>` |
| `_bearers` | Object | `<Label>` |
| `_patients` | Object | `<Label>` |
| `_train` | Object | `<Button>` |
| `_amb` | Object | `<Button>` |
| `_point` | Object | `<Label>` |
| `_t` | float | `0.0` |

</details>

<details><summary>methods</summary>

- `_init()`
- `_button(col, words, tip)`
- `_label(text, font, px, c)`
- `_row(col, words)`
- `open_on(g, cl, f)`
- `close()`
- `is_open()`
- `_process(delta)`
- `refresh()`
- `_on_ambulance()`
- `_on_train()`
- `_place()`
- `_unhandled_input(e)`

</details>

### /root/Main/Command/@CanvasLayer@17251/TentMenu/@PanelContainer@17401
class `PanelContainer` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Command/@CanvasLayer@17251/SiteMenu
class `Control` · script `res://scripts/ui/site_menu.gd`  
12 properties · 18 methods · signals: cancel_requested, dismissed, stake_cancel_requested

<details><summary>properties</summary>

| property | type | value at dump |
|---|---|---|
| `game` | Object | `<null>` |
| `refund_of` | 25 | `Node3D(CommandLayer)::site_refund` |
| `site` | Object | `<null>` |
| `stake` | 6 | `(-9999, -9999)` |
| `_stake_at` | Vector3 | `(inf, inf, inf)` |
| `stake_refund_of` | 25 | `Node3D(CommandLayer)::stake_refund` |
| `_plate` | Object | `<Control>` |
| `_name` | String | `` |
| `_done` | float | `0.0` |
| `_back` | int | `0` |
| `_t` | float | `0.0` |
| `_age` | float | `0.0` |

</details>

<details><summary>methods</summary>

- `_init()`
- `open_stake(g, key, at)`
- `_stake_on()`
- `_stake_live()`
- `open_on(g, o)`
- `close()`
- `is_open()`
- `is_site(o)`
- `site_done(g, o)`
- `site_name(o)`
- `row_rect()`
- `request_cancel()`
- `_process(delta)`
- `refresh()`
- `_refresh_stake()`
- `_place()`
- `draw_plate(c, hover)`
- `_unhandled_input(e)`

</details>

### /root/Main/Command/@CanvasLayer@17251/SiteMenu/Site
class `Control` · script `-`  
2 properties · 4 methods · signals: none

<details><summary>properties</summary>

| property | type | value at dump |
|---|---|---|
| `menu` | Object | `<Control>` |
| `hover` | bool | `false` |

</details>

<details><summary>methods</summary>

- `_gui_input(e)`
- `_notification(what)`
- `_set_hover(on)`
- `_draw()`

</details>

### /root/Main/Command/@CanvasLayer@17251/TrenchBar
class `Control` · script `res://scripts/ui/trench_bar.gd`  
6 properties · 17 methods · signals: none

<details><summary>properties</summary>

| property | type | value at dump |
|---|---|---|
| `cmd` | nil | `<Node3D>` |
| `_hover` | String | `` |
| `_can_undo` | bool | `false` |
| `_t` | float | `0.0` |
| `_shown` | bool | `false` |
| `_arrow` | Vector2 | `(0.0, -1.0)` |

</details>

<details><summary>methods</summary>

- `_init()`
- `_ready()`
- `_want()`
- `_process(delta)`
- `_place()`
- `_arrow_now()`
- `_cell_rect(i)`
- `_kind_rect(i)`
- `_face_rect()`
- `_undo_rect()`
- `_part_at(p)`
- `_gui_input(e)`
- `press(part)`
- `_notification(what)`
- `glyph(style)`
- `_draw()`
- `_note()`

</details>

### /root/Main/Command/StanceGhosts
class `Node3D` · script `res://scripts/ui/stance_ghosts.gd`  
11 properties · 7 methods · signals: none

<details><summary>properties</summary>

| property | type | value at dump |
|---|---|---|
| `_mmi` | Object | `<MultiMeshInstance3D>` |
| `_mm` | Object | `<MultiMesh>` |
| `_pose_mmi` | Array | `Array[2]` |
| `_pose_mesh` | Array | `Array[2]` |
| `_mat` | Object | `<ShaderMaterial>` |
| `_faction` | int | `-1` |
| `_want` | Array | `Array[0]` |
| `_have` | Array | `Array[0]` |
| `_appear` | float | `0.0` |
| `_live` | bool | `false` |
| `shown` | int | `0` |

</details>

<details><summary>methods</summary>

- `_ready()`
- `use_faction(f)`
- `_pose_mm(i)`
- `show_spots(spots)`
- `hide_spots()`
- `is_up()`
- `_process(delta)`

</details>

### /root/Main/Command/StanceGhosts/@MultiMeshInstance3D@17264
class `MultiMeshInstance3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Command/HullGhosts
class `Node3D` · script `res://scripts/ui/hull_ghosts.gd`  
6 properties · 7 methods · signals: none

<details><summary>properties</summary>

| property | type | value at dump |
|---|---|---|
| `_draw` | Dictionary | `Dict[0]` |
| `_want` | Array | `Array[0]` |
| `_have` | Dictionary | `Dict[0]` |
| `_appear` | float | `0.0` |
| `_live` | bool | `false` |
| `shown` | int | `0` |

</details>

<details><summary>methods</summary>

- `_ready()`
- `show_spots(spots)`
- `hide_spots()`
- `is_up()`
- `_process(delta)`
- `_node_for(path, n)`
- `_mesh_for(path, rest)`

</details>

### /root/Main/Command/RtsSidebar
class `CanvasLayer` · script `res://scripts/ui/rts_sidebar.gd`  
28 properties · 39 methods · signals: tool_requested, help_requested, cancel_requested

<details><summary>properties</summary>

| property | type | value at dump |
|---|---|---|
| `_game` | Object | `<Node3D>` |
| `_command` | Object | `<Node3D>` |
| `_team` | int | `0` |
| `_look` | Object | `<RefCounted>` |
| `_ui_root` | Object | `<Control>` |
| `_panel` | Object | `<PanelContainer>` |
| `_column` | Object | `<VBoxContainer>` |
| `_strip` | Object | `<Control>` |
| `_bay` | Object | `<PanelContainer>` |
| `_radar_host` | Object | `<PanelContainer>` |
| `_radar_placeholder` | Object | `<Label>` |
| `_compact_radar` | Object | `<Control>` |
| `_expanded_overlay` | Object | `<Control>` |
| `_expanded_radar` | Object | `<null>` |
| `_tab_buttons` | Dictionary | `Dict[4]` |
| `_grid` | Object | `<GridContainer>` |
| `_cards` | Dictionary | `Dict[7]` |
| `_items` | Array | `Array[42]` |
| `_category` | int | `1` |
| `_texture_cache` | Dictionary | `Dict[7]` |
| `preview_faction` | int | `-1` |
| `_refresh_t` | float | `0.041353` |
| `_train_tick_t` | float | `0.56826` |
| `_last_request_tick_ms` | int | `-1000` |
| `_built` | bool | `true` |
| `_hud_was_visible` | bool | `true` |
| `_foot_seen` | float | `0.0` |
| `_reserve_seen` | int | `0` |

</details>

<details><summary>methods</summary>

- `_edge_pad()`
- `_ready()`
- `setup(game, command, team)`
- `_build_ui()`
- `_make_radar_host()`
- `_make_tabs()`
- `_build_expanded_overlay()`
- `_bind_radar()`
- `_open_expanded_radar()`
- `_close_expanded_radar()`
- `_input(event)`
- `_process(delta)`
- `used_rect()`
- `_refresh(force_rebuild)`
- `_update_manpower(net)`
- `_my_force()`
- `_update_header()`
- `_update_tab_availability()`
- `_select_category(cat)`
- `show_category(cat)`
- `tutorial_control(key)`
- `_cards_need_rebuild()`
- `_rebuild_cards()`
- `_train_state()`
- `_tab_note(b)`
- `_fit_bay()`
- `_refresh_cards()`
- `_on_card_pressed(tool)`
- `purchase_accepted(tool)`
- `cancel_accepted(tool)`
- `_queue_state(tool)`
- `_producer_for(tool)`
- `_active_training_facility()`
- `_play_tick(source, db)`
- `faction_card_path(f, tool)`
- `card_path(tool, f)`
- `_texture_for(tool)`
- `_is_unit_tool(tool)`
- `_format_number(value)`

</details>

### /root/Main/Command/RtsSidebar/RtsSidebarRoot
class `Control` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Command/RtsSidebar/RtsSidebarRoot/ProductionSidebar
class `PanelContainer` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Command/RtsSidebar/RtsSidebarRoot/ExpandedRadarOverlay
class `Control` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Command/HoverPlate
class `CanvasLayer` · script `res://scripts/ui/hover_plate.gd`  
20 properties · 23 methods · signals: none

<details><summary>properties</summary>

| property | type | value at dump |
|---|---|---|
| `command` | Object | `<Node3D>` |
| `_panel` | Object | `<Control>` |
| `_target` | Object | `<null>` |
| `_rest` | float | `0.0` |
| `_pick_t` | float | `0.1` |
| `_text_t` | float | `0.0` |
| `_age` | float | `0.0` |
| `title` | String | `` |
| `tag` | String | `` |
| `tag_ink` | Color | `(0.77, 0.79, 0.81, 1.0)` |
| `tag_num` | bool | `true` |
| `meter` | float | `-1.0` |
| `meter_ink` | Color | `(0.955, 0.958, 0.955, 1.0)` |
| `hair` | Color | `(0.91, 0.78, 0.52, 1.0)` |
| `rows` | Array | `Array[0]` |
| `grade` | int | `0` |
| `faction` | int | `0` |
| `air` | bool | `false` |
| `_said` | Array | `Array[0]` |
| `pinned` | bool | `false` |

</details>

<details><summary>methods</summary>

- `_ready()`
- `tick(delta)`
- `_hide()`
- `_pick()`
- `_allowed()`
- `_place()`
- `text()`
- `_rows_y()`
- `_layout()`
- `_draw_plate(c)`
- `_row(l, v, tone, note)`
- `_making(f)`
- `_fill(t)`
- `_ours()`
- `_head(name, team, frac, rec, force)`
- `_health(frac)`
- `_their_health(frac)`
- `_site(done, men, halted, full)`
- `_fill_man(s, b)`
- `_fill_hull(v)`
- `_fill_post(f, frac)`
- `_fill_base(f)`
- `_fill_building(f)`

</details>

### /root/Main/Command/HoverPlate/@Control@17422
class `Control` · script `-`  
1 properties · 1 methods · signals: none

<details><summary>properties</summary>

| property | type | value at dump |
|---|---|---|
| `plate` | Object | `<CanvasLayer>` |

</details>

<details><summary>methods</summary>

- `_draw()`

</details>

### /root/Main/Command/Dossier
class `CanvasLayer` · script `res://scripts/ui/dossier.gd`  
44 properties · 88 methods · signals: corner_changed

<details><summary>properties</summary>

| property | type | value at dump |
|---|---|---|
| `command` | Object | `<Node3D>` |
| `game` | Object | `<Node3D>` |
| `_root` | Object | `<Control>` |
| `_col` | Object | `<VBoxContainer>` |
| `_feed` | Object | `<Control>` |
| `_card` | Object | `<Control>` |
| `_roster` | Object | `<Control>` |
| `_tab` | Object | `<Control>` |
| `_roll` | Object | `<Control>` |
| `_squad` | Object | `<Control>` |
| `_pips` | Object | `<Control>` |
| `_foot` | Object | `<Control>` |
| `_foot_t` | float | `0.016463` |
| `_foot_was` | bool | `true` |
| `_foot_fast` | float | `-3.042699` |
| `_edge_up` | bool | `true` |
| `_orders` | Object | `<Control>` |
| `_rows_st` | Dictionary | `Dict[7]` |
| `_rows_t` | float | `0.058647` |
| `_flash_seen` | float | `-inf` |
| `_whole_was` | bool | `true` |
| `_create` | Object | `<Control>` |
| `_squad_of` | Object | `<Node>` |
| `_hull_card` | Object | `<Control>` |
| `_fire_chip` | Object | `<Control>` |
| `_smoke_chip` | Object | `<Control>` |
| `_air_chip` | Object | `<Control>` |
| `_direct` | Object | `<Control>` |
| `_detonate` | Object | `<Control>` |
| `_hulls` | Array | `Array[0]` |
| `_fx` | Object | `<Control>` |
| `_parts` | Array | `Array[4]` |
| `_t` | float | `0.18419` |
| `_roll_t` | float | `8.48212433333332` |
| `_men_t` | float | `0.284892` |
| `_one` | Object | `<null>` |
| `_held` | Array | `Array[8]` |
| `_feed_seen` | int | `0` |
| `_feed_seen_t` | float | `0.0` |
| `_sheet` | Object | `<Control>` |
| `_stats_open` | bool | `false` |
| `_sheet_sig` | int | `0` |
| `_sheet_for` | Object | `<null>` |
| `_fx_was` | bool | `false` |

</details>

<details><summary>methods</summary>

- `ui_look_changed()`
- `font(weight, opsz, track, tnum)`
- `type()`
- `warm()`
- `width(f, s, px)`
- `fit(f, s, px, w)`
- `words(c, f, at, s, px, col, right)`
- `typeset(s)`
- `tone_ink(t)`
- `dot(c, at, t, a)`
- `stats_glyph(c, m, col)`
- `tab_glass(c, r, lit)`
- `glass(c, r, hair, density)`
- `draw_row(c, r, row, hover, rank_w)`
- `draw_ladder(c, names, held, level, x0, x1, y)`
- `rank_column(rows)`
- `photo_for(rec, kind)`
- `used_rect()`
- `_ready()`
- `_hide_all()`
- `tick(delta)`
- `_allowed()`
- `_ours()`
- `_gather()`
- `_count_men()`
- `_class_word(s, r)`
- `_section_of(s)`
- `_doing(s)`
- `_man_row(s, ammo)`
- `_record_row(r, glyph, veh, said, tone)`
- `_lines(men, cap, ammo)`
- `_by_team(sq, men)`
- `_by_rank(a, b)`
- `_refresh_card()`
- `_card_vm(s)`
- `_toggle_stats()`
- `_refresh_sheet()`
- `_atgm_order()`
- `_recon_order(which)`
- `_watch()`
- `_watching(s)`
- `_refresh_roster()`
- `_hull_row(v)`
- `_refresh_hull()`
- `_squad_now()`
- `_rows_given(id, right)`
- `_direct_press(which)`
- `_fire_mission()`
- `_smoke_press()`
- `_air_press()`
- `_detonate_press()`
- `_fire_cease()`
- `_watch_hull()`
- `_pick(who)`
- `_pick_team(brains)`
- `_refresh_squad()`
- `_held_squad()`
- `_squad_vm(sq)`
- `_pips_vm(sq, men, by_team)`
- `_direct_word(sq)`
- `_squad_ride()`
- `_squad_detach(v)`
- `_create_squad()`
- `_squad_lead(brain)`
- `_squad_shape(id)`
- `_squad_disband()`
- `_squad_play(id)`
- `_squad_standing()`
- `_man_orders(which)`
- `_squad_orders(which)`
- `_hull_dismount()`
- `_hull_auto()`
- `_hull_land()`
- `_hull_orders(which)`
- `_flip_orders(x, which)`
- `_place_roll()`
- `_list_foot()`
- `tab_end()`
- `card_up()`
- `foot_taken()`
- `foot_rect()`
- `_foot_keeps_off()`
- `_hud_edge()`
- `_toggle_roll()`
- `_refresh_roll()`
- `_feed_tick()`
- `_fx_live()`
- `draw_flashes(c)`

</details>

### /root/Main/Command/Dossier/@Control@17423
class `Control` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Command/Dossier/@Control@17423/@Control@17424
class `Control` · script `-`  
1 properties · 1 methods · signals: none

<details><summary>properties</summary>

| property | type | value at dump |
|---|---|---|
| `d` | Object | `<CanvasLayer>` |

</details>

<details><summary>methods</summary>

- `_draw()`

</details>

### /root/Main/Command/Dossier/@Control@17423/@VBoxContainer@17425
class `VBoxContainer` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Command/Dossier/@Control@17423/@Control@17445
class `Control` · script `-`  
4 properties · 12 methods · signals: picked, closed

<details><summary>properties</summary>

| property | type | value at dump |
|---|---|---|
| `sums` | Array | `Array[0]` |
| `list` | Object | `<Control>` |
| `age` | float | `99.0` |
| `hover` | int | `-1` |

</details>

<details><summary>methods</summary>

- `_init()`
- `show_rows(rows, counts, room)`
- `step(delta)`
- `_close_rect()`
- `_gui_input(e)`
- `_draw()`
- `_init()`
- `arrive()`
- `lift()`
- `step(delta)`
- `_notification(what)`
- `_set_hover(i)`

</details>

### /root/Main/Command/Dossier/@Control@17423/@Control@17446
class `Control` · script `res://scripts/ui/stats_sheet.gd`  
10 properties · 32 methods · signals: closed

<details><summary>properties</summary>

| property | type | value at dump |
|---|---|---|
| `vm` | Dictionary | `Dict[0]` |
| `_id` | int | `-1` |
| `_grade` | int | `-1` |
| `_age` | float | `1.0` |
| `_promo` | float | `-1.0` |
| `_flash` | Dictionary | `Dict[0]` |
| `_close` | 7 | `[P: (0.0, 0.0), S: (0.0, 0.0)]` |
| `_hover` | bool | `false` |
| `_h` | float | `0.0` |
| `parts` | Array | `Array[0]` |

</details>

<details><summary>methods</summary>

- `_part(r, key)`
- `_init()`
- `_rounds()`
- `show_stats(v)`
- `moving()`
- `step(delta)`
- `_gui_input(e)`
- `_notification(what)`
- `_lift()`
- `_changed(a, b)`
- `_left_x()`
- `_right_x()`
- `_measure()`
- `_draw()`
- `_measure_hull()`
- `_draw_hull()`
- `_section(x0, y, word, right)`
- `_figures(figs, x0, x1, base)`
- `_note(x, y, s, record)`
- `_cone_notes()`
- `_body_notes()`
- `_rank_rows()`
- `_rank(lad, g, x0, x1, y)`
- `_rank_cell(key, v)`
- `_targets(cone, x0, x1, y, ranked)`
- `_pill(c, r, h, col)`
- `_in_pill(p, c, r, h)`
- `_draw_close(m)`
- `_sweep()`
- `_glow(key, ink)`
- `_n(v)`
- `_times(k)`

</details>

### /root/Main/Command/Dossier/@Control@17447
class `Control` · script `res://scripts/ui/foot_bar.gd`  
10 properties · 11 methods · signals: given, play

<details><summary>properties</summary>

| property | type | value at dump |
|---|---|---|
| `st` | Dictionary | `Dict[7]` |
| `pv` | Dictionary | `Dict[4]` |
| `hover` | int | `-1` |
| `age` | float | `0.221542` |
| `_throws` | Array | `Array[3]` |
| `_plays` | Array | `Array[12]` |
| `_glow` | float | `0.0` |
| `_auto_shown` | int | `-1` |
| `_off` | Vector2 | `(0.0, 0.0)` |
| `_h` | float | `78.0` |

</details>

<details><summary>methods</summary>

- `_init()`
- `show_state(rows, plays)`
- `_lay_out(has_throws)`
- `keep_off(taken)`
- `_meets(r, taken)`
- `_place()`
- `step(delta)`
- `_part_at(p)`
- `_gui_input(e)`
- `_notification(what)`
- `_draw()`

</details>

### /root/Main/Command/Dossier/HudSize
class `Node` · script `res://scripts/ui/hud_size.gd`  
1 properties · 11 methods · signals: none

<details><summary>properties</summary>

| property | type | value at dump |
|---|---|---|
| `game` | Object | `<null>` |

</details>

<details><summary>methods</summary>

- `size()`
- `set_size(v)`
- `row(width)`
- `_picked(v)`
- `nudge(b, d)`
- `_init()`
- `_enter_tree()`
- `_ready()`
- `_face()`
- `_process(_delta)`
- `_exit_tree()`

</details>

### /root/Main/Command/NukeCountdown
class `CanvasLayer` · script `res://scripts/ui/nuke_countdown.gd`  
8 properties · 13 methods · signals: none

<details><summary>properties</summary>

| property | type | value at dump |
|---|---|---|
| `command` | Object | `<Node3D>` |
| `game` | Object | `<Node3D>` |
| `_plates` | Dictionary | `Dict[0]` |
| `_order` | Array | `Array[0]` |
| `_warm` | bool | `false` |
| `_alarm_t0` | float | `-100.0` |
| `_edge` | Object | `<null>` |
| `_klaxon` | Object | `<null>` |

</details>

<details><summary>methods</summary>

- `_ready()`
- `_warm_type()`
- `tick(_delta)`
- `_note(key, kind, team, left, total, at, now, held)`
- `_lay_out(now)`
- `_yours(team)`
- `_sound_alarm(now)`
- `_edge_rect()`
- `_tick_alarm(now)`
- `_whose(team)`
- `_draw_plate(c)`
- `_trefoil(c, at, r, col)`
- `plates()`

</details>

### /root/Main/Command/HighCommandAlerts
class `CanvasLayer` · script `res://scripts/ui/high_command_alerts.gd`  
16 properties · 33 methods · signals: none

<details><summary>properties</summary>

| property | type | value at dump |
|---|---|---|
| `command` | Object | `<Node3D>` |
| `game` | Object | `<Node3D>` |
| `_plates` | Dictionary | `Dict[0]` |
| `_order` | Array | `Array[0]` |
| `_last_seq` | int | `0` |
| `_ping` | Object | `<AudioStreamPlayer>` |
| `_last_ping` | int | `-100000` |
| `voice` | nil | `<Node>` |
| `caption` | nil | `<Control>` |
| `_width` | float | `268.0` |
| `_floor_y` | float | `44.0` |
| `_floor_t` | float | `0.0` |
| `_hidden` | bool | `false` |
| `_warm` | bool | `true` |
| `_t` | float | `8.48212433333332` |
| `shown` | Array | `Array[0]` |

</details>

<details><summary>methods</summary>

- `lesson_plate(key, title, sub, life, col, ping, at)`
- `_ready()`
- `_warm_type()`
- `shows(kind, frontlines)`
- `tick(delta)`
- `_should_hide()`
- `_process(_delta)`
- `clear_now()`
- `_my_side()`
- `_frontlines()`
- `_take_news(now)`
- `_weight(kind)`
- `_key_of(e)`
- `_note(e, now)`
- `_life(e)`
- `_retire(key, now)`
- `_sound(now)`
- `_refresh(now)`
- `_still_taken(e)`
- `_words(p, now)`
- `_base_word(code)`
- `_join(a, b)`
- `_clock(secs)`
- `_lay_out(now, delta)`
- `_need(p)`
- `_floor(vs)`
- `_top_huds()`
- `plate_rects()`
- `plates()`
- `_look(p)`
- `_put_away(p)`
- `_draw_plate(c)`
- `mark(c, at, t, beats, col)`

</details>

### /root/Main/Command/HighCommandAlerts/@AudioStreamPlayer@17450
class `AudioStreamPlayer` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Command/HighCommandAlerts/HqVoice
class `Node` · script `res://scripts/fx/hq_voice.gd`  
16 properties · 24 methods · signals: none

<details><summary>properties</summary>

| property | type | value at dump |
|---|---|---|
| `game` | Object | `<Node3D>` |
| `command` | Object | `<Node3D>` |
| `caption` | nil | `<Control>` |
| `said` | Array | `Array[0]` |
| `_clock` | float | `8.48212433333332` |
| `_last_seq` | int | `0` |
| `_queue` | Array | `Array[0]` |
| `_said_at` | Dictionary | `Dict[0]` |
| `_take` | Dictionary | `Dict[0]` |
| `_busy_until` | float | `0.0` |
| `_plan` | Array | `Array[0]` |
| `_live` | Array | `Array[0]` |
| `_post_nodes` | Array | `Array[0]` |
| `_streams` | Dictionary | `Dict[0]` |
| `_pool` | Array | `Array[0]` |
| `_cues` | Array | `Array[0]` |

</details>

<details><summary>methods</summary>

- `_ready()`
- `ensure_buses()`
- `preview(host)`
- `_duck_battle()`
- `_filter(f, hz, q, db)`
- `_add_bus(n, send)`
- `line_for(kind, code)`
- `tick(delta)`
- `_my_side()`
- `_hushed()`
- `_take_news()`
- `_say(n)`
- `_other_station(t, band, post)`
- `_db(kind, weak)`
- `_post_base()`
- `_sound(s, at, bus, db, post, off, d, fi, fo, brk)`
- `_play(_delta)`
- `_player(post)`
- `_free(pl)`
- `_stream(path)`
- `_fx(kind)`
- `_cue()`
- `hush()`
- `_exit_tree()`

</details>

### /root/Main/Command/HighCommandAlerts/HqCaption
class `Control` · script `res://scripts/ui/hq_caption.gd`  
20 properties · 11 methods · signals: none

<details><summary>properties</summary>

| property | type | value at dump |
|---|---|---|
| `host` | nil | `<CanvasLayer>` |
| `words` | String | `` |
| `typed` | int | `0` |
| `line` | String | `` |
| `alarm` | bool | `false` |
| `said` | Array | `Array[0]` |
| `ticks` | int | `0` |
| `_t` | float | `8.48212433333332` |
| `_t0` | float | `-100.0` |
| `_type_dur` | float | `1.0` |
| `_until` | float | `-100.0` |
| `_gone` | float | `-1.0` |
| `_born` | float | `-100.0` |
| `_last_tick` | float | `-100.0` |
| `_place_t` | float | `0.0` |
| `_off` | Vector2 | `(0.0, 0.0)` |
| `_w` | float | `200.0` |
| `_font` | Object | `<FontVariation>` |
| `_player` | Object | `<AudioStreamPlayer>` |
| `_shown` | String | `` |

</details>

<details><summary>methods</summary>

- `_ready()`
- `say(s, speak, bad, id)`
- `clear_now()`
- `up()`
- `tick(delta)`
- `_hidden_by_host()`
- `_tick()`
- `_frac()`
- `_place()`
- `rect()`
- `_draw()`

</details>

### /root/Main/Command/HighCommandAlerts/HqCaption/@AudioStreamPlayer@17453
class `AudioStreamPlayer` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Command/HelpPanel
class `CanvasLayer` · script `res://scripts/ui/help_panel.gd`  
5 properties · 16 methods · signals: closed

<details><summary>properties</summary>

| property | type | value at dump |
|---|---|---|
| `_root` | Object | `<Control>` |
| `_body` | Object | `<VBoxContainer>` |
| `_paras` | Array | `Array[0]` |
| `_auto_t` | float | `-1.0` |
| `keys_hint` | String | `` |

</details>

<details><summary>methods</summary>

- `@TEXT_getter()`
- `@HEAD_getter()`
- `@MUTE_getter()`
- `_ready()`
- `is_open()`
- `open()`
- `close()`
- `arm_first_time()`
- `disarm()`
- `_process(delta)`
- `_unhandled_input(e)`
- `_fill()`
- `_para(title, text)`
- `_lay_paras()`
- `_sum(h, from, to)`
- `_para_into(into, title, text)`

</details>

### /root/Main/Command/HelpPanel/@Control@17454
class `Control` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Command/HelpPanel/@Control@17454/@ColorRect@17455
class `ColorRect` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Command/HelpPanel/@Control@17454/@PanelContainer@17456
class `PanelContainer` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Command/UiGuide
class `CanvasLayer` · script `res://scripts/ui/ui_guide.gd`  
45 properties · 51 methods · signals: none

<details><summary>properties</summary>

| property | type | value at dump |
|---|---|---|
| `game` | Object | `<Node3D>` |
| `command` | Object | `<Node3D>` |
| `chip` | Object | `<Button>` |
| `keys_chip` | Object | `<Button>` |
| `tips_chip` | Object | `<Button>` |
| `on` | bool | `false` |
| `_root` | Object | `<Control>` |
| `_glow` | Object | `<Control>` |
| `_card` | Object | `<Control>` |
| `_mat` | Object | `<ShaderMaterial>` |
| `_white` | Object | `<ImageTexture>` |
| `_t` | float | `0.0` |
| `_fade` | float | `0.0` |
| `_on_t` | float | `0.0` |
| `_scan_t` | float | `0.0` |
| `_unknown_t` | float | `0.0` |
| `_layers` | Array | `Array[0]` |
| `_layers_t` | float | `0.0` |
| `_pause_beside` | bool | `true` |
| `_spots` | Array | `Array[0]` |
| `_unknown` | Array | `Array[0]` |
| `_live` | Array | `Array[0]` |
| `_lit` | Dictionary | `Dict[0]` |
| `_dim` | Dictionary | `Dict[0]` |
| `_born` | Dictionary | `Dict[0]` |
| `_hot` | int | `-1` |
| `_hot_id` | String | `` |
| `_card_a` | float | `0.0` |
| `_card_key` | String | `` |
| `_layout` | Dictionary | `Dict[0]` |
| `_card_rect` | 7 | `[P: (0.0, 0.0), S: (0.0, 0.0)]` |
| `_pinned` | bool | `false` |
| `_keys_size` | Dictionary | `Dict[0]` |
| `_report` | Object | `<null>` |
| `_force_key` | String | `` |
| `_sig` | Array | `Array[0]` |
| `_trace_was` | bool | `false` |
| `_test_t` | float | `-1.0` |
| `_q_at` | Vector2 | `(-1000000.0, -1000000.0)` |
| `_q_still` | float | `0.0` |
| `_q_up` | bool | `false` |
| `_q_part` | 7 | `[P: (0.0, 0.0), S: (0.0, 0.0)]` |
| `_q_scan` | float | `0.0` |
| `_q_none` | Vector2 | `(-1000000.0, -1000000.0)` |
| `_q_warm` | float | `0.0` |

</details>

<details><summary>methods</summary>

- `_ready()`
- `setup(g, cmd)`
- `_exit_tree()`
- `toggle()`
- `set_on(want)`
- `is_on()`
- `force_hot(key)`
- `card_rect()`
- `live_spots()`
- `unknown_spots()`
- `card_entry()`
- `_log()`
- `_game_ok()`
- `campaign_map_up()`
- `_can_show()`
- `_place_chips()`
- `_toggle_tips()`
- `_dress_tips()`
- `_process(delta)`
- `_can_hover()`
- `hover_card_up()`
- `_quiet(delta)`
- `_q_pick(mp)`
- `tick(delta)`
- `_scan()`
- `_hud_layers()`
- `_collect_layers(n, out)`
- `_id_of(s, seen)`
- `_frame(delta)`
- `_build_live()`
- `_hot_at(mp)`
- `_feed(delta)`
- `_draw_glow()`
- `_fills()`
- `_side_ambushes()`
- `_lay_now(hot, key)`
- `_draw_card()`
- `_controls_at(size, vp)`
- `controls_rect()`
- `_place(g, size, vp)`
- `_lay_card(e)`
- `_paint_card(r, lay)`
- `_paint_controls(r)`
- `_lay_controls(sections)`
- `_verb(at, v)`
- `_verb_width(v)`
- `_is_keys(v)`
- `_key_parts(v)`
- `_wrap(f, s, px, w)`
- `_warm()`
- `_unhandled_input(e)`

</details>

### /root/Main/Command/UiGuide/GuideRoot
class `Control` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Command/UiGuide/GuideRoot/Light
class `Control` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Command/UiGuide/GuideRoot/TutorialChip
class `Button` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Command/UiGuide/GuideRoot/ControlsChip
class `Button` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Command/UiGuide/GuideRoot/TipsChip
class `Button` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Command/UiGuide/GuideRoot/Card
class `Control` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Command/UnitMarks
class `CanvasLayer` · script `res://scripts/ui/unit_marks.gd`  
20 properties · 32 methods · signals: none

<details><summary>properties</summary>

| property | type | value at dump |
|---|---|---|
| `command` | Object | `<Node3D>` |
| `ours` | Array | `Array[3]` |
| `theirs` | Array | `Array[0]` |
| `shown` | int | `3` |
| `list_up` | bool | `true` |
| `_root` | Object | `<Node2D>` |
| `_nodes` | Dictionary | `Dict[3]` |
| `_t` | float | `0.183537` |
| `_place_t` | float | `0.041353` |
| `_look_scale` | float | `1.0` |
| `_look_alpha` | float | `0.8` |
| `_look_fade` | float | `1.0` |
| `_tick_seen` | int | `1734` |
| `_rank` | Dictionary | `Dict[3]` |
| `_next_rank` | int | `4` |
| `_vp` | Object | `<null>` |
| `_bake_frames` | int | `3` |
| `_baked_for` | float | `1.20000004768372` |
| `_full` | Dictionary | `Dict[1]` |
| `_in` | Dictionary | `Dict[1]` |

</details>

<details><summary>methods</summary>

- `_ready()`
- `blend()`
- `_ink(c, a)`
- `mode()`
- `live()`
- `_process(delta)`
- `_under_panel(q, panels)`
- `_any_held(men, held)`
- `_men_middle(pts)`
- `_take(m, ticks)`
- `opacity()`
- `_look_for(zoom)`
- `_dress(m)`
- `map_fade(zoom)`
- `_middle(e)`
- `_refresh(world)`
- `_squad_key(sq)`
- `signature(e)`
- `_sync()`
- `_stack()`
- `_order(list)`
- `at(p)`
- `rects()`
- `entry_of(o)`
- `same_kind(e)`
- `paint_on(ci, e, hot)`
- `paint(ci, e, hot)`
- `fig_key(faction, fig, kind)`
- `_device_px()`
- `_on_resized()`
- `_bake_step()`
- `_bake(px)`

</details>

### /root/Main/Command/UnitMarks/Marks
class `Node2D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Command/UnitMarks/Marks/@Node2D@17889
class `Node2D` · script `-`  
15 properties · 1 methods · signals: none

<details><summary>properties</summary>

| property | type | value at dump |
|---|---|---|
| `e` | Dictionary | `Dict[18]` |
| `sig` | Array | `Array[11]` |
| `world` | Vector3 | `(-98.17232, 2.600909, -243.2475)` |
| `want` | Vector3 | `(0.0, 0.0, 0.0)` |
| `fresh` | bool | `true` |
| `prev` | Vector3 | `(-98.14493, 2.600909, -243.1968)` |
| `cur` | Vector3 | `(-98.17233, 2.600909, -243.2475)` |
| `slip` | Vector3 | `(0.0, 0.0, 0.0)` |
| `have` | bool | `true` |
| `set_sig` | int | `494089026708` |
| `at` | Vector2 | `(824.0743, 507.9075)` |
| `stack` | float | `0.0` |
| `stack_to` | float | `0.0` |
| `on_screen` | bool | `true` |
| `host` | nil | `<CanvasLayer>` |

</details>

<details><summary>methods</summary>

- `_draw()`

</details>

### /root/Main/Command/UnitMarks/Marks/@Node2D@17890
class `Node2D` · script `-`  
15 properties · 1 methods · signals: none

<details><summary>properties</summary>

| property | type | value at dump |
|---|---|---|
| `e` | Dictionary | `Dict[18]` |
| `sig` | Array | `Array[11]` |
| `world` | Vector3 | `(-103.7896, 3.6, -220.5702)` |
| `want` | Vector3 | `(0.0, 0.0, 0.0)` |
| `fresh` | bool | `true` |
| `prev` | Vector3 | `(-103.7896, 3.6, -220.5702)` |
| `cur` | Vector3 | `(-103.7896, 3.6, -220.5702)` |
| `slip` | Vector3 | `(0.0, 0.0, 0.0)` |
| `have` | bool | `true` |
| `set_sig` | int | `0` |
| `at` | Vector2 | `(323.8909, 661.6301)` |
| `stack` | float | `0.0` |
| `stack_to` | float | `0.0` |
| `on_screen` | bool | `true` |
| `host` | nil | `<CanvasLayer>` |

</details>

<details><summary>methods</summary>

- `_draw()`

</details>

### /root/Main/Command/UnitMarks/Marks/@Node2D@17901
class `Node2D` · script `-`  
15 properties · 1 methods · signals: none

<details><summary>properties</summary>

| property | type | value at dump |
|---|---|---|
| `e` | Dictionary | `Dict[18]` |
| `sig` | Array | `Array[11]` |
| `world` | Vector3 | `(-120.5331, 3.6, -262.408)` |
| `want` | Vector3 | `(0.0, 0.0, 0.0)` |
| `fresh` | bool | `true` |
| `prev` | Vector3 | `(-120.5316, 3.6, -262.429)` |
| `cur` | Vector3 | `(-120.5331, 3.6, -262.408)` |
| `slip` | Vector3 | `(0.0, 0.0, 0.0)` |
| `have` | bool | `true` |
| `set_sig` | int | `0` |
| `at` | Vector2 | `(767.5009, 63.7431)` |
| `stack` | float | `0.0` |
| `stack_to` | float | `0.0` |
| `on_screen` | bool | `true` |
| `host` | nil | `<CanvasLayer>` |

</details>

<details><summary>methods</summary>

- `_draw()`

</details>

### /root/Main/Command/UnitRoster
class `CanvasLayer` · script `res://scripts/ui/unit_roster.gd`  
7 properties · 11 methods · signals: none

<details><summary>properties</summary>

| property | type | value at dump |
|---|---|---|
| `command` | Object | `<Node3D>` |
| `marks` | Object | `<CanvasLayer>` |
| `_root` | Object | `<Control>` |
| `_items` | Array | `Array[2]` |
| `_t` | float | `0.023819` |
| `rows` | int | `2` |
| `folded` | bool | `false` |

</details>

<details><summary>methods</summary>

- `_ready()`
- `_process(delta)`
- `used_rect()`
- `_allowed()`
- `left_out(e)`
- `entries(fold)`
- `_many(list, is_fold)`
- `_rebuild()`
- `_left()`
- `_layout(list)`
- `picked(it, additive, again)`

</details>

### /root/Main/Command/UnitRoster/Roster
class `Control` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Command/UnitRoster/Roster/@Control@17891
class `Control` · script `-`  
7 properties · 4 methods · signals: none

<details><summary>properties</summary>

| property | type | value at dump |
|---|---|---|
| `bar` | nil | `<CanvasLayer>` |
| `e` | Dictionary | `Dict[18]` |
| `units` | Array | `Array[0]` |
| `sig` | Array | `Array[12]` |
| `hot` | bool | `false` |
| `_last_click` | int | `-100000` |
| `_turn` | int | `0` |

</details>

<details><summary>methods</summary>

- `_init()`
- `_gui_input(ev)`
- `_notification(what)`
- `_draw()`

</details>

### /root/Main/Command/UnitRoster/Roster/@Control@17892
class `Control` · script `-`  
7 properties · 4 methods · signals: none

<details><summary>properties</summary>

| property | type | value at dump |
|---|---|---|
| `bar` | nil | `<CanvasLayer>` |
| `e` | Dictionary | `Dict[18]` |
| `units` | Array | `Array[0]` |
| `sig` | Array | `Array[12]` |
| `hot` | bool | `false` |
| `_last_click` | int | `-100000` |
| `_turn` | int | `0` |

</details>

<details><summary>methods</summary>

- `_init()`
- `_gui_input(ev)`
- `_notification(what)`
- `_draw()`

</details>

### /root/Main/Command/@MeshInstance3D@17458
class `MeshInstance3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/Command/BuildMask
class `Node3D` · script `res://scripts/ui/build_mask.gd`  
35 properties · 33 methods · signals: none

<details><summary>properties</summary>

| property | type | value at dump |
|---|---|---|
| `game` | Object | `<Node3D>` |
| `command` | Object | `<Node3D>` |
| `_n` | int | `0` |
| `_origin` | Vector2 | `(0.0, 0.0)` |
| `_span` | float | `0.0` |
| `_cand` | 29 | `[]` |
| `_asked` | 29 | `[]` |
| `_px` | 29 | `[]` |
| `_cand_img` | Object | `<null>` |
| `_img` | Object | `<null>` |
| `_tex` | Object | `<null>` |
| `_mat` | Object | `<null>` |
| `_pass` | Object | `<null>` |
| `_tool` | int | `-1` |
| `_team` | int | `-1` |
| `_key` | int | `0` |
| `_cells` | Array | `Array[0]` |
| `_discs` | Array | `Array[0]` |
| `_bounds` | 7 | `[P: (0.0, 0.0), S: (0.0, 0.0)]` |
| `_level` | int | `0` |
| `_reg` | int | `0` |
| `_row` | int | `0` |
| `_col` | int | `0` |
| `_walking` | bool | `false` |
| `_dirty` | bool | `false` |
| `_upload_ms` | int | `0` |
| `_active` | bool | `false` |
| `_fade` | float | `0.0` |
| `_key_t` | float | `0.0` |
| `_men_t` | float | `0.0` |
| `_men` | 35 | `[]` |
| `_men_n` | int | `-1` |
| `asked` | int | `0` |
| `rounds` | int | `0` |
| `spent_us` | int | `0` |

</details>

<details><summary>methods</summary>

- `enabled()`
- `setup(g, cmd)`
- `tick(delta)`
- `_push_fade()`
- `_begin(t, side)`
- `_new_round(fresh)`
- `_extend(more)`
- `_add_region(d)`
- `_refresh_cand()`
- `_restart_walk()`
- `_align(v, s)`
- `_push_bounds()`
- `_regions()`
- `idle_step()`
- `_next_cell()`
- `_ask(c)`
- `_upload()`
- `_refresh_men()`
- `_cover_men()`
- `_merge(pts, r)`
- `_men_centres()`
- `_key_now()`
- `_alloc()`
- `answer_at(p)`
- `spot_at(p)`
- `men_reach(p)`
- `settled()`
- `showing()`
- `region_count()`
- `judge(n, seed)`
- `_drawn_at(p)`
- `_click_ok(p)`
- `due()`

</details>

### /root/Main/SupplyDrops
class `Node` · script `res://scripts/logistics/supply_drops.gd`  
21 properties · 40 methods · signals: none

<details><summary>properties</summary>

| property | type | value at dump |
|---|---|---|
| `game` | nil | `<Node3D>` |
| `clock` | float | `8.33333333333331` |
| `shop` | nil | `<Node>` |
| `drop` | Object | `<Node3D>` |
| `drops` | Array | `Array[0]` |
| `rng` | Object | `<RandomNumberGenerator>` |
| `_next_t` | float | `243.689483642578` |
| `_t` | float | `0.21666666666667` |
| `_serial` | int | `0` |
| `_plane` | Object | `<PackedScene>` |
| `_plane_asked` | bool | `false` |
| `dealt` | int | `0` |
| `taken` | int | `0` |
| `last_taken` | Array | `Array[3]` |
| `seen_n` | int | `0` |
| `down_n` | int | `0` |
| `told_n` | int | `0` |
| `last_lean` | Dictionary | `Dict[0]` |
| `_earned` | Array | `Array[1]` |
| `_earn_t` | float | `21.683333333333` |
| `_lead_terms` | Dictionary | `Dict[0]` |

</details>

<details><summary>methods</summary>

- `wanted(g)`
- `round_start(g)`
- `_ready()`
- `_exit_tree()`
- `_physics_process(delta)`
- `_battle_up()`
- `_tick_smoke()`
- `_sample_income(delta)`
- `_behind()`
- `_worth_lead()`
- `_behind_old()`
- `_centre(t)`
- `_deal()`
- `deal_near(near, r_min, r_max, hold)`
- `_point()`
- `_equidistant(p0, p1, p2)`
- `_clear_of_things(p)`
- `_clear_of_bases(sn, p)`
- `start(id, at, value, hold, bearing, down)`
- `_release(d, p, fdir)`
- `_chute_of(d)`
- `_wind()`
- `sky_top()`
- `load_landed(l)`
- `load_down(_l)`
- `_landed(d)`
- `of(id)`
- `_gone(d)`
- `_smoke(at)`
- `_judge(dt)`
- `_there(at)`
- `_judge_one(d, dt)`
- `_force_at(side, at)`
- `_take(d)`
- `_pay(d)`
- `took_word(side, value)`
- `net_state(list, taken_now)`
- `wanted_by(_team)`
- `test_take(d, side)`
- `test_deal()`

</details>

### /root/Main/SupplyDrops/RoyaleDrop
class `Node3D` · script `res://scripts/modes/royale_drop.gd`  
22 properties · 50 methods · signals: none

<details><summary>properties</summary>

| property | type | value at dump |
|---|---|---|
| `_copies` | Dictionary | `Dict[0]` |
| `copies_made` | int | `0` |
| `copies_woken` | int | `0` |
| `wake_jump_max` | float | `0.0` |
| `_down_at` | Dictionary | `Dict[0]` |
| `royale` | nil | `<Node>` |
| `game` | Object | `<Node3D>` |
| `men` | Array | `Array[0]` |
| `loads` | Array | `Array[0]` |
| `lying` | Array | `Array[0]` |
| `plane_from` | Vector3 | `(0.0, 0.0, 0.0)` |
| `plane_dir` | Vector3 | `(0.0, 0.0, -1.0)` |
| `city_at` | Vector3 | `(0.0, 0.0, 0.0)` |
| `city_r` | float | `176.0` |
| `_plane` | Object | `<null>` |
| `_flights` | Array | `Array[0]` |
| `_mm` | Object | `<MultiMeshInstance3D>` |
| `_mm_low` | Object | `<MultiMeshInstance3D>` |
| `_low_dirty` | bool | `false` |
| `_bed` | int | `-1` |
| `_next_load` | int | `1` |
| `landed` | int | `0` |

</details>

<details><summary>methods</summary>

- `setup(r)`
- `_multi()`
- `_material()`
- `_dyed(c)`
- `_sq(team)`
- `canopy_mesh()`
- `sky_top()`
- `plan_line(rng)`
- `set_line(from, d)`
- `_bomber_model()`
- `_airframe()`
- `_cast(n, how)`
- `_shadow_at(n)`
- `plane_at(clock)`
- `plane_ground(clock)`
- `flight_s()`
- `last_call_s()`
- `set_city(at, r)`
- `time_nearest(at)`
- `reach()`
- `add_man(body, team, i, spot, delay)`
- `low_drop(a)`
- `raise_copies(datas)`
- `copy_named(man)`
- `wake_copy(d)`
- `hang(s)`
- `_aim_chain(sk, names, dirs)`
- `unhang(s)`
- `retarget(team, spots)`
- `up_count(team)`
- `anybody_up()`
- `send_load(kind, team, at, id, hull, bearing, men, lead)`
- `send_flight(at, bearing, lead, release, alt)`
- `_load_node(l)`
- `_physics_process(delta)`
- `_tick_flights(clock)`
- `_release(l)`
- `_tick_men(delta)`
- `_touch_down(a, i)`
- `_tick_loads(delta, _clock)`
- `_chute_off(k, n, kind)`
- `_col_of(l)`
- `_men_node(l)`
- `_skeleton_in(n)`
- `_lay(at, yaw, gust, k, team)`
- `_tick_lying(delta)`
- `_exit_tree()`
- `_sound()`
- `_process(_delta)`
- `_fill_lying()`

</details>

### /root/Main/SupplyDrops/RoyaleDrop/@MultiMeshInstance3D@17459
class `MultiMeshInstance3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/SupplyDrops/RoyaleDrop/@MultiMeshInstance3D@17460
class `MultiMeshInstance3D` · script `-`  
0 properties · 0 methods · signals: none

### /root/Main/BaseAirdrop
class `Node` · script `res://scripts/logistics/base_airdrop.gd`  
13 properties · 22 methods · signals: none

<details><summary>properties</summary>

| property | type | value at dump |
|---|---|---|
| `game` | nil | `<Node3D>` |
| `clock` | float | `8.33333333333331` |
| `shop` | nil | `<Node>` |
| `drop` | Object | `<null>` |
| `drops` | Array | `Array[0]` |
| `rng` | Object | `<RandomNumberGenerator>` |
| `_next` | Dictionary | `Dict[2]` |
| `_serial` | int | `0` |
| `dealt` | int | `0` |
| `paid_n` | int | `0` |
| `paid_supply` | int | `0` |
| `seen_n` | int | `0` |
| `down_n` | int | `0` |

</details>

<details><summary>methods</summary>

- `wanted(g)`
- `round_start(g)`
- `_ready()`
- `_exit_tree()`
- `sky_top()`
- `_physics_process(delta)`
- `_tick()`
- `_schedule()`
- `_base_of(sn, key, mains)`
- `_deal(key, f)`
- `_spot(f)`
- `_clear(p)`
- `_pay(d)`
- `_tally(d)`
- `start(id, team, force, at, bearing, value, age)`
- `_release(d, p, fdir, age)`
- `_landed(d)`
- `_wind()`
- `_ground_col()`
- `of(id)`
- `net_state(list)`
- `test_deal(f)`

</details>

### None
class `None` · script `-`  
0 properties · 0 methods · signals: none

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
| `_acc` | float | `0.226181` |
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
| `_shaders_at` | 31 | `[12, 639, 15]` |
| `_shaders_new` | 31 | `[0, 0, 0]` |
| `game` | Object | `<Node3D>` |
| `_file` | Object | `<FileAccess>` |
| `_logger` | Object | `<Logger>` |
| `_written` | int | `11542` |
| `_full` | bool | `false` |
| `_flush_t` | float | `0.268385` |
| `_state_t` | float | `8.35903833333333` |
| `_frames` | int | `772` |
| `_span` | float | `8.35903833333333` |
| `_worst` | float | `268.338333333333` |
| `_slow` | int | `22` |
| `_cost_us` | int | `36060` |
| `_down` | Dictionary | `Dict[0]` |
| `_burst` | String | `` |
| `_burst_n` | int | `0` |
| `_burst_t` | int | `0` |
| `_typed` | int | `0` |
| `_phase` | String | `match` |
| `_arena_id` | int | `2808069766549` |
| `_match_us` | int | `68142204` |
| `_supply_id` | int | `3646846708427` |
| `_seen` | Dictionary | `Dict[11]` |
| `_last_supply` | Dictionary | `Dict[2]` |
| `_session_id` | int | `1671195264398` |
| `_pause_id` | int | `4036547892025` |
| `_menu_id` | int | `2335170377343` |
| `_record` | Object | `<RefCounted>` |
| `_records` | 34 | `["user://play_logs/rec_2026-12-07_12-14-52_1.jsonl"]` |
| `_match_n` | int | `1` |
| `_marks` | int | `0` |
| `_record_over` | int | `0` |
| `_toast` | Object | `<null>` |
| `_toast_t` | float | `0.0` |
| `_note_layer` | Object | `<null>` |
| `_note_edit` | Object | `<null>` |
| `_note_mark` | int | `0` |
| `_writing` | int | `19982` |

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
