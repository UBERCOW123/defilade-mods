extends Node
# Starter mod. Proves the loader picks up mods from this repo.
# API calls used here are the ones shown on the DefiladeSE Nexus page;
# check mods/DefiladeSE/docs/MODDER_SDK_GUIDE.md for exact signatures.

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
	)

	api.on("vehicle_spawned", func(veh):
		if api.get_setting("log_spawns"):
			api.log_info("Vehicle spawned: " + str(veh))
	)

func _mod_unload() -> void:
	pass
