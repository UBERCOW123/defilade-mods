extends Node3D
# Eagle Eye datalink AR overlay, drawn through walls:
#   a box round every shown unit, in one of three styles (set_modes):
#     L corners      short L brackets on the 8 corners of the 3D box
#     Camera panel   a flat translucent rectangle facing the camera, outlined
#     Box (original) the v0.1 grey translucent 3D box with grey edges
#   a skeleton: blue on friendlies, red on tracked enemies, orange on
#   flankers, with a line from each man tasked onto a flanker
#   the game's own x-ray silhouette (soldier.set_xray) on tracked enemies,
#   by default only while the camera cannot see them (keeps their texture)
#   casualties: a very faint box with a red X, no skeleton, fading out
#   stale tracks: a last-known-position marker (see detail levels)
#   spotted vehicles: a box sized from the hull's own meshes
#   a one-line HUD readout
#
# Detail levels (set_modes), how much the picture is allowed to know:
#   Original        every live track and every friendly gets the full
#                   22-bone skeleton in real time; stale tracks are a square
#                   and post at the last known position
#   Sensor-graded   a track is drawn as well as its source can see it:
#                     eyes (an FI man's helmet camera): 14-point pose
#                       skeleton, the keypoints a pose-estimation model gives
#                     squad (the squad AI's own contact): pose, dimmer, held
#                       at the network rate (net_hz) and dead-reckoned
#                     uav (drone camera, looking down): box + velocity
#                       leader only, held at the network rate
#                   friendlies send their own pose (suit IMUs): skeleton.
#                   Units the camera cannot see get dashed box edges and
#                   dimmer limbs. Stale tracks: a ground ring round where he
#                   can have got to (dead-reckoned, growing at run speed).
#   Sensor-limited  (the chosen look) Sensor-graded, plus the limits of
#                   the sensors:
#                     helmet camera: full pose while the observer is within
#                       pose_full_k of the FI sight range, torso to
#                       pose_torso_k, box + movement line beyond
#                     squad AI contact: box + movement line (a report of
#                       where he is, not a picture of him)
#                     drones: box + movement line; the Thunder gives a torso
#                       within thunder_torso_m
#                     non-FI friendlies have no suit: box + movement line (BFT)
#                   No simulated sensor error: it read as the overlay
#                   misbehaving (and moved while paused).
#   Movement line: speed x lead_s, at most lead_max_m; on enemies it fades
#   out between lead_fade_from_s and lead_fade_to_s after the last sighting.
#
# Rendering: everything is ONE MultiMesh draw. Each drawn thing is a row of
# a float data texture (RF, ROW_F floats: transforms, box, colour, flags,
# bone positions); one instance per row runs a fixed template of N_PRIM
# primitives through the shader below, which reads the row, builds each line
# as an anti-aliased, pixel-width capsule (round joints, optional glow and
# dashes) or each fill as a quad, and collapses what the row's flags turn
# off. The CPU only copies a few transforms and the bone array per unit, so
# 250 units cost a fraction of the old per-vertex GDScript build.
#
# Bones are read in the skeleton's skeleton_updated signal: the game poses
# soldiers with its own SkeletonModifier3D (soldier._pose), and outside that
# signal get_bone_global_pose() returns the pose from BEFORE the modifier,
# which is what made v0.1 wireframes drift from the models. Off-screen units
# skip that read; units too small on screen for a skeleton read it at 5 Hz.

var api = null
var B: Dictionary = {}
var link = null               # datalink (lib/datalink.gd): track sources for the detail levels

var _hud: Label = null
var ui_layer: CanvasLayer = null   # HUD layer, also holds the tactics panel
var _skel: Dictionary = {}    # body id -> unit record (see _skeleton_of)
var _xray: Dictionary = {}    # enemy id -> [body, was_on]
var _vbox: Dictionary = {}    # vehicle id -> [lo, hi] hull box from its meshes

var _friend_col := Color(0.25, 0.62, 1.0, 0.95)
var _enemy_col := Color(1.0, 0.22, 0.16, 0.95)
var _xray_tint := Color(1.0, 0.25, 0.2, 0.6)
var _flank_col := Color(1.0, 0.68, 0.1, 0.95)
var _task_col := Color(1.0, 0.68, 0.1, 0.55)

var box_style := 1            # 0 original box, 1 L corners, 2 camera panel
var detail := 1               # 0 original, 1 sensor-graded, 2 sensor-limited

# --- renderer -------------------------------------------------------------
const ROW_F := 201            # floats per row: 19 header vec3 + 2 x BMAX bone vec3 (pose, previous pose)
const BMAX := 24

const F_SKEL := 1
const F_KP := 2
const F_TORSO := 4
const F_HDIA := 8
const F_HRING := 16
const F_BOX := 32
const F_BOXTINT := 64
const F_X := 128
const F_GSQ := 256
const F_GRING := 512
const F_POST := 1024
const F_LEAD := 2048
const F_LINE := 4096
const F_DASH := 8192
const F_LIMBS := F_SKEL | F_KP | F_TORSO | F_HDIA | F_HRING
const N_PRIM := 96

const KP_BONES := ["Head", "Neck", "LeftUpperArm", "RightUpperArm", "LeftLowerArm", "RightLowerArm", "LeftHand", "RightHand", "LeftUpperLeg", "RightUpperLeg", "LeftLowerLeg", "RightLowerLeg", "LeftFoot", "RightFoot"]
# [a, b, torso] by KP_BONES index: head-neck, shoulders, arms, flanks, hips, legs
const KP_LINKS := [[0, 1, 1], [1, 2, 1], [1, 3, 1], [2, 4, 0], [4, 6, 0], [3, 5, 0], [5, 7, 0], [2, 8, 1], [3, 9, 1], [8, 9, 1], [8, 10, 0], [10, 12, 0], [9, 11, 0], [11, 13, 0]]

var _mm := MultiMesh.new()
var _mmi := MultiMeshInstance3D.new()
var _mat := ShaderMaterial.new()
var _tex: ImageTexture = null
var _cap := 0
var _buf := PackedFloat32Array()
var _rows := 0
var _zero := PackedFloat32Array()
var _ref_par := PackedInt32Array()
var _bones_set := false

# --- per frame ------------------------------------------------------------
var _cam_pos := Vector3.ZERO
var _px_per_m := 0.001        # world metres per screen pixel at 1 m (perspective)
var _ortho_px := 0.0          # world metres per pixel (orthographic), 0 = perspective
var _planes: Array = []
var _ms := 0
var _dt := 0.016
var _last_ms := 0
var _occ_list: Array = []     # bodies drawn this frame, for the occlusion round-robin
var _occ_rr := 0
var _occ_q := PhysicsRayQueryParameters3D.new()

# tunables (balance.json "overlay")
var _edge_px := 1.4
var _lod_px := 22.0
var _occ_dim := 0.6
var _relay_dim := 0.75
var _net_ms := 200
var _pose_full := 0.55
var _pose_torso := 0.85
var _thunder_pose := 80.0
var _lead_fade := Vector2(0.3, 1.0)
var _report_col := Color(1.0, 0.6, 0.3, 0.85)


func setup(a, balance: Dictionary) -> void:
	api = a
	B = balance
	name = "FutureSoldierDatalink"
	_friend_col = _col(B.get("friend_limb"), _friend_col)
	_enemy_col = _col(B.get("enemy_limb"), _enemy_col)
	_xray_tint = _col(B.get("xray_tint"), _xray_tint)
	_flank_col = _col(B.get("flank_limb"), _flank_col)
	_task_col = _col(B.get("task_line"), _task_col)
	_report_col = _col(B.get("report_line"), _report_col)
	_edge_px = float(B.get("edge_px", 1.4))
	_lod_px = float(B.get("lod_px", 22.0))
	_occ_dim = float(B.get("occ_dim", 0.6))
	_relay_dim = float(B.get("relay_dim", 0.75))
	_net_ms = int(1000.0 / maxf(0.5, float(B.get("net_hz", 5.0))))
	_pose_full = float(B.get("pose_full_k", 0.55))     # share of the FI sight range
	_pose_torso = float(B.get("pose_torso_k", 0.85))
	_thunder_pose = float(B.get("thunder_torso_m", 80.0))
	_lead_fade = Vector2(float(B.get("lead_fade_from_s", 0.3)), float(B.get("lead_fade_to_s", 1.0)))
	var g: float = float(B.get("box_grey", 0.72))

	var sh := Shader.new()
	sh.code = SHADER
	_mat.shader = sh
	_mat.render_priority = 100
	_mat.set_shader_parameter("edge_col", Color(g, g, g, float(B.get("edge_alpha", 0.85))))
	_mat.set_shader_parameter("fill_col", Color(g, g, g, float(B.get("box_alpha", 0.14))))
	_mat.set_shader_parameter("limb_px", float(B.get("limb_px", 1.3)))
	_mat.set_shader_parameter("edge_px", _edge_px)
	_mat.set_shader_parameter("line_px", _edge_px)
	_mat.set_shader_parameter("corner_frac", float(B.get("corner_frac", 0.25)))
	_mat.set_shader_parameter("glow_px", float(B.get("glow_px", 2.5)))
	_mat.set_shader_parameter("glow_a", float(B.get("glow_a", 0.22)))
	_mat.set_shader_parameter("dash_px", float(B.get("dash_px", 5.0)))
	_mat.set_shader_parameter("lead_s", float(B.get("lead_s", 0.6)))
	_mat.set_shader_parameter("lead_max", float(B.get("lead_max_m", 3.0)))
	_mat.set_shader_parameter("box_style", box_style)
	_mat.set_shader_parameter("bone_n", 0)

	_mm.transform_format = MultiMesh.TRANSFORM_3D
	_mm.use_custom_data = true
	_mm.mesh = _template()
	_mmi.multimesh = _mm
	_mmi.material_override = _mat
	_mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_mmi.ignore_occlusion_culling = true
	_mmi.custom_aabb = AABB(Vector3(-1.0e5, -1.0e5, -1.0e5), Vector3(2.0e5, 2.0e5, 2.0e5))
	_mmi.top_level = true
	_mmi.visible = false
	add_child(_mmi)
	_zero.resize(BMAX * 3)
	_occ_q.collision_mask = 9   # world | roof

	var layer := CanvasLayer.new()
	layer.layer = 20
	add_child(layer)
	ui_layer = layer
	_hud = Label.new()
	_hud.position = Vector2(14, 96)
	_hud.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_hud.add_theme_font_size_override("font_size", 14)
	_hud.add_theme_color_override("font_color", Color(0.55, 0.8, 1.0))
	_hud.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.9))
	_hud.add_theme_constant_override("outline_size", 4)
	layer.add_child(_hud)


