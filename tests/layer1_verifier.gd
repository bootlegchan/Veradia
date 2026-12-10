class_name Layer1Verifier
extends RefCounted
## Pure RefCounted verification suite for Layer 1 microkernel primitives:
## SettingsRegistry and SeededRandom / MasterSeedRecord / PRNGDesyncWatchdog.


class VerificationReport extends RefCounted:
	var passed: bool = false
	var total_checks: int = 0
	var passed_checks: int = 0
	var failures: Array[String] = []
	var logs: Array[String] = []

	func get_failed_count() -> int:
		return failures.size()


var _failures: Array[String] = []
var _logs: Array[String] = []
var _total_checks: int = 0
var _passed_checks: int = 0


class _MockStreamContext extends RefCounted:
	var domain_streams: Dictionary = {}


func run_all() -> VerificationReport:
	_failures.clear()
	_logs.clear()
	_total_checks = 0
	_passed_checks = 0

	_run_check("1. SettingsRegistry Loads All 58 Manifests", _test_settings_registry_loads_all_58_manifests)
	_run_check("2. SettingsRegistry Recursive Hydration (3-Level)", _test_settings_registry_recursive_hydration)
	_run_check("3. SeededRandom Entropy & Full 64-Bit SplitMix64", _test_prng_entropy_and_64bit_splitmix)
	_run_check("4. Deterministic Stream Parity & SHA-256 Sub-Streams", _test_prng_deterministic_stream_parity_and_substreams)
	_run_check("5. 64-Bit JSON Serialization Round-Trip", _test_prng_json_64bit_round_trip)
	_run_check("6. PRNGDesyncWatchdog Baseline & Divergence Detection", _test_prng_desync_watchdog)

	var report: VerificationReport = VerificationReport.new()
	report.passed = _failures.is_empty()
	report.total_checks = _total_checks
	report.passed_checks = _passed_checks
	report.failures = _failures.duplicate()
	report.logs = _logs.duplicate()
	return report


func _run_check(label: String, fn: Callable) -> void:
	_total_checks += 1
	var failures_before: int = _failures.size()
	fn.call()
	var added_failures: int = _failures.size() - failures_before
	if added_failures == 0:
		_passed_checks += 1
		_logs.append("[PASS] %s" % label)
	else:
		_logs.append("[FAIL] %s (%d assertion failure(s))" % [label, added_failures])


func _assert_true(cond: bool, message: String) -> void:
	if not cond:
		_failures.append(message)


func _assert_eq(actual: Variant, expected: Variant, message: String) -> void:
	if actual != expected:
		_failures.append("%s (expected=%s, actual=%s)" % [message, str(expected), str(actual)])


func _assert_near(actual: float, expected: float, eps: float, message: String) -> void:
	if absf(actual - expected) > eps:
		_failures.append("%s (expected=%f, actual=%f)" % [message, expected, actual])


