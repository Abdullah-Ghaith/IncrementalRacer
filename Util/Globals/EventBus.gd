## res://Util/Globals/EventBus.gd
## Central signal hub. Autoloaded first.
## Rule: scenes connect() here. Autoloads emit() here.
## No state lives here — signals only.
extends Node

# ── Car / Drift (kept from prototype) ─────────────────────────────
signal drift_state_changed(drift_state: Enums.DriftState)
signal drift_boost_start()
signal drift_boost_end()


# ── Player ─────────────────────────────────────────────────────────
signal player_damaged(amount: int, source: String)
signal player_destroyed()
signal status_effect_added(effect_id: StringName)
signal status_effect_removed(effect_id: StringName)


# ── Run Lifecycle ─────────────────────────────────────────────────
signal run_started()
signal run_ended(summary: Dictionary)