# box: "L corners" / "Camera panel" / "Box (original)";
# level: "Original" / "Sensor-graded" / "Sensor-limited".
func set_modes(box: String, level: String) -> void:
	var bs := 1
	if box.begins_with("Box"):
		bs = 0
	elif box.begins_with("Camera"):
		bs = 2
	if bs != box_style:
		box_style = bs
		_mat.set_shader_parameter("box_style", bs)
	detail = 0 if level.begins_with("Original") else (2 if level.begins_with("Sensor-limited") else 1)


# Flicker probes (Settings): renderer "GPU" / "CPU (old)" swaps in the
# pre-GPU overlay (lib/overlay_cpu.gd) for a straight A/B; dbg "Hard lines"
# turns off the shader's anti-aliasing and glow; "Frame log" writes 5 s of
# per-frame timing for the unit (friendly or tracked enemy) nearest the screen centre to
# <mod>/out/overlay_frames_<time>.csv.
var _cpu = null
var _use_cpu := false
var _soft := 1
var _logging := false
var _log_armed := false
var _log: FileAccess = null
var _log_until := 0
var _log_body = null
var _log_last_cbn := 0

func set_debug(renderer: String, dbg: String) -> void:
	_use_cpu = renderer.begins_with("CPU")
	if not _use_cpu and _cpu != null:
		_cpu.clear()
	var soft := 0 if dbg.begins_with("Hard") else 1
	if soft != _soft:
		_soft = soft
		_mat.set_shader_parameter("soft", soft)
	# one 5 s log each time the setting is switched to Frame log
	var want_log := dbg.begins_with("Frame")
	if want_log and not _log_armed:
		_logging = true
		_log_until = Time.get_ticks_msec() + 5000
		_log_body = null
	elif not want_log and _log_armed:
		_logging = false
		_close_log()
	_log_armed = want_log


func set_hud(text: String) -> void:
	if _hud != null:
		_hud.text = text


func clear() -> void:
	_mm.visible_instance_count = 0
	_mmi.visible = false
	if _cpu != null:
		_cpu.clear()


# enemies: live tracks only. flank: enemy id -> true;
# tasks: [[shooter, enemy], ...]; ghosts: [[last known pos, 0..1 age], ...]
# proof: [[from, to, colour], ...] observer-to-enemy lines (the F8 proof view)
func draw(friends: Array, enemies: Array, cam, flank: Dictionary = {}, tasks: Array = [], ghosts: Array = [], dead: Array = [], vehicles: Array = [], proof: Array = []) -> void:
	if cam == null or not is_instance_valid(cam):
		clear()
		return
	if _use_cpu:
		_mm.visible_instance_count = 0
		_mmi.visible = false
		if _cpu == null:
			var S = api.load_script("lib/overlay_cpu.gd")
			if S != null:
				_cpu = S.new()
				_cpu.setup(api, B)
				add_child(_cpu)
		if _cpu != null:
			_cpu.draw(friends, enemies, cam, flank, tasks, ghosts, dead, vehicles, proof)
		if _logging:
			_frame_log(friends + enemies, cam)
		return
	_begin(cam)
	var cap: int = int(B.get("max_units", 250))
	var n := 0
	# Enemies first: with a big friendly list they must never be the ones cut.
	# Off-screen units are skipped and do not count towards the cap.
	for e in enemies:
		if n >= cap:
			break
		if not is_instance_valid(e):
			continue
		var col := _flank_col if flank.has(e.get_instance_id()) else _enemy_col
		if _unit(e, col, 2):
			n += 1
	for f in friends:
		if n >= cap:
			break
		if not is_instance_valid(f):
			continue
		if _unit(f, _friend_col, 0 if f.has_meta("fs_member") else 1):
			n += 1
	for t in tasks:
		var a = t[0]
		var b = t[1]
		if is_instance_valid(a) and is_instance_valid(b):
			_line(a.chest_position(), b.chest_position(), _task_col, _edge_px)
	for pl in proof:
		_line(pl[0], pl[1], pl[2], float(B.get("proof_px", 1.8)))
	if detail == 0 or link == null:
		for gh in ghosts:
			_ghost_square(gh[0], float(gh[1]))
	else:
		_ghost_marks()
	if link != null and link.has_method("report_list"):
		_reports()
	for d in dead:
		_casualty(d[0], d[1], float(d[2]))
	for vm in vehicles:
		_vehicle(vm[0], bool(vm[1]), bool(vm[2]))
	_end()
	if _logging:
		_frame_log(friends + enemies, cam)


# One CSV line a frame for one friendly (see set_debug). Columns: frames
# drawn, process frame, physics frame, ms, physics interpolation fraction,
# renderer, skeleton_updated emissions since the last line, process frame of
# the last emission, body origin, skeleton origin, head bone in the world as
# drawn this frame, rows.
func _frame_log(friends: Array, cam) -> void:
	if not _logging:
		return
	var ms := Time.get_ticks_msec()
	if ms > _log_until:
		_logging = false
		var wrote := _log != null
		_close_log()
		if wrote:
			api.notify("Overlay frame log written to out/ (overlay_frames_*.csv).", "info", 4.0)
		else:
			api.notify("Overlay frame log: no friendly or tracked enemy on screen, nothing written.", "warn", 4.0)
		return
	if _log_body == null or not is_instance_valid(_log_body):
		var vp: Vector2 = cam.get_viewport().get_visible_rect().size * 0.5
		var best := INF
		for f in friends:
			if not is_instance_valid(f) or cam.is_position_behind(f.global_position):
				continue
			var d: float = cam.unproject_position(f.global_position).distance_to(vp)
			if d < best:
				best = d
				_log_body = f
		if _log_body == null:
			return
	if _log == null:
		var dir: String = api.mod_dir.path_join("out")
		DirAccess.make_dir_recursive_absolute(dir)
		_log = FileAccess.open(dir.path_join("overlay_frames_%d.csv" % Time.get_unix_time_from_system()), FileAccess.WRITE)
		if _log == null:
			_logging = false
			return
		var v = cam.get_viewport()
		_log.store_line("# renderer %s | thread_model %s | physics_interpolation %s | physics %d Hz | max_fps %d | vsync %d | taa %s | msaa %d | ssaa %d | scaling %d x %.2f | body %s" % [
			"CPU" if _use_cpu else "GPU", str(ProjectSettings.get_setting("rendering/driver/threads/thread_model", "?")),
			str(get_tree().physics_interpolation), Engine.physics_ticks_per_second, Engine.max_fps,
			DisplayServer.window_get_vsync_mode(), str(v.use_taa), int(v.msaa_3d), int(v.screen_space_aa),
			int(v.scaling_3d_mode), v.scaling_3d_scale, str(_log_body.name)])
		_log.store_line("drawn,proc,phys,ms,frac,cpu,cbn,cb_frame,bx,by,bz,sx,sy,sz,hx,hy,hz,rows,ix,iy,iz")
	var rec: Dictionary = _skeleton_of(_log_body)
	var cbn: int = int(rec.get("cbn", 0))
	var bp: Vector3 = _log_body.global_position
	var ip: Vector3 = _shown(_log_body).origin
	var sp := Vector3.ZERO
	var hp := Vector3.ZERO
	if rec.has("s") and is_instance_valid(rec["s"]):
		var sx: Transform3D = _shown(_log_body) * (_log_body.global_transform.affine_inverse() * rec["s"].global_transform)
		sp = sx.origin
		var loc: PackedVector3Array = rec.get("loc", PackedVector3Array())
		var h: int = rec["s"].find_bone("Head")
		if h >= 0 and h < loc.size():
			hp = sx * loc[h]
	_log.store_line("%d,%d,%d,%d,%.3f,%d,%d,%d,%.4f,%.4f,%.4f,%.4f,%.4f,%.4f,%.4f,%.4f,%.4f,%d,%.4f,%.4f,%.4f" % [
		Engine.get_frames_drawn(), Engine.get_process_frames(), Engine.get_physics_frames(), ms,
		Engine.get_physics_interpolation_fraction(), 1 if _use_cpu else 0, cbn - _log_last_cbn, int(rec.get("cbf", -1)),
		bp.x, bp.y, bp.z, sp.x, sp.y, sp.z, hp.x, hp.y, hp.z, _rows, ip.x, ip.y, ip.z])
	_log_last_cbn = cbn