func _test_settings_registry_loads_all_58_manifests() -> void:
	SettingsRegistry.reset_instance()
	var reg: SettingsRegistry = SettingsRegistry.get_instance()
	_assert_true(reg != null, "SettingsRegistry.get_instance() returned null")
	_assert_true(SettingsRegistry.get_instance() == reg, "SettingsRegistry singleton mismatch")

	var dir: DirAccess = DirAccess.open("res://data/settings")
	_assert_true(dir != null, "Failed to open res://data/settings")
	if dir == null:
		return

	var expected_names: Array[String] = []
	dir.list_dir_begin()
	var fname: String = dir.get_next()
	while not fname.is_empty():
		if not dir.current_is_dir() and fname.ends_with(".json") and not fname.begins_with("."):
			expected_names.append(fname.get_basename())
		fname = dir.get_next()
	dir.list_dir_end()
	expected_names.sort()

	_assert_eq(expected_names.size(), 58, "Expected 58 settings JSON files in res://data/settings")

	var loaded_names: Array[String] = reg.get_manifest_names()
	_assert_eq(loaded_names.size(), 58, "SettingsRegistry should load all 58 manifests")
	_assert_eq(loaded_names, expected_names, "SettingsRegistry manifest names should match sorted disk filenames")

	for manifest_name: String in expected_names:
		_assert_true(reg.has_setting(manifest_name), "has_setting failed for %s" % manifest_name)
		var cfg: Dictionary = reg.get_setting(manifest_name)
		_assert_true(not cfg.is_empty(), "Loaded manifest '%s' is empty" % manifest_name)

	var orig_sim: Dictionary = reg.get_setting_copy("simulation_config")
	var modified_sim: Dictionary = orig_sim.duplicate(true)
	var sim_section: Dictionary = modified_sim["simulation"] as Dictionary
	sim_section["ticks_per_minute"] = 60
	reg.set_override("simulation_config", modified_sim)
	var overridden_section: Dictionary = reg.get_setting("simulation_config")["simulation"] as Dictionary
	_assert_eq(int(overridden_section["ticks_per_minute"]), 60, "set_override should update cached manifest")

	var reloaded_sim: Dictionary = reg.reload("simulation_config")
	var reloaded_section: Dictionary = reloaded_sim["simulation"] as Dictionary
	_assert_eq(
		int(reloaded_section["ticks_per_minute"]),
		int((orig_sim["simulation"] as Dictionary)["ticks_per_minute"]),
		"reload() should restore disk manifest"
	)

	var missing_cfg: Dictionary = reg.get_setting("nonexistent_manifest_xyz")
	_assert_true(missing_cfg.is_empty(), "Missing manifest should return empty Dictionary")
	_logs.append("       Verified %d settings manifests in deterministic sorted order." % loaded_names.size())


func _test_settings_registry_recursive_hydration() -> void:
	var reg: SettingsRegistry = SettingsRegistry.get_instance()
	var partial_npc: Dictionary = {
		"npc_id": "test_incomplete_npc",
		"name": "Test Citizen",
		"needs": {
			"hunger": 12.5,
		},
		"social_profile": {
			"moral_values": {
				"loyalty": 0.91,
			},
		},
	}

	var res: SettingsRegistry.HydrationResult = reg.hydrate_npc_dict(partial_npc)
	_assert_true(res != null, "HydrationResult should not be null")

	var needs: Dictionary = res.hydrated.get("needs", {}) as Dictionary
	_assert_near(float(needs.get("hunger", -1.0)), 12.5, 0.0001, "Existing 2-level field hunger should be preserved")
	_assert_true(needs.has("energy") and needs.has("social"), "Missing 2-level needs fields should be hydrated")

	var social_profile: Dictionary = res.hydrated.get("social_profile", {}) as Dictionary
	var moral_values: Dictionary = social_profile.get("moral_values", {}) as Dictionary
	var reputation_facets: Dictionary = social_profile.get("reputation_facets", {}) as Dictionary
	_assert_near(float(moral_values.get("loyalty", -1.0)), 0.91, 0.0001, "Existing 3-level loyalty should be preserved")
	_assert_true(moral_values.has("honor"), "3-level social_profile.moral_values.honor should be hydrated")
	_assert_true(moral_values.has("ambition"), "3-level social_profile.moral_values.ambition should be hydrated")
	_assert_true(reputation_facets.has("trustworthiness"), "3-level reputation_facets.trustworthiness should be hydrated")
	_assert_true(reputation_facets.has("temperament"), "3-level reputation_facets.temperament should be hydrated")

	_assert_true(res.missing_fields.has("needs.energy"), "missing_fields should record 2-level dotted path")
	_assert_true(res.missing_fields.has("social_profile.moral_values.honor"), "missing_fields should record 3-level dotted path")
	_assert_true(res.missing_fields.has("social_profile.reputation_facets"), "missing_fields should record missing nested dict path")

	var count_before: int = res.missing_fields.size()
	var res2: SettingsRegistry.HydrationResult = reg.hydrate_npc_dict(res.hydrated)
	_assert_eq(res2.missing_fields.size(), count_before, "Re-hydration must not duplicate missing_template_fields")
	_logs.append("       Hydrated %d missing schema paths cleanly (including 3-level nested keys)." % count_before)


