extends Control
## Visual debug wrapper for Layer 1 microkernel verification.
## Delegates all simulation checks and PRNG operations to pure RefCounted classes.

@onready var _status_badge: Label = %StatusBadge
@onready var _reroll_button: Button = %RerollButton
@onready var _rerun_button: Button = %RerunButton
@onready var _seed_record_label: RichTextLabel = %SeedRecordLabel
@onready var _sample_rolls_label: RichTextLabel = %SampleRollsLabel
@onready var _log_output: RichTextLabel = %LogOutput

var _live_rng: SeededRandom = null
var _reroll_count: int = 0


func _ready() -> void:
	_reroll_button.pressed.connect(_on_reroll_pressed)
	_rerun_button.pressed.connect(_on_rerun_pressed)
	_run_verification_checks()
	_reroll_entropy_seed(false)


func _on_reroll_pressed() -> void:
	_reroll_entropy_seed(true)


func _on_rerun_pressed() -> void:
	_append_log("[color=#93c5fd]--- Re-running Layer 1 verification suite ---[/color]")
	_run_verification_checks()


func _run_verification_checks() -> void:
	var verifier: Layer1Verifier = Layer1Verifier.new()
	var report: Layer1Verifier.VerificationReport = verifier.run_all()
	var manifest_count: int = SettingsRegistry.get_instance().get_manifest_names().size()

	if report.passed:
		_status_badge.text = "STATUS: ALL PASSED (%d/%d checks | %d manifests)" % [
			report.passed_checks,
			report.total_checks,
			manifest_count,
		]
		_status_badge.add_theme_color_override("font_color", Color(0.45, 0.95, 0.55))
	else:
		_status_badge.text = "STATUS: FAILED (%d/%d checks | %d failures)" % [
			report.passed_checks,
			report.total_checks,
			report.get_failed_count(),
		]
		_status_badge.add_theme_color_override("font_color", Color(0.98, 0.45, 0.45))

	for line: String in report.logs:
		if line.begins_with("[PASS]"):
			_append_log("[color=#4ade80]%s[/color]" % _escape_bbcode(line))
		elif line.begins_with("[FAIL]"):
			_append_log("[color=#f87171]%s[/color]" % _escape_bbcode(line))
		else:
			_append_log("[color=#cbd5e1]%s[/color]" % _escape_bbcode(line))

	for failure: String in report.failures:
		_append_log("[color=#fca5a5]  [ASSERT FAIL] %s[/color]" % _escape_bbcode(failure))

	if report.passed:
		_append_log("[b][color=#4ade80]ALL LAYER 1 TESTS PASSED[/color][/b]")


func _reroll_entropy_seed(log_reroll: bool) -> void:
	_reroll_count += 1
	_live_rng = SeededRandom.create_stochastic("debug_runner")
	var rec: MasterSeedRecord = _live_rng.seed_record

	var seed_hex: String = _int64_to_hex(rec.master_seed)
	var seed_lines: PackedStringArray = [
		"[b]Master Seed (int64):[/b] [color=#facc15]%d[/color]" % rec.master_seed,
		"[b]Master Seed (hex64):[/b] [color=#38bdf8]0x%s[/color]" % seed_hex,
		"[b]ISO Timestamp (UTC):[/b] %s" % _escape_bbcode(rec.iso_timestamp),
		"[b]Nanoseconds:[/b] %d" % rec.nanoseconds,
		"[b]Entropy Derived:[/b] %s" % str(rec.is_entropy_derived),
		"[b]SHA-256 Digest:[/b]\n[code]%s[/code]" % _escape_bbcode(rec.sha256_hex),
	]
	_seed_record_label.text = "\n".join(seed_lines)

	var float_rolls: PackedStringArray = []
	for _i: int in range(5):
		float_rolls.append("%.6f" % _live_rng.random())
	var uni_val: float = _live_rng.uniform(-10.0, 10.0)
	var int_val: int = _live_rng.randint(1, 100)
	var gauss_val: float = _live_rng.gauss(50.0, 10.0)

	var volition_stream: SeededRandom = _live_rng.get_derived_stream("volition", "npc_aldous", 0)
	var economy_stream: SeededRandom = _live_rng.get_derived_stream("economy", "bakery", 0)

	var roll_lines: PackedStringArray = [
		"[b]random() x5:[/b] %s" % ", ".join(float_rolls),
		"[b]uniform(-10, 10):[/b] %.4f" % uni_val,
		"[b]randint(1, 100):[/b] %d" % int_val,
		"[b]gauss(50, 10):[/b] %.4f" % gauss_val,
		"[b]Master Draw Count:[/b] %d" % _live_rng.draw_count,
		"",
		"[b]Sub-Stream [color=#a78bfa]volition:npc_aldous[/color]:[/b] seed=0x%s | roll=%.6f" % [
			_int64_to_hex(volition_stream.seed),
			volition_stream.random(),
		],
		"[b]Sub-Stream [color=#a78bfa]economy:bakery[/color]:[/b] seed=0x%s | roll=%.6f" % [
			_int64_to_hex(economy_stream.seed),
			economy_stream.random(),
		],
	]
	_sample_rolls_label.text = "\n".join(roll_lines)

	if log_reroll:
		_append_log("[color=#38bdf8][RE-ROLL #%d][/color] MasterSeed=%d (0x%s)" % [
			_reroll_count,
			rec.master_seed,
			seed_hex,
		])


func _append_log(bbcode_line: String) -> void:
	_log_output.append_text(bbcode_line + "\n")


func _int64_to_hex(val: int) -> String:
	var hi: int = (val >> 32) & 0xFFFFFFFF
	var lo: int = val & 0xFFFFFFFF
	return "%08x%08x" % [hi, lo]


func _escape_bbcode(text: String) -> String:
	return text.replace("[", "[lb]").replace("]", "[rb]")