func _close_log() -> void:
	if _log != null:
		_log.close()
		_log = null


# Every frame from _process: a slice of camera-to-chest rays, so units the
# camera cannot see can be drawn dashed (Sensor-graded and up).
func tick_occlusion(cam) -> void:
	if detail == 0 or cam == null or not is_instance_valid(cam) or _occ_list.is_empty():
		return
	var space = cam.get_world_3d().direct_space_state
	var per: int = mini(_occ_list.size(), int(B.get("occ_rays", 40)))
	_occ_q.from = cam.global_position
	for k in per:
		_occ_rr = (_occ_rr + 1) % _occ_list.size()
		var b = _occ_list[_occ_rr]
		if not is_instance_valid(b):
			continue
		var rec = _skel.get(b.get_instance_id())
		if rec == null:
			continue
		_occ_q.to = b.global_position + Vector3(0.0, 1.2, 0.0)
		rec["occ"] = not space.intersect_ray(_occ_q).is_empty()


# Turn the game's x-ray silhouette on for these enemies. mode: "Off",
# "Always", or "Behind cover only" (only while the camera's line to the
# enemy's chest is blocked by world/roof geometry, so seen enemies keep
# their normal texture).
func sync_xray(enemies: Array, mode: String, cam) -> void:
	var want := {}
	if mode != "Off":
		var space = null
		var from := Vector3.ZERO
		if mode != "Always" and cam != null and is_instance_valid(cam):
			space = cam.get_world_3d().direct_space_state
			from = cam.global_position
		for e in enemies:
			if not is_instance_valid(e) or not e.has_method("set_xray"):
				continue
			if space != null:
				var q := PhysicsRayQueryParameters3D.create(from, e.chest_position(), 9)
				if space.intersect_ray(q).is_empty():
					continue   # in plain view: keep the texture
			want[e.get_instance_id()] = e
	for id in _xray.keys():
		if not want.has(id):
			var rec: Array = _xray[id]
			var e = rec[0]
			if is_instance_valid(e) and not rec[1]:
				e.set_xray(false, _xray_tint)
			_xray.erase(id)
	for id in want.keys():
		if _xray.has(id):
			continue
		var e = want[id]
		var was = e.get("_xray_on")
		_xray[id] = [e, typeof(was) == TYPE_BOOL and was]
		e.set_xray(true, _xray_tint)


func release() -> void:
	sync_xray([], "Off", null)
	clear()
	_close_log()
	if _cpu != null and is_instance_valid(_cpu):
		_cpu.release()
	for id in _skel.keys():
		_forget(id)
	_skel.clear()
	_occ_list.clear()


# ---------------------------------------------------------------------------
# Frame

func _begin(cam) -> void:
	_buf.clear()
	_rows = 0
	_occ_list.clear()
	_ms = Time.get_ticks_msec()
	_dt = clampf(float(_ms - _last_ms) / 1000.0, 0.0, 0.25)
	_last_ms = _ms
	_cam_pos = cam.global_position
	_planes = cam.get_frustum()
	var vh: float = maxf(1.0, cam.get_viewport().get_visible_rect().size.y)
	if cam.projection == Camera3D.PROJECTION_ORTHOGONAL:
		_ortho_px = cam.size / vh
	else:
		_ortho_px = 0.0
		_px_per_m = 2.0 * tan(deg_to_rad(cam.fov) * 0.5) / vh


func _end() -> void:
	if _rows == 0:
		clear()
		return
	if _rows > _cap:
		_grow(_rows)
	_buf.resize(_cap * ROW_F)
	var img := Image.create_from_data(ROW_F, _cap, false, Image.FORMAT_RF, _buf.to_byte_array())
	if _tex == null or _tex.get_height() != _cap:
		_tex = ImageTexture.create_from_image(img)
		_mat.set_shader_parameter("data", _tex)
	else:
		_tex.update(img)
	_mm.visible_instance_count = _rows
	_mmi.visible = true


func _grow(need: int) -> void:
	var c := 64
	while c < need:
		c *= 2
	_mm.visible_instance_count = 0
	_mm.instance_count = c
	for i in c:
		_mm.set_instance_transform(i, Transform3D.IDENTITY)
		_mm.set_instance_custom_data(i, Color(float(i), 0.0, 0.0, 0.0))
	_cap = c


# The transform as drawn this frame. The game runs physics at 30 Hz with
# physics interpolation: global_transform is the last physics tick, while
# the renderer draws every model smoothed between ticks. Reading the tick
# made boxes and skeletons jump forward every 3-4 frames on moving units
# (the "tied to frames" flicker, seen in out/overlay_frames_*.csv).
func _shown(n: Node3D) -> Transform3D:
	if n.is_physics_interpolated_and_enabled():
		return n.get_global_transform_interpolated()
	return n.global_transform


func _in_view(p: Vector3, r: float) -> bool:
	for pl in _planes:
		if pl.distance_to(p) > r:
			return false
	return true


# Screen height of a man-sized thing at p, in pixels.
func _px_tall(p: Vector3) -> float:
	if _ortho_px > 0.0:
		return 1.8 / _ortho_px
	return 1.8 / maxf(0.001, _cam_pos.distance_to(p) * _px_per_m)


# One row. sx: skeleton transform; bx: box transform; lo/hi box in bx space;
# k = (fill_k, edge_k, limb_k, ring radius); nz = (unused, unused
# m, seed); la/lb: line ends; dr: seconds of dead reckoning along vel;
# lpx: line width (X, ghost, task and proof lines).
func _row(sx: Transform3D, bx: Transform3D, lo: Vector3, hi: Vector3, col: Color, flags: int, k: Vector4, nz: Vector3, vel: Vector3, la: Vector3, lb: Vector3, dr: float, lpx: float, bones: PackedFloat32Array, dk: float = 0.0, prev: PackedFloat32Array = PackedFloat32Array(), blend: float = 1.0, lead_a: float = 1.0) -> void:
	var s := sx.basis
	var o := sx.origin
	var c := bx.basis
	var p := bx.origin
	_buf.append_array(PackedFloat32Array([
		s.x.x, s.x.y, s.x.z, s.y.x, s.y.y, s.y.z, s.z.x, s.z.y, s.z.z, o.x, o.y, o.z,
		c.x.x, c.x.y, c.x.z, c.y.x, c.y.y, c.y.z, c.z.x, c.z.y, c.z.z, p.x, p.y, p.z,
		lo.x, lo.y, lo.z, hi.x, hi.y, hi.z,
		col.r, col.g, col.b, col.a, float(flags), k.x,
		nz.x, nz.y, nz.z, vel.x, vel.y, vel.z,
		la.x, la.y, la.z, lb.x, lb.y, lb.z,
		k.y, k.w, k.z, dr, lpx, dk,
		blend, lead_a, 0.0]))
	if bones.size() == BMAX * 3:
		_buf.append_array(bones)
	else:
		_buf.append_array(_zero)
	if blend < 0.999 and prev.size() == BMAX * 3:
		_buf.append_array(prev)
	else:
		_buf.append_array(_zero)
	_rows += 1


# ---------------------------------------------------------------------------
# Units. kind: 0 FI friendly, 1 other friendly, 2 enemy.