func _test_prng_entropy_and_64bit_splitmix() -> void:
	var rec1: MasterSeedRecord = SeededRandom.generate_master_seed_record()
	var rec2: MasterSeedRecord = SeededRandom.generate_master_seed_record()
	_assert_true(rec1.is_entropy_derived, "MasterSeedRecord should mark entropy derivation")
	_assert_eq(rec1.sha256_hex.length(), 64, "MasterSeedRecord sha256_hex must be 64 hex chars")
	_assert_true(not rec1.iso_timestamp.is_empty(), "MasterSeedRecord iso_timestamp must be populated")
	_assert_true(rec1.nanoseconds > 0, "MasterSeedRecord nanoseconds must be positive")
	_assert_true(rec1.master_seed != rec2.master_seed, "Successive entropy master seeds must differ")

	var saw_negative_bit63: bool = false
	for i: int in range(1, 32):
		var scrambled: int = SeededRandom.splitmix64_scramble(i)
		if scrambled < 0:
			saw_negative_bit63 = true
			break
	_assert_true(saw_negative_bit63, "splitmix64_scramble must preserve all 64 bits including bit 63")

	var det_a: SeededRandom = SeededRandom.new(123456789)
	var det_b: SeededRandom = SeededRandom.new(123456789)
	_assert_eq(det_a.seed_record.is_entropy_derived, false, "Explicit seed record should not claim entropy derivation")
	_assert_eq(det_a.to_dict(), det_b.to_dict(), "Identical explicit seeds must produce identical to_dict() metadata")
	_logs.append("       Generated sample MasterSeedRecord: seed=%d sha256=%s..." % [rec1.master_seed, rec1.sha256_hex.left(16)])


func _test_prng_deterministic_stream_parity_and_substreams() -> void:
	var test_seed: int = 98765432109876543
	var rng_a: SeededRandom = SeededRandom.new(test_seed)
	var rng_b: SeededRandom = SeededRandom.new(test_seed)

	for i: int in range(25):
		var ra: float = rng_a.random()
		var rb: float = rng_b.random()
		_assert_eq(ra, rb, "random() parity failed at draw %d" % i)
		_assert_true(ra >= 0.0 and ra < 1.0, "random() out of [0, 1) range")

		_assert_eq(rng_a.uniform(-25.0, 75.0), rng_b.uniform(-25.0, 75.0), "uniform() parity failed")

		var ia: int = rng_a.randint(-50, 50)
		var ib: int = rng_b.randint(-50, 50)
		_assert_eq(ia, ib, "randint() parity failed")
		_assert_true(ia >= -50 and ia <= 50, "randint() out of [-50, 50] bounds")

		_assert_eq(rng_a.gauss(100.0, 15.0), rng_b.gauss(100.0, 15.0), "gauss() parity failed")

	_assert_eq(rng_a.draw_count, 100, "draw_count must include random, uniform, randint, and gauss")
	_assert_eq(rng_b.draw_count, 100, "rng_b draw_count mismatch")

	var items: Array = ["bread", "iron", "ale", "linen", "herb", "candle"]
	var items_orig: Array = items.duplicate()
	_assert_eq(rng_a.choice(items), rng_b.choice(items), "choice() parity failed")
	_assert_eq(rng_a.sample(items, 3), rng_b.sample(items, 3), "sample() parity failed")
	_assert_eq(items, items_orig, "sample() must not mutate population array")

	var shuf_a: Array = items.duplicate()
	var shuf_b: Array = items.duplicate()
	rng_a.shuffle(shuf_a)
	rng_b.shuffle(shuf_b)
	_assert_eq(shuf_a, shuf_b, "shuffle() parity failed")

	var sub_a1: SeededRandom = rng_a.get_derived_stream("memetic_choice", "npc_aldous", 0)
	var sub_b1: SeededRandom = rng_b.get_derived_stream("memetic_choice", "npc_aldous", 0)
	var sub_other_entity: SeededRandom = rng_a.get_derived_stream("memetic_choice", "npc_greta", 0)
	var sub_other_domain: SeededRandom = rng_a.get_derived_stream("tax_audit", "npc_aldous", 0)

	_assert_eq(sub_a1.seed, sub_b1.seed, "Derived sub-stream seed parity failed")
	_assert_true(sub_a1.seed != sub_other_entity.seed, "Different entity_id must derive distinct sub-stream seed")
	_assert_true(sub_a1.seed != sub_other_domain.seed, "Different domain must derive distinct sub-stream seed")
	for j: int in range(10):
		_assert_eq(sub_a1.random(), sub_b1.random(), "Derived sub-stream draw parity failed")
	_logs.append("       Verified 100+ parity draws and SHA-256 domain/entity sub-stream isolation.")


