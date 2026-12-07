extends Node
# Starter mod. Proves the loader picks up mods from this repo.
# API reference: vendor/DefiladeSE/docs/MODDER_SDK_GUIDE.md
# Game internals: docs/game-api.md (generated from the F9 API dump)

var api

func _mod_init(a) -> void:
	api = a
	api.log_info("Hello Defilade loaded from the defilade-mods repo")

	api.register_setting("log_spawns", {
		"type": "bool",
		"label": "Log vehicle spawns",
		"default": true,
	})

	api.on("match_started", func(game):
		api.log_info("Match started. Player team: %d" % api.get_player_team())
		api.notify("Hello Defilade is running", "success", 3.0)
	)

	api.on("vehicle_spawned", func(veh):
		if api.get_setting("log_spawns"):
			api.log_info("Vehicle spawned: " + str(veh))
	)

func _mod_unload() -> void:
	pass