func _unit(body, limb: Color, kind: int) -> bool:
	var hull = body.get("hull_body")
	if typeof(hull) == TYPE_OBJECT and is_instance_valid(hull):
		return false   # riding inside a vehicle
	var raw: Transform3D = body.global_transform
	var xf: Transform3D = _shown(body)
	var mid: Vector3 = xf.origin + Vector3(0.0, 0.9, 0.0)
	var rec: Dictionary = _skeleton_of(body)
	# Bones keep updating a little past the screen edge, so a man walking
	# into view never shows one frame of a stale pose.
	rec["vis"] = _in_view(mid, 8.0)
	if not rec["vis"] or not _in_view(mid, 1.6):
		return false
	# LOD with hysteresis: no skeleton popping on and off at the threshold
	var px := _px_tall(mid)
	var lod: bool = px < _lod_px * (1.25 if rec["lod"] else 1.0)
	rec["lod"] = lod
	_bounds_tick(rec, raw)
	_occ_list.append(body)

	var has_sk: bool = rec.has("s") and rec["ok"] and is_instance_valid(rec["s"])
	# the skeleton rides on the body: carry it by the body's smoothed transform
	var sx: Transform3D = (xf * (raw.affine_inverse() * rec["s"].global_transform)) if has_sk else Transform3D.IDENTITY
	var bones: PackedFloat32Array = rec["locf"] if has_sk else _zero
	var lo: Vector3 = rec["lo_s"]
	var hi: Vector3 = rec["hi_s"]
	# Occlusion eased over ~0.3 s: a ray grazing a wall edge must not blink
	# the dashes and the dimming on and off.
	var occ_t: float = 1.0 if (detail > 0 and rec.get("occ", false)) else 0.0
	var occ_f: float = move_toward(float(rec.get("occ_f", 0.0)), occ_t, _dt * 3.5)
	rec["occ_f"] = occ_f
	var flags := F_BOX
	var limb_k := 1.0
	var hold := false
	var vel := Vector3.ZERO
	var lead_a := 1.0

	if detail == 0:
		flags |= F_SKEL | F_HDIA
	elif kind == 2:
		var tr = link.tracks.get(body.get_instance_id()) if link != null else null
		var src: String = _tier(tr)
		vel = tr["vel"] if tr != null else Vector3.ZERO
		flags |= F_LEAD
		# movement line: fades out once no sensor has seen him for a moment
		if tr != null:
			var age: float = link.now - float(tr["t"])
			lead_a = 1.0 - clampf((age - _lead_fade.x) / maxf(0.01, _lead_fade.y - _lead_fade.x), 0.0, 1.0)
		if detail < 2:
			# Sensor-graded
			if src == "uav":
				hold = true
			elif src == "squad":
				hold = true
				limb_k = _relay_dim
				flags |= F_KP | F_HRING
			else:
				flags |= F_KP | F_HRING
		elif src == "uav":
			# Sensor-limited, drone: box + movement line, network rate. The
			# Thunder's stabilised sensor ball resolves a torso up close.
			hold = true
			var by = tr.get("uav_by") if tr != null else null
			if by != null and is_instance_valid(by) and by is Node3D and _is_thunder(by) and by.global_position.distance_to(xf.origin) <= _thunder_pose:
				flags |= F_KP | F_HRING | F_TORSO
		elif src == "squad":
			# Sensor-limited, the squad AI's own contact: a report of where he
			# is, not a picture of how he stands
			hold = true
		else:
			# Sensor-limited, an FI helmet camera: pose by the observer's range
			# as a share of the sight range, with a 10% band so a man on a
			# boundary does not flip between levels
			flags |= F_KP | F_HRING
			var by = tr.get("eyes_by", tr.get("by")) if tr != null else null
			var sight: float = float(link.B.get("sight_m", 90.0))
			var r: float = 0.0
			if by != null and is_instance_valid(by) and by is Node3D:
				r = by.global_position.distance_to(xf.origin)
			var z: int = int(rec.get("pz", 0))
			var lim0 := sight * _pose_full * (1.1 if z == 0 else 0.9)
			var lim1 := sight * _pose_torso * (1.1 if z <= 1 else 0.9)
			z = 0 if r <= lim0 else (1 if r <= lim1 else 2)
			rec["pz"] = z
			if z == 2:
				flags &= ~F_LIMBS
			elif z == 1:
				flags |= F_TORSO
	else:
		var v = body.get("velocity")
		if typeof(v) == TYPE_VECTOR3:
			vel = Vector3(v.x, 0.0, v.z)
		if detail == 2 and kind == 1:
			flags |= F_LEAD   # no suit: blue-force position only
		else:
			flags |= F_KP | F_HRING
	if lod or not has_sk:
		flags &= ~F_LIMBS
	if occ_f > 0.01:
		flags |= F_DASH
		limb_k *= lerpf(1.0, _occ_dim, occ_f)

	var prev := _zero
	var blend := 1.0
	if hold:
		# Network-rate samples, played back one sample late: everything
		# (position, facing, box, pose) moves from the previous sample to the
		# latest across the interval, about 0.2 s of network latency. It used
		# to dead-reckon ahead on the track's velocity, which is averaged from
		# mixed sensor reports: the box overshot, was pulled back at every
		# sample and its facing snapped, the "sometimes jiggles" boxes.
		# Playback between real samples has no error to correct.
		if rec.has("h_ms") and _ms - int(rec.get("h_shown_ms", -100000)) > 250:
			for key in ["h_ms", "h_b", "h_pb", "h_lo", "h_hi", "h_plo", "h_phi", "h_xf", "h_pxf", "h_sx", "h_psx", "h_v"]:
				rec.erase(key)   # off screen a while: start fresh, don't slide from the old spot
		if not rec.has("h_ms") or _ms - int(rec["h_ms"]) >= _net_ms:
			var first := not rec.has("h_ms")
			rec["h_pxf"] = rec.get("h_xf", xf)
			rec["h_psx"] = rec.get("h_sx", sx)
			rec["h_pb"] = rec.get("h_b", bones)
			rec["h_plo"] = rec.get("h_lo", lo)
			rec["h_phi"] = rec.get("h_hi", hi)
			if first and rec.has("h_shown") and _ms - int(rec.get("h_shown_ms", -100000)) <= 250:
				# coming from the live view: start from where he was drawn
				rec["h_pxf"] = rec["h_shown"]
				rec["h_psx"] = rec.get("h_shown_sx", sx)
			rec["h_ms"] = _ms
			rec["h_sx"] = sx
			rec["h_xf"] = xf
			rec["h_b"] = bones
			rec["h_lo"] = lo
			rec["h_hi"] = hi
			rec["h_v"] = vel
		var age := float(_ms - int(rec["h_ms"])) / 1000.0
		blend = clampf(age * 1000.0 / float(_net_ms), 0.0, 1.0)
		xf = (rec["h_pxf"] as Transform3D).interpolate_with(rec["h_xf"], blend)
		sx = (rec["h_psx"] as Transform3D).interpolate_with(rec["h_sx"], blend)
		bones = rec["h_b"]
		prev = rec["h_pb"]
		lo = (rec["h_plo"] as Vector3).lerp(rec["h_lo"], blend)
		hi = (rec["h_phi"] as Vector3).lerp(rec["h_hi"], blend)
		vel = rec["h_v"]
	else:
		if rec.has("h_ms") and _ms - int(rec.get("h_shown_ms", -100000)) > 250:
			for key in ["h_ms", "h_b", "h_pb", "h_lo", "h_hi", "h_plo", "h_phi", "h_xf", "h_pxf", "h_sx", "h_psx", "h_v"]:
				rec.erase(key)   # not drawn lately: nothing on screen to ease from
		if rec.has("h_ms"):
			# back to the live view (a helmet camera has him again): the held
			# box ran ~0.2 s behind, so ease that gap out instead of jumping
			rec["x_err"] = (rec["h_shown"] as Transform3D).origin - xf.origin
			rec["x_ms"] = _ms
			for key in ["h_ms", "h_b", "h_pb", "h_lo", "h_hi", "h_plo", "h_phi", "h_xf", "h_pxf", "h_sx", "h_psx", "h_v"]:
				rec.erase(key)
		if rec.has("x_ms"):
			var ea := float(_ms - int(rec["x_ms"])) / 1000.0
			if ea > 0.6:
				rec.erase("x_ms")
				rec.erase("x_err")
			else:
				var off: Vector3 = (rec["x_err"] as Vector3) * exp(-ea * 9.0)
				xf.origin += off
				sx.origin += off
	rec["h_shown"] = xf
	rec["h_shown_sx"] = sx
	rec["h_shown_ms"] = _ms
	_row(sx, xf, lo, hi, limb, flags, Vector4(1.0, 1.0, limb_k, 0.0), Vector3(0.0, 0.0, rec["seed"]), vel, Vector3.ZERO, Vector3.ZERO, 0.0, _edge_px, bones, occ_f, prev, blend, lead_a)
	return true


func _is_thunder(n) -> bool:
	for pair in link.extra_uavs:
		if is_same(pair[0], n):
			return true
	return false


# Which source to draw a track as: the best one that has seen him within
# tier_keep_s, not just the latest. A man watched by a helmet camera AND
# held by the squad AI is reported by both several times a second; going by
# the latest report made his skeleton flip between live and held.
func _tier(tr) -> String:
	if tr == null:
		return "eyes"
	var seen = tr.get("seen")
	if typeof(seen) != TYPE_DICTIONARY:
		return str(tr["src"])
	var keep: float = float(B.get("tier_keep_s", 1.0))
	for s in ["eyes", "squad", "uav"]:
		if link.now - float(seen.get(s, -INF)) <= keep:
			return s
	return str(tr["src"])