func _test_prng_json_64bit_round_trip() -> void:
	var big_seed: int = -4658895280553007687
	var rng: SeededRandom = SeededRandom.new(big_seed, SeededRandom.RandomnessMode.STOCHASTIC, "economy_test")
	for _i: int in range(17):
		rng.random()

	var json_text: String = JSON.stringify(rng.to_dict())
	var parsed: Variant = JSON.parse_string(json_text)
	_assert_true(parsed is Dictionary, "JSON round-trip should produce Dictionary")
	if not (parsed is Dictionary):
		return

	var restored: SeededRandom = SeededRandom.from_dict(parsed as Dictionary)
	_assert_eq(restored.seed, rng.seed, "64-bit seed must survive JSON double precision round-trip")
	_assert_eq(restored.get_state(), rng.get_state(), "64-bit state must survive JSON double precision round-trip")
	_assert_eq(restored.draw_count, rng.draw_count, "draw_count must survive serialization round-trip")
	_assert_eq(restored.mode, rng.mode, "RandomnessMode must survive serialization round-trip")
	_assert_eq(restored.stream_name, rng.stream_name, "stream_name must survive serialization round-trip")

	for k: int in range(20):
		_assert_eq(restored.random(), rng.random(), "Post-deserialization stream diverged at step %d" % k)
	_logs.append("       Verified exact 64-bit seed & state survival across JSON.stringify -> JSON.parse_string.")


func _test_prng_desync_watchdog() -> void:
	PRNGDesyncWatchdog.reset_instance()
	var watchdog: PRNGDesyncWatchdog = PRNGDesyncWatchdog.get_instance()
	var master: SeededRandom = SeededRandom.new(718281828459045)
	var ctx: _MockStreamContext = _MockStreamContext.new()
	ctx.domain_streams["volition:npc_aldous"] = master.get_derived_stream("volition", "npc_aldous")
	ctx.domain_streams["economy:bakery"] = master.get_derived_stream("economy", "bakery")

	(ctx.domain_streams["volition:npc_aldous"] as SeededRandom).random()
	(ctx.domain_streams["volition:npc_aldous"] as SeededRandom).gauss(0.0, 1.0)
	(ctx.domain_streams["economy:bakery"] as SeededRandom).randint(1, 10)

	var report: PRNGDesyncWatchdog.StreamAuditReport = watchdog.audit_stream_draws(ctx)
	_assert_eq(report.total_active_substreams, 2, "Watchdog should count 2 active substreams")
	_assert_eq(report.total_draws, 3, "Watchdog should count 3 total draws")
	_assert_eq(report.desync_detected, false, "Initial audit without baseline should not flag desync")

	watchdog.record_baseline("layer1_baseline", report)
	var matching: PRNGDesyncWatchdog.StreamAuditReport = watchdog.verify_against_baseline("layer1_baseline", ctx)
	_assert_eq(matching.desync_detected, false, "Matching stream draws should pass baseline check")

	(ctx.domain_streams["economy:bakery"] as SeededRandom).random()
	var diverged: PRNGDesyncWatchdog.StreamAuditReport = watchdog.verify_against_baseline("layer1_baseline", ctx)
	_assert_true(diverged.desync_detected, "Watchdog should detect stream draw divergence")
	_assert_true(diverged.mismatched_streams.has("economy:bakery"), "Watchdog should identify mismatched stream")
	_logs.append("       Audited %d substreams (%d draws); baseline desync detection confirmed." % [report.total_active_substreams, report.total_draws])
