class_name PRNGDesyncWatchdog
extends RefCounted
## PRNG Sub-Stream Entropy Profiling & Desync Watchdog (ADR-002).
##
## Audits draw counts and stream keys across domain sub-streams to verify
## thread isolation and bitwise determinism across simulation runs.

static var _instance: PRNGDesyncWatchdog = null
static var _singleton_mutex: Mutex = Mutex.new()

var _baselines: Dictionary = {}
var _baseline_mutex: Mutex = Mutex.new()


class StreamAuditReport extends RefCounted:
	## Typed audit report replacing ad-hoc dictionary return payloads.
	var total_active_substreams: int = 0
	var total_draws: int = 0
	var draw_summary: Dictionary = {}
	var desync_detected: bool = false
	var mismatched_streams: Array[String] = []

	func to_dict() -> Dictionary:
		return {
			"total_active_substreams": total_active_substreams,
			"total_draws": total_draws,
			"draw_summary": draw_summary,
			"desync_detected": desync_detected,
			"mismatched_streams": mismatched_streams,
		}


static func get_instance() -> PRNGDesyncWatchdog:
	## Returns the thread-safe singleton PRNGDesyncWatchdog instance.
	_singleton_mutex.lock()
	if _instance == null:
		_instance = PRNGDesyncWatchdog.new()
	var inst: PRNGDesyncWatchdog = _instance
	_singleton_mutex.unlock()
	return inst


static func reset_instance() -> void:
	## Clears the singleton instance (primarily for isolated test runs).
	_singleton_mutex.lock()
	_instance = null
	_singleton_mutex.unlock()


func audit_stream_draws(context: Object, p_expected_summary: Variant = null) -> StreamAuditReport:
	## Collects deterministic sorted draw counts from `context.domain_streams`
	## and optionally validates them against an expected draw-count baseline.
	var report: StreamAuditReport = StreamAuditReport.new()
	if context == null:
		return report

	var streams_var: Variant = context.get("domain_streams")
	if streams_var is Dictionary:
		var streams: Dictionary = streams_var as Dictionary
		var sorted_keys: Array[String] = []
		for key_var: Variant in streams.keys():
			sorted_keys.append(str(key_var))
		sorted_keys.sort()

		for key: String in sorted_keys:
			var rng_var: Variant = streams[key]
			var count: int = 0
			if rng_var is SeededRandom:
				count = (rng_var as SeededRandom).draw_count
			elif rng_var is Object:
				var dc: Variant = (rng_var as Object).get("draw_count")
				if dc != null:
					count = int(dc)
			report.draw_summary[key] = count
			report.total_draws += count

	report.total_active_substreams = report.draw_summary.size()

	if p_expected_summary is Dictionary:
		var expected: Dictionary = p_expected_summary as Dictionary
		var all_keys_map: Dictionary = {}
		for k_var: Variant in report.draw_summary.keys():
			all_keys_map[str(k_var)] = true
		for k_var: Variant in expected.keys():
			all_keys_map[str(k_var)] = true
		var all_keys: Array[String] = []
		for k_var: Variant in all_keys_map.keys():
			all_keys.append(str(k_var))
		all_keys.sort()

		for key: String in all_keys:
			var actual_count: int = int(report.draw_summary.get(key, -1))
			var expected_count: int = int(expected.get(key, -1))
			if actual_count != expected_count:
				report.desync_detected = true
				report.mismatched_streams.append(key)

	return report


func record_baseline(baseline_id: String, report: StreamAuditReport) -> void:
	## Stores a snapshot of stream draw counts under `baseline_id` for cross-run comparison.
	_baseline_mutex.lock()
	_baselines[baseline_id] = report.draw_summary.duplicate(true)
	_baseline_mutex.unlock()


func verify_against_baseline(baseline_id: String, context: Object) -> StreamAuditReport:
	## Audits `context` against a previously recorded baseline snapshot.
	_baseline_mutex.lock()
	var expected: Variant = _baselines.get(baseline_id, null)
	_baseline_mutex.unlock()
	return audit_stream_draws(context, expected)