# Box round the bones in the body's own frame, re-measured at 5 Hz and
# eased, so it follows stance changes without breathing with every stride.
func _bounds_tick(rec: Dictionary, xf: Transform3D) -> void:
	if _ms >= int(rec["bt"]):
		rec["bt"] = _ms + 200
		var raw := _bounds(xf, rec)
		if not rec["lo_set"]:
			rec["lo_s"] = raw[0]
			rec["hi_s"] = raw[1]
			rec["lo_set"] = true
		rec["lo_r"] = raw[0]
		rec["hi_r"] = raw[1]
	var k := 1.0 - exp(-_dt * 8.0)
	rec["lo_s"] = (rec["lo_s"] as Vector3).lerp(rec["lo_r"], k)
	rec["hi_s"] = (rec["hi_s"] as Vector3).lerp(rec["hi_r"], k)


func _bounds(xf: Transform3D, rec: Dictionary) -> Array:
	var loc: PackedVector3Array = rec.get("loc", PackedVector3Array())
	var s = rec.get("s")
	if loc.is_empty() or s == null or not is_instance_valid(s):
		return [Vector3(-0.3, 0.0, -0.3), Vector3(0.3, 1.8, 0.3)]
	var rel: Transform3D = xf.affine_inverse() * s.global_transform
	var lo: Vector3 = rel * loc[0]
	var hi := lo
	for p in loc:
		var l: Vector3 = rel * p
		lo = Vector3(minf(lo.x, l.x), minf(lo.y, l.y), minf(lo.z, l.z))
		hi = Vector3(maxf(hi.x, l.x), maxf(hi.y, l.y), maxf(hi.z, l.z))
	lo -= Vector3(0.16, 0.1, 0.16)
	hi += Vector3(0.16, 0.26, 0.16)   # Head bone sits at the neck; leave room for the helmet
	return [lo, hi]


# A casualty: very faint box round the body and a faint red X across its
# top, fading out over casualty_s. No skeleton.
func _casualty(body, at: Vector3, frac: float) -> void:
	var k := 0.35 * (1.0 - 0.75 * frac)
	var xf := Transform3D(Basis(), at)
	var lo := Vector3(-0.3, 0.0, -0.3)
	var hi := Vector3(0.3, 0.5, 0.3)   # no pose: lying body
	if body != null and is_instance_valid(body):
		var rec: Dictionary = _skeleton_of(body)
		if rec.has("loc") and not (rec["loc"] as PackedVector3Array).is_empty():
			var bb := _bounds(body.global_transform, rec)
			lo = bb[0]
			hi = bb[1]
		xf = _shown(body)
	if not _in_view(xf.origin, 2.0):
		return
	var red := _enemy_col
	red.a = minf(1.0, 0.9 * k / 0.35) * 0.55
	_row(Transform3D.IDENTITY, xf, lo, hi, red, F_BOX | F_X, Vector4(k * 0.5, k, 1.0, 0.0), Vector3.ZERO, Vector3.ZERO, Vector3.ZERO, Vector3.ZERO, 0.0, _edge_px * 1.6, _zero)


# Original stale marker: an open square on the ground and a short post,
# fading out as the track ages towards expiry.
func _ghost_square(p: Vector3, frac: float) -> void:
	var col := _enemy_col
	col.a = _enemy_col.a * 0.55 * (1.0 - frac)
	if col.a <= 0.02 or not _in_view(p, 2.0):
		return
	_row(Transform3D.IDENTITY, Transform3D(Basis(), p), Vector3.ZERO, Vector3.ZERO, col, F_GSQ | F_POST, Vector4(0.0, 0.0, 1.0, 0.0), Vector3.ZERO, Vector3.ZERO, Vector3.ZERO, Vector3.ZERO, 0.0, _edge_px, _zero)


# Stale marker (Sensor-limited / Sensor-graded): where he was last seen, not
# a guess at where he is now. Faint L corners of a man-sized box and a short
# post there, fading over the track's own lifetime (longer in cover or in a
# structure, lib/datalink.gd ttl_of). A man last seen moving in the open
# also gets a short line along his last heading (ghost_line_s of travel,
# at most ghost_line_max_m); a man in cover gets none: he is staying put.
func _ghost_marks() -> void:
	var lim: float = link.live_s()
	var a0: float = float(B.get("ghost_a", 0.45))
	var ls: float = float(B.get("ghost_line_s", 1.0))
	var lmax: float = float(B.get("ghost_line_max_m", 4.0))
	for id in link.tracks.keys():
		var tr = link.tracks[id]
		var age: float = link.now - float(tr["t"])
		if age <= lim:
			continue
		var ttl: float = link.ttl_of(tr)
		var frac := clampf((age - lim) / maxf(0.1, ttl - lim), 0.0, 1.0)
		var col := _enemy_col
		col.a = _enemy_col.a * a0 * (1.0 - frac)
		if col.a <= 0.02:
			continue
		var seen: Vector3 = tr["pos"]
		if not _in_view(seen, 2.5):
			continue
		var flags := F_BOX | F_BOXTINT | F_POST
		var la := Vector3.ZERO
		var lb := Vector3.ZERO
		var v: Vector3 = tr["vel"]
		var vh := Vector3(v.x, 0.0, v.z)
		if str(tr.get("hold", "open")) == "open" and vh.length() > 0.6:
			flags |= F_LINE
			la = seen + Vector3(0.0, 0.06, 0.0)
			lb = la + vh.normalized() * minf(vh.length() * ls, lmax)
		_row(Transform3D.IDENTITY, Transform3D(Basis(), seen), Vector3(-0.3, 0.0, -0.3), Vector3(0.3, 1.7, 0.3), col, flags,
			Vector4(0.0, 1.0, 1.0, 0.0), Vector3.ZERO, Vector3.ZERO, la, lb, 0.0, _edge_px, _zero)


# Spot reports from the other squads: the occupied structure's box (L
# corners) and its outline on the ground in the report colour, and enemy
# vehicle bearings as a thin wedge from the man who called it in. Both fade
# over their lifetime.
func _reports() -> void:
	var ttl: float = float(link.B.get("report_ttl_s", 60.0))
	for rp in link.report_list():
		var box: AABB = rp["box"]
		var k := 1.0 - clampf(float(rp["age"]) / maxf(1.0, ttl), 0.0, 1.0)
		var col := _report_col
		col.a *= 0.35 + 0.65 * k
		var c: Vector3 = box.get_center()
		if not _in_view(c, box.size.length() * 0.5 + 2.0):
			continue
		_row(Transform3D.IDENTITY, Transform3D(Basis(), Vector3.ZERO), box.position, box.end, col, F_BOX | F_BOXTINT,
			Vector4(0.0, 0.8, 1.0, 0.0), Vector3.ZERO, Vector3.ZERO, Vector3.ZERO, Vector3.ZERO, 0.0, _edge_px, _zero)
		var y := box.position.y + (1.62 if str(rp["kind"]) == "t" else 0.08)
		var p0 := Vector3(box.position.x, y, box.position.z)
		var p1 := Vector3(box.end.x, y, box.position.z)
		var p2 := Vector3(box.end.x, y, box.end.z)
		var p3 := Vector3(box.position.x, y, box.end.z)
		var gc := col
		gc.a *= 0.45
		_line(p0, p1, gc, _edge_px)
		_line(p1, p2, gc, _edge_px)
		_line(p2, p3, gc, _edge_px)
		_line(p3, p0, gc, _edge_px)
	var vttl: float = float(link.B.get("veh_report_ttl_s", 20.0))
	var wedge := deg_to_rad(float(B.get("veh_wedge_deg", 10.0)))
	var reach: float = float(B.get("veh_wedge_len_m", 120.0))
	for vb in link.vehicle_bearings():
		var k := 1.0 - clampf(float(vb["age"]) / maxf(1.0, vttl), 0.0, 1.0)
		var col := _report_col
		col.a *= 0.3 + 0.7 * k
		var from: Vector3 = vb["from"] + Vector3(0.0, 0.4, 0.0)
		var dir: Vector3 = vb["dir"]
		if not _in_view(from + dir * reach * 0.5, reach * 0.5):
			continue
		var l := dir.rotated(Vector3.UP, wedge) * reach
		var r := dir.rotated(Vector3.UP, -wedge) * reach
		_line(from, from + l, col, _edge_px)
		_line(from, from + r, col, _edge_px)
		var mc := col
		mc.a *= 0.4
		_line(from + dir * 6.0, from + dir * reach, mc, _edge_px)


func _line(a: Vector3, b: Vector3, col: Color, px: float) -> void:
	_row(Transform3D.IDENTITY, Transform3D.IDENTITY, Vector3.ZERO, Vector3.ZERO, col, F_LINE, Vector4(0.0, 0.0, 1.0, 0.0), Vector3.ZERO, Vector3.ZERO, a, b, 0.0, px, _zero)


# Eagle Eye vehicle: a box round the hull (orange while a strike drone is
# homing on it), faint when the track is not live. Sized from the hull's
# own meshes the first time it is seen.
func _vehicle(v, live: bool, homing: bool) -> void:
	if v == null or not is_instance_valid(v) or not (v is Node3D):
		return
	var col := _flank_col if homing else _enemy_col
	var a: float = 1.0 if live else 0.4
	var xf: Transform3D = _shown(v).orthonormalized()
	var box := _vehicle_box(v)
	var lo: Vector3 = box[0]
	var hi: Vector3 = box[1]
	var h = v.get("heli")
	if typeof(h) == TYPE_OBJECT and h != null and v.has_method("air_centre"):
		var c = v.air_centre()
		if typeof(c) == TYPE_VECTOR3:
			xf = Transform3D(xf.basis, c)
			lo = Vector3(-2.5, -1.6, -6.0)
			hi = Vector3(2.5, 1.6, 6.0)
	if not _in_view(xf.origin, 8.0):
		return
	_row(Transform3D.IDENTITY, xf, lo, hi, col, F_BOX | F_BOXTINT, Vector4(0.08 * a, a, 1.0, 0.0), Vector3.ZERO, Vector3.ZERO, Vector3.ZERO, Vector3.ZERO, 0.0, _edge_px, _zero)


func _vehicle_box(v) -> Array:
	var id: int = v.get_instance_id()
	if _vbox.has(id):
		return _vbox[id]
	var out := [Vector3(-1.9, 0.0, -3.4), Vector3(1.9, 2.8, 3.4)]
	var inv: Transform3D = v.global_transform.orthonormalized().affine_inverse()
	var have := false
	var ab := AABB()
	for m in v.find_children("*", "MeshInstance3D", true, false):
		if not (m is MeshInstance3D) or not m.is_visible_in_tree() or m.mesh == null:
			continue
		var local: AABB = (inv * m.global_transform) * m.get_aabb()
		if have:
			ab = ab.merge(local)
		else:
			ab = local
			have = true
	if have:
		var sz := ab.size
		# sanity: a hull is 2..16 m long; anything else is a stray mesh
		if sz.x > 1.0 and sz.x < 8.0 and sz.z > 2.0 and sz.z < 16.0 and sz.y > 0.8 and sz.y < 8.0:
			out = [ab.position - Vector3(0.15, 0.0, 0.15), ab.end + Vector3(0.15, 0.15, 0.15)]
	if _vbox.size() > 200:
		_vbox.clear()
	_vbox[id] = out
	return out


# ---------------------------------------------------------------------------
# Skeletons

func _skeleton_of(body) -> Dictionary:
	if _skel.size() > 400:
		_prune()
	var id: int = body.get_instance_id()
	var live = body.get("_skel")   # the game's active skeleton for this soldier
	if typeof(live) != TYPE_OBJECT or not is_instance_valid(live) or not (live is Skeleton3D):
		live = null
	var sk = _skel.get(id)
	if sk != null:
		if not sk.has("s"):
			if live == null:
				return sk
		elif is_instance_valid(sk["s"]) and (live == null or is_same(live, sk["s"])):
			return sk
		_forget(id)
	var s = live
	if s == null:
		s = body.find_child("GeneralSkeleton", true, false)
		if s != null and not (s is Skeleton3D):
			s = null
	if s == null:
		var found = body.find_children("*", "Skeleton3D", true, false)
		s = found[0] if found.size() > 0 else null
	var rec := {"b": body, "vis": true, "lod": false, "next": 0, "bt": 0, "lo_set": false,
		"lo_s": Vector3(-0.3, 0.0, -0.3), "hi_s": Vector3(0.3, 1.8, 0.3),
		"lo_r": Vector3(-0.3, 0.0, -0.3), "hi_r": Vector3(0.3, 1.8, 0.3),
		"ok": false, "seed": float(id % 997), "locf": _zero}
	if s != null:
		var nb: int = s.get_bone_count()
		var par := PackedInt32Array()
		par.resize(nb)
		for i in nb:
			par[i] = s.get_bone_parent(i)
		rec["s"] = s
		if not _bones_set and nb <= BMAX:
			_set_bones(s, par)
		rec["ok"] = _bones_set and par == _ref_par
		var loc := PackedVector3Array()
		loc.resize(nb)
		for i in nb:
			loc[i] = s.get_bone_global_pose(i).origin   # pre-modifier, until the first signal
		rec["loc"] = loc
		if nb <= BMAX:
			rec["locf"] = _pack(loc)
		if s.has_signal("skeleton_updated"):
			var cb := _on_skeleton_updated.bind(id)
			s.skeleton_updated.connect(cb)
			rec["cb"] = cb
	_skel[id] = rec
	return rec


# The first skeleton fixes the bone layout every other one must match
# (the game's SkeletonProfileHumanoid, 22 bones).
func _set_bones(s, par: PackedInt32Array) -> void:
	_ref_par = par
	_bones_set = true
	var p := PackedInt32Array()
	p.resize(BMAX)
	p.fill(-1)
	for i in par.size():
		p[i] = par[i]
	var idx := []
	for nm in KP_BONES:
		idx.append(s.find_bone(nm))
	var ka := PackedInt32Array()
	var kb := PackedInt32Array()
	var kt := PackedInt32Array()
	for l in KP_LINKS:
		var a: int = idx[l[0]]
		var b: int = idx[l[1]]
		ka.append(a if b >= 0 else -1)
		kb.append(b)
		kt.append(l[2])
	_mat.set_shader_parameter("bone_n", par.size())
	_mat.set_shader_parameter("bone_par", p)
	_mat.set_shader_parameter("head_bone", s.find_bone("Head"))
	_mat.set_shader_parameter("kp_a", ka)
	_mat.set_shader_parameter("kp_b", kb)
	_mat.set_shader_parameter("kp_torso", kt)


func _pack(loc: PackedVector3Array) -> PackedFloat32Array:
	var f := loc.to_byte_array().to_float32_array()
	if f.size() != loc.size() * 3:   # double-precision build: copy by hand
		f = PackedFloat32Array()
		for p in loc:
			f.append(p.x)
			f.append(p.y)
			f.append(p.z)
	f.resize(BMAX * 3)
	return f


# Final pose (after the game's pose modifier), in skeleton space. Skipped
# while the unit is off screen; 5 Hz while it is too small for a skeleton.
func _on_skeleton_updated(id: int) -> void:
	var rec = _skel.get(id)
	if rec == null:
		return
	rec["cbn"] = int(rec.get("cbn", 0)) + 1   # frame-log probe
	rec["cbf"] = Engine.get_process_frames()
	if not rec.has("s") or not rec["vis"]:
		return
	if rec["lod"]:
		var ms := Time.get_ticks_msec()
		if ms < int(rec["next"]):
			return
		rec["next"] = ms + 200
	var s = rec["s"]
	if not is_instance_valid(s):
		return
	var nb: int = s.get_bone_count()
	var loc: PackedVector3Array = rec["loc"]
	if loc.size() != nb:
		loc.resize(nb)
	for i in nb:
		loc[i] = s.get_bone_global_pose(i).origin
	rec["loc"] = loc
	if nb <= BMAX:
		rec["locf"] = _pack(loc)


func _forget(id: int) -> void:
	var rec = _skel.get(id)
	if rec == null:
		return
	if rec.has("cb") and rec.has("s") and is_instance_valid(rec["s"]):
		var s = rec["s"]
		if s.skeleton_updated.is_connected(rec["cb"]):
			s.skeleton_updated.disconnect(rec["cb"])
	_skel.erase(id)


func _prune() -> void:
	for id in _skel.keys():
		if not is_instance_valid(_skel[id]["b"]):
			_forget(id)


func _col(v, fallback: Color) -> Color:
	if typeof(v) == TYPE_ARRAY and v.size() >= 3:
		return Color(float(v[0]), float(v[1]), float(v[2]), float(v[3]) if v.size() > 3 else 1.0)
	return fallback


# The template: N_PRIM primitives of 4 corners. VERTEX = (end 0/1, side -1/1,
# primitive id); the shader places every corner itself.
func _template() -> ArrayMesh:
	var v := PackedVector3Array()
	var idx := PackedInt32Array()
	for p in N_PRIM:
		var b := v.size()
		var z := float(p)
		v.append(Vector3(0.0, -1.0, z))
		v.append(Vector3(0.0, 1.0, z))
		v.append(Vector3(1.0, 1.0, z))
		v.append(Vector3(1.0, -1.0, z))
		idx.append_array(PackedInt32Array([b, b + 1, b + 2, b, b + 2, b + 3]))
	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = v
	arr[Mesh.ARRAY_INDEX] = idx
	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	return m


# ---------------------------------------------------------------------------
# Row layout (vec3 slots): 0-3 skeleton basis x,y,z + origin; 4-7 box basis +
# origin; 8 box lo; 9 box hi; 10 colour rgb; 11 (alpha, flags, fill_k);
# 12 (-, -, seed); 13 velocity; 14 line a; 15 line b;
# 16 (edge_k, ring radius, limb_k); 17 (dead-reckoning s, line px, dash 0..1);
# 18 (pose blend: 1 = latest only, movement line alpha, -); 19-42 bone positions in skeleton space;
# 43-66 the previous network sample's bones (held tracks only).
# Primitive ids (template order = draw order, fills first): 0-5 box faces,
# 6 camera panel, 7 ghost ring, 8-19 box edges, 20-43 L corners, 44-45 X,
# 46-49 ghost square, 50 post, 51 velocity leader, 52 line, 53-76 bones,
# 77-90 keypoint links, 91-94 head diamond, 95 head ring.
const SHADER := """
shader_type spatial;
render_mode unshaded, blend_mix, depth_test_disabled, depth_draw_never, cull_disabled, skip_vertex_transform, fog_disabled, shadows_disabled;

uniform sampler2D data : filter_nearest, repeat_disable;
uniform int bone_n = 0;
uniform int bone_par[24];
uniform int head_bone = -1;
uniform int kp_a[14];
uniform int kp_b[14];
uniform int kp_torso[14];
uniform int box_style = 1;
uniform vec4 edge_col = vec4(0.72, 0.72, 0.72, 0.85);
uniform vec4 fill_col = vec4(0.72, 0.72, 0.72, 0.14);
uniform float limb_px = 1.3;
uniform float edge_px = 1.4;
uniform float line_px = 1.4;
uniform float corner_frac = 0.25;
uniform float glow_px = 2.5;
uniform float glow_a = 0.22;
uniform float dash_px = 5.0;
uniform float lead_s = 0.6;
uniform float lead_max = 3.0;
uniform int soft = 1;

const int F_SKEL = 1;
const int F_KP = 2;
const int F_TORSO = 4;
const int F_HDIA = 8;
const int F_HRING = 16;
const int F_BOX = 32;
const int F_BOXTINT = 64;
const int F_X = 128;
const int F_GSQ = 256;
const int F_GRING = 512;
const int F_POST = 1024;
const int F_LEAD = 2048;
const int F_LINE = 4096;
const int F_DASH = 8192;

const int P_PANEL = 6;
const int P_GRING = 7;
const int P_EDGE = 8;
const int P_CORNER = 20;
const int P_X = 44;
const int P_GSQ = 46;
const int P_POST = 50;
const int P_LEAD = 51;
const int P_LINE = 52;
const int P_BONE = 53;
const int P_KP = 77;
const int P_HDIA = 91;
const int P_HRING = 95;

const int S_ROUND = 1;
const int S_RING = 2;
const int S_GLOW = 4;
const int S_DASH = 8;
const int S_PANEL = 16;
const int S_QUAD = 32;
const int S_QRING = 64;

varying vec4 v_a;
varying flat vec4 v_col;
varying flat vec4 v_col2;
varying flat vec4 v_p;

vec3 tx(int r, int i) {
	int x = i * 3;
	return vec3(texelFetch(data, ivec2(x, r), 0).r, texelFetch(data, ivec2(x + 1, r), 0).r, texelFetch(data, ivec2(x + 2, r), 0).r);
}

vec3 corner(mat3 bb, vec3 bo, vec3 lo, vec3 hi, int i) {
	vec3 l = vec3(((i & 1) != 0) ? hi.x : lo.x, ((i & 2) != 0) ? hi.y : lo.y, ((i & 4) != 0) ? hi.z : lo.z);
	return bb * l + bo;
}

// Bone i in the world: pose blended from the previous network sample (bl < 1
// only on held tracks).
vec3 bone(int r, mat3 sb, vec3 so, int i, float bl) {
	vec3 lp = tx(r, 19 + i);
	if (bl < 0.999) { lp = mix(tx(r, 43 + i), lp, bl); }
	return sb * lp + so;
}

void vertex() {
	int r = int(INSTANCE_CUSTOM.x + 0.5);
	int prim = int(VERTEX.z + 0.5);
	float t = VERTEX.x;
	float sd = VERTEX.y;

	vec3 f11 = tx(r, 11);
	int fl = int(f11.y + 0.5);
	mat3 sb = mat3(tx(r, 0), tx(r, 1), tx(r, 2));
	vec3 so = tx(r, 3);
	mat3 bb = mat3(tx(r, 4), tx(r, 5), tx(r, 6));
	vec3 bo = tx(r, 7);
	vec3 lo = tx(r, 8);
	vec3 hi = tx(r, 9);
	vec4 rc = vec4(tx(r, 10), f11.x);
	float fill_k = f11.z;
	vec3 vel = tx(r, 13);
	vec3 m16 = tx(r, 16);
	vec3 m17 = tx(r, 17);
	vec3 m18 = tx(r, 18);
	float pbl = m18.x;
	vec3 dr = vel * m17.x;
	bo += dr;
	so += dr;

	bool tint = (fl & F_BOXTINT) != 0;
	vec4 ecol = vec4(tint ? rc.rgb : edge_col.rgb, (tint ? rc.a : edge_col.a) * m16.x);
	vec4 fcol = vec4(tint ? rc.rgb : fill_col.rgb, (tint ? 1.0 : fill_col.a) * fill_k);
	vec4 lcol = vec4(rc.rgb, rc.a * m16.z);
	bool box = (fl & F_BOX) != 0;
	bool dash = (fl & F_DASH) != 0;

	bool on = false;
	int kind = 1;
	int st = S_ROUND;
	vec3 A = vec3(0.0);
	vec3 B = vec3(0.0);
	vec3 U = vec3(0.0);
	vec3 V = vec3(0.0);
	float hw = 0.5;
	float ww = 0.0;
	vec4 col = rc;
	vec4 col2 = vec4(0.0);

	if (prim < P_PANEL) {
		if (box && box_style == 0 && fcol.a > 0.0) {
			int ax = prim / 2;
			float side = float(prim - ax * 2);
			vec3 mid = (lo + hi) * 0.5;
			vec3 ext = (hi - lo) * 0.5;
			vec3 cl = mid;
			vec3 ul = vec3(0.0);
			vec3 vl = vec3(0.0);
			if (ax == 0) { cl.x = mix(lo.x, hi.x, side); ul.y = ext.y; vl.z = ext.z; }
			else if (ax == 1) { cl.y = mix(lo.y, hi.y, side); ul.x = ext.x; vl.z = ext.z; }
			else { cl.z = mix(lo.z, hi.z, side); ul.x = ext.x; vl.y = ext.y; }
			A = bb * cl + bo; U = bb * ul; V = bb * vl;
			kind = 2; st = S_QUAD; col = fcol; on = true;
		}
	} else if (prim == P_PANEL) {
		if (box && box_style == 2) {
			vec3 mid = (lo + hi) * 0.5;
			vec3 ext = (hi - lo) * 0.5;
			A = bb * mid + bo;
			U = normalize(INV_VIEW_MATRIX[0].xyz) * max(ext.x, ext.z);
			V = normalize(INV_VIEW_MATRIX[1].xyz) * ext.y;
			kind = 2; st = S_QUAD | S_PANEL | (dash ? S_DASH : 0);
			col = ecol; col2 = fcol; on = true;
		}
	} else if (prim == P_GRING) {
		if ((fl & F_GRING) != 0) {
			A = bo + vec3(0.0, 0.06, 0.0);
			U = vec3(m16.y, 0.0, 0.0);
			V = vec3(0.0, 0.0, m16.y);
			kind = 2; st = S_QUAD | S_QRING;
			col = rc; col2 = vec4(rc.rgb, rc.a * 0.12); on = true;
		}
	} else if (prim < P_CORNER) {
		if (box && box_style == 0) {
			int e = prim - P_EDGE;
			int ax = e / 4;
			int j = e - ax * 4;
			int o1 = (ax + 1) % 3;
			int o2 = (ax + 2) % 3;
			int i0 = ((j & 1) << o1) | (((j >> 1) & 1) << o2);
			A = corner(bb, bo, lo, hi, i0);
			B = corner(bb, bo, lo, hi, i0 | (1 << ax));
			hw = edge_px * 0.5; st = S_ROUND | (dash ? S_DASH : 0); col = ecol; on = true;
		}
	} else if (prim < P_X) {
		if (box && box_style == 1) {
			int k = prim - P_CORNER;
			int c = k / 3;
			int ax = k - c * 3;
			A = corner(bb, bo, lo, hi, c);
			vec3 o = corner(bb, bo, lo, hi, c ^ (1 << ax));
			B = A + (o - A) * corner_frac;
			hw = edge_px * 0.5; col = ecol;
			if (dash) { col.a *= 1.0 - 0.45 * m17.z; }
			on = true;
		}
	} else if (prim < P_GSQ) {
		if ((fl & F_X) != 0) {
			bool first = prim == P_X;
			A = corner(bb, bo, lo, hi, first ? 2 : 3);
			B = corner(bb, bo, lo, hi, first ? 7 : 6);
			hw = m17.y * 0.5; on = true;
		}
	} else if (prim < P_POST) {
		if ((fl & F_GSQ) != 0) {
			int k = prim - P_GSQ;
			float q = 0.45;
			vec3 g = bo + vec3(0.0, 0.05, 0.0);
			vec3 c0 = vec3(-q, 0.0, -q);
			vec3 c1 = vec3(q, 0.0, -q);
			vec3 c2 = vec3(q, 0.0, q);
			vec3 c3 = vec3(-q, 0.0, q);
			if (k == 0) { A = c0; B = c1; }
			else if (k == 1) { A = c1; B = c2; }
			else if (k == 2) { A = c2; B = c3; }
			else { A = c3; B = c0; }
			A += g; B += g;
			hw = m17.y * 0.5; on = true;
		}
	} else if (prim == P_POST) {
		if ((fl & F_POST) != 0) {
			A = bo + vec3(0.0, 0.05, 0.0);
			B = A + vec3(0.0, ((fl & F_GRING) != 0) ? 1.0 : 1.7, 0.0);
			hw = m17.y * 0.5; on = true;
		}
	} else if (prim == P_LEAD) {
		vec2 vh = vel.xz;
		if ((fl & F_LEAD) != 0 && dot(vh, vh) > 0.16) {
			vec2 d = vh * lead_s;
			float dl = length(d);
			if (dl > lead_max) { d *= lead_max / dl; }
			A = bo + vec3(0.0, 0.08, 0.0);
			B = A + vec3(d.x, 0.0, d.y);
			hw = line_px * 0.5; col = vec4(rc.rgb, rc.a * 0.8 * m18.y); on = true;
		}
	} else if (prim == P_LINE) {
		if ((fl & F_LINE) != 0) {
			A = tx(r, 14); B = tx(r, 15);
			hw = m17.y * 0.5;
			if ((fl & F_GRING) != 0) { col.a *= 0.6; }
			on = true;
		}
	} else if (prim < P_KP) {
		int i = prim - P_BONE;
		if ((fl & F_SKEL) != 0 && i < bone_n && bone_par[i] >= 0) {
			A = bone(r, sb, so, bone_par[i], pbl);
			B = bone(r, sb, so, i, pbl);
			hw = limb_px * 0.5; st = S_ROUND | S_GLOW; col = lcol; on = true;
		}
	} else if (prim < P_HDIA) {
		int j = prim - P_KP;
		if ((fl & F_KP) != 0 && kp_a[j] >= 0 && ((fl & F_TORSO) == 0 || kp_torso[j] == 1)) {
			A = bone(r, sb, so, kp_a[j], pbl);
			B = bone(r, sb, so, kp_b[j], pbl);
			hw = limb_px * 0.5; st = S_ROUND | S_GLOW; col = lcol; on = true;
		}
	} else if (head_bone >= 0 && ((prim < P_HRING && (fl & F_HDIA) != 0) || (prim == P_HRING && (fl & F_HRING) != 0))) {
		vec3 c = bone(r, sb, so, head_bone, pbl) + normalize(bb[1]) * 0.12;
		if (prim == P_HRING) {
			A = c; B = c; ww = 0.28;
			st = S_RING | S_GLOW; col = lcol; on = true;
		} else {
			vec3 to_cam = normalize(INV_VIEW_MATRIX[2].xyz);
			vec3 rt = cross(to_cam, vec3(0.0, 1.0, 0.0));
			if (dot(rt, rt) < 0.0001) { rt = vec3(1.0, 0.0, 0.0); }
			rt = normalize(rt) * 0.11;
			vec3 up = normalize(cross(rt, to_cam)) * 0.11;
			int k = prim - P_HDIA;
			if (k == 0) { A = c + up; B = c + rt; }
			else if (k == 1) { A = c + rt; B = c - up; }
			else if (k == 2) { A = c - up; B = c - rt; }
			else { A = c - rt; B = c + up; }
			hw = limb_px * 0.5; st = S_ROUND | S_GLOW; col = lcol; on = true;
		}
	}

	if (!on || col.a <= 0.002) {
		POSITION = vec4(2.0, 2.0, 2.0, 1.0);
		v_a = vec4(0.0, 0.0, 0.0, 1.0);
		v_col = vec4(0.0);
		v_col2 = vec4(0.0);
		v_p = vec4(0.0);
	} else if (kind == 2) {
		vec3 P = A + U * sd + V * (t * 2.0 - 1.0);
		POSITION = PROJECTION_MATRIX * (VIEW_MATRIX * vec4(P, 1.0));
		v_a = vec4(sd, t * 2.0 - 1.0, 0.0, 1.0);
		v_col = col;
		v_col2 = col2;
		v_p = vec4(0.0, float(st), m17.z, 0.0);
	} else {
		vec4 ca = PROJECTION_MATRIX * (VIEW_MATRIX * vec4(A, 1.0));
		vec4 cb = PROJECTION_MATRIX * (VIEW_MATRIX * vec4(B, 1.0));
		float ne = 0.02;
		bool gone = ca.w < ne && cb.w < ne;
		if (!gone && ca.w < ne) { ca = mix(ca, cb, (ne - ca.w) / (cb.w - ca.w)); }
		if (!gone && cb.w < ne) { cb = mix(cb, ca, (ne - cb.w) / (ca.w - cb.w)); }
		vec2 hv = VIEWPORT_SIZE * 0.5;
		vec2 sa = ca.xy / ca.w * hv;
		vec2 sbp = cb.xy / cb.w * hv;
		vec2 d = sbp - sa;
		float len = length(d);
		vec2 dir = len > 0.0001 ? d / len : vec2(1.0, 0.0);
		vec2 nrm = vec2(-dir.y, dir.x);
		float kpx = PROJECTION_MATRIX[1][1] * hv.y;
		float hwa = ww > 0.0 ? ww * 0.5 * kpx / ca.w : hw;
		float hwb = ww > 0.0 ? ww * 0.5 * kpx / cb.w : hw;
		bool endb = t > 0.5;
		vec4 c = endb ? cb : ca;
		float h = endb ? hwb : hwa;
		float m = h + 1.0 + (((st & S_GLOW) != 0) ? glow_px : 0.0);
		float ext = ((st & (S_ROUND | S_RING)) != 0) ? m : 1.0;
		vec2 off = nrm * sd * m + dir * (endb ? ext : -ext);
		c.xy += off / hv * c.w;
		POSITION = gone ? vec4(2.0, 2.0, 2.0, 1.0) : c;
		float along = endb ? len + ext : -ext;
		v_a = vec4(along * c.w, sd * m * c.w, h * c.w, c.w);
		v_col = col;
		v_col2 = col2;
		v_p = vec4(len, float(st), m17.z, 0.0);
	}
}

void fragment() {
	int st = int(v_p.y + 0.5);
	vec3 rgb = v_col.rgb;
	float a = 0.0;
	if ((st & S_QUAD) != 0) {
		vec2 q = v_a.xy;
		if ((st & S_QRING) != 0) {
			float d = length(q);
			float fw = max(fwidth(d), 0.00001);
			float px = (1.0 - d) / fw;
			float rim = clamp(line_px * 0.5 + 0.5 - abs(px - line_px * 0.5), 0.0, 1.0);
			float inside = clamp(px + 0.5, 0.0, 1.0);
			a = max(v_col.a * rim, v_col2.a * inside);
		} else if ((st & S_PANEL) != 0) {
			float ex = (1.0 - abs(q.x)) / max(fwidth(q.x), 0.00001);
			float ey = (1.0 - abs(q.y)) / max(fwidth(q.y), 0.00001);
			float dd = min(ex, ey);
			float border = clamp(edge_px + 0.5 - dd, 0.0, 1.0);
			if ((st & S_DASH) != 0) {
				float pos = ex < ey ? q.y / max(fwidth(q.y), 0.00001) : q.x / max(fwidth(q.x), 0.00001);
				if (mod(pos, dash_px * 2.0) > dash_px) { border *= 1.0 - v_p.z; }
			}
			float inside = clamp(dd + 0.5, 0.0, 1.0);
			rgb = mix(v_col2.rgb, v_col.rgb, border);
			a = max(v_col2.a, v_col.a * border) * inside;
		} else {
			a = v_col.a;
		}
	} else {
		vec2 q = v_a.xy / v_a.w;
		float h = v_a.z / v_a.w;
		float len = v_p.x;
		float dx = q.x < 0.0 ? -q.x : max(q.x - len, 0.0);
		float dist = ((st & (S_ROUND | S_RING)) != 0) ? length(vec2(dx, q.y)) : max(abs(q.y), dx > 0.0 ? h + dx : 0.0);
		float core;
		float edge;
		if ((st & S_RING) != 0) {
			float rr = abs(dist - (h - limb_px * 0.5));
			core = clamp(limb_px * 0.5 + 0.5 - rr, 0.0, 1.0);
			edge = rr - limb_px * 0.5;
		} else {
			core = clamp(h + 0.5 - dist, 0.0, 1.0);
			edge = dist - h;
		}
		if ((st & S_DASH) != 0 && mod(q.x, dash_px * 2.0) > dash_px) { core *= 1.0 - v_p.z; }
		float halo = 0.0;
		if ((st & S_GLOW) != 0) { halo = glow_a * (1.0 - smoothstep(0.0, glow_px, edge)); }
		if (soft == 0) { core = core > 0.5 ? 1.0 : 0.0; halo = 0.0; }
		a = v_col.a * (core + (1.0 - core) * halo);
	}
	if (a < 0.004) { discard; }
	ALBEDO = rgb;
	ALPHA = a;
}
"""
