class_name SeededRandom
extends RefCounted
## Bitwise-reproducible and stochastic 64-bit PRNG (ADR-002).
##
## Uses SHA-256 + SplitMix64 for dynamic multi-source entropy master seed
## derivation, SHA-256 + SplitMix64 for isolated domain/entity sub-streams,
## and full 64-bit SplitMix64 state progression for cross-platform determinism.

enum RandomnessMode {
	DETERMINISTIC,
	STOCHASTIC,
}

# Signed 64-bit two's-complement equivalents of canonical unsigned SplitMix64 constants:
# 0xBF58476D1CE4E5B9 -> -0x40A7B892E31B1A47
# 0x94D049BB133111EB -> -0x6B2FB644ECCEEE15
# 0x9E3779B97F4A7C15 -> -0x61C8864680B583EB
const _SPLITMIX_C1: int = -0x40A7B892E31B1A47
const _SPLITMIX_C2: int = -0x6B2FB644ECCEEE15
const _SPLITMIX_GAMMA: int = -0x61C8864680B583EB
const _INT64_MAX: int = 0x7FFFFFFFFFFFFFFF
const _INV_2_POW_53: float = 1.0 / 9007199254740992.0
const _MIN_BOX_MULLER_U: float = 1.0e-15

var stream_name: String = ""
var mode: RandomnessMode = RandomnessMode.DETERMINISTIC
var seed: int = 0
var draw_count: int = 0
var seed_record: MasterSeedRecord = null

var _state: int = 0


func _init(
	p_seed: Variant = null,
	p_mode: Variant = null,
	p_stream_name: Variant = null,
	p_seed_record: MasterSeedRecord = null
) -> void:
	stream_name = str(p_stream_name) if (p_stream_name is String and not (p_stream_name as String).is_empty()) else "default"
	mode = _resolve_mode(p_mode)

	if p_seed_record != null:
		seed_record = p_seed_record
		seed = p_seed_record.master_seed
	elif p_seed == null:
		seed_record = generate_master_seed_record()
		seed = seed_record.master_seed
	else:
		seed = int(p_seed)
		var seed_digest: PackedByteArray = _sha256_digest(str(seed))
		seed_record = MasterSeedRecord.new(seed, "", 0, seed_digest.hex_encode(), false)

	_state = seed


static func _resolve_mode(p_mode: Variant) -> RandomnessMode:
	if p_mode is int:
		var mode_int: int = int(p_mode)
		if mode_int == RandomnessMode.STOCHASTIC:
			return RandomnessMode.STOCHASTIC
		return RandomnessMode.DETERMINISTIC
	if p_mode is String:
		if (p_mode as String).to_upper() == "STOCHASTIC":
			return RandomnessMode.STOCHASTIC
		return RandomnessMode.DETERMINISTIC
	return RandomnessMode.DETERMINISTIC


static func _lshr(x: int, shift: int) -> int:
	## Logical (unsigned) right shift for signed 64-bit GDScript integers.
	if shift <= 0:
		return x
	if shift >= 64:
		return 0
	return (x >> shift) & (_INT64_MAX >> (shift - 1))


static func splitmix64_scramble(x: int) -> int:
	## Mathematical SplitMix64 bit finalizer preserving all 64 bits of entropy.
	var z: int = (x ^ _lshr(x, 30)) * _SPLITMIX_C1
	z = (z ^ _lshr(z, 27)) * _SPLITMIX_C2
	return z ^ _lshr(z, 31)


static func _sha256_digest(text: String) -> PackedByteArray:
	var ctx: HashingContext = HashingContext.new()
	ctx.start(HashingContext.HASH_SHA256)
	ctx.update(text.to_utf8_buffer())
	return ctx.finish()


static func _digest_prefix_to_int64(digest: PackedByteArray) -> int:
	var raw: int = 0
	var count: int = mini(8, digest.size())
	for i: int in range(count):
		raw = (raw << 8) | int(digest[i])
	return raw


static func generate_master_seed_record(p_iso_timestamp: Variant = null) -> MasterSeedRecord:
	## Derives a 64-bit Master Seed from UTC timestamp, microsecond/nanosecond clocks,
	## process ID, and OS hardware CSPRNG bytes via SHA-256 + SplitMix64 scrambling.
	var ticks_usec: int = Time.get_ticks_usec()
	var unix_sec: int = int(Time.get_unix_time_from_system())
	var subsec_usec: int = ticks_usec % 1000000
	var nano_time: int = unix_sec * 1000000000 + subsec_usec * 1000

	var iso_str: String = ""
	if p_iso_timestamp is String and not (p_iso_timestamp as String).is_empty():
		iso_str = p_iso_timestamp as String
	else:
		iso_str = "%s.%06dZ" % [Time.get_datetime_string_from_system(true), subsec_usec]

	var pid: int = OS.get_process_id()
	var crypto: Crypto = Crypto.new()
	var hw_bytes: PackedByteArray = crypto.generate_random_bytes(16)
	var payload_str: String = "%s:%d:%d:%d:%s" % [
		iso_str,
		nano_time,
		ticks_usec,
		pid,
		hw_bytes.hex_encode(),
	]

	var digest: PackedByteArray = _sha256_digest(payload_str)
	var raw_seed: int = _digest_prefix_to_int64(digest)
	var master_seed: int = splitmix64_scramble(raw_seed)
	return MasterSeedRecord.new(master_seed, iso_str, nano_time, digest.hex_encode(), true)


static func generate_master_seed(p_iso_timestamp: Variant = null) -> int:
	## Convenience helper returning the dynamically derived 64-bit Master Seed integer.
	return generate_master_seed_record(p_iso_timestamp).master_seed


static func create_stochastic(p_stream_name: Variant = null) -> SeededRandom:
	## Creates a stochastic SeededRandom backed by fresh multi-source entropy.
	var rec: MasterSeedRecord = generate_master_seed_record()
	return SeededRandom.new(rec.master_seed, RandomnessMode.STOCHASTIC, p_stream_name, rec)


func next_u64() -> int:
	## Advances the SplitMix64 state and returns the next scrambled 64-bit integer.
	_state += _SPLITMIX_GAMMA
	return splitmix64_scramble(_state)


func _next_unit_float() -> float:
	var top53: int = _lshr(next_u64(), 11)
	return float(top53) * _INV_2_POW_53


func random() -> float:
	## Returns a deterministic float in [0.0, 1.0) with 53-bit mantissa precision.
	draw_count += 1
	return _next_unit_float()


func uniform(a: float, b: float) -> float:
	## Returns a float uniformly distributed between a and b.
	draw_count += 1
	return a + (b - a) * _next_unit_float()


func randint(a: int, b: int) -> int:
	## Returns an unbiased integer in the closed interval [a, b].
	if a > b:
		push_error("SeededRandom.randint: lower bound (%d) exceeds upper bound (%d)." % [a, b])
		return a
	draw_count += 1
	if a == b:
		return a
	var span_minus_one: int = b - a
	# Handle ranges smaller than INT64_MAX with 63-bit rejection sampling (zero modulo bias).
	if span_minus_one > 0 and span_minus_one < _INT64_MAX:
		var bound: int = span_minus_one + 1
		var threshold: int = _INT64_MAX - span_minus_one
		while true:
			var r: int = _lshr(next_u64(), 1)
			var rem: int = r % bound
			if r - rem <= threshold:
				return a + rem
	# Fallback for spans >= INT64_MAX via floating-point scaling without int64 overflow.
	return a + int(floor((float(b) - float(a) + 1.0) * _next_unit_float()))


func _randint_internal(a: int, b: int) -> int:
	if a >= b:
		return a
	var span_minus_one: int = b - a
	var bound: int = span_minus_one + 1
	var threshold: int = _INT64_MAX - span_minus_one
	while true:
		var r: int = _lshr(next_u64(), 1)
		var rem: int = r % bound
		if r - rem <= threshold:
			return a + rem
	return a


func choice(seq: Array) -> Variant:
	## Returns a uniformly selected element from a non-empty Array.
	if seq.is_empty():
		push_error("SeededRandom.choice: cannot choose from an empty array.")
		return null
	draw_count += 1
	var idx: int = _randint_internal(0, seq.size() - 1)
	return seq[idx]


func sample(population: Array, k: int) -> Array:
	## Returns k unique elements chosen from population without modifying population.
	var n: int = population.size()
	if k < 0 or k > n:
		push_error("SeededRandom.sample: sample size %d out of range for population size %d." % [k, n])
		return []
	draw_count += 1
	if k == 0:
		return []
	var pool: Array = population.duplicate()
	var result: Array = []
	result.resize(k)
	for i: int in range(k):
		var j: int = _randint_internal(i, n - 1)
		result[i] = pool[j]
		pool[j] = pool[i]
	return result


func shuffle(arr: Array) -> void:
	## Shuffles an Array in-place using Fisher-Yates.
	draw_count += 1
	var n: int = arr.size()
	for i: int in range(n - 1, 0, -1):
		var j: int = _randint_internal(0, i)
		if i != j:
			var tmp: Variant = arr[i]
			arr[i] = arr[j]
			arr[j] = tmp


func gauss(mu: float, sigma: float) -> float:
	## Returns a Gaussian-distributed float via Box-Muller transform and increments draw_count.
	if sigma < 0.0:
		push_error("SeededRandom.gauss: sigma must be non-negative (got %f)." % sigma)
		return mu
	draw_count += 1
	if sigma == 0.0:
		return mu
	var u1: float = maxf(_next_unit_float(), _MIN_BOX_MULLER_U)
	var u2: float = _next_unit_float()
	var z0: float = sqrt(-2.0 * log(u1)) * cos(TAU * u2)
	return mu + sigma * z0


func get_derived_stream(domain: String, p_entity_id: Variant = null, p_sequence: Variant = null) -> SeededRandom:
	## Derives an isolated, deterministic sub-stream via SHA-256 + SplitMix64 (ADR-002).
	var entity_id: String = str(p_entity_id) if p_entity_id != null else ""
	var sequence: int = int(p_sequence) if p_sequence != null else 0
	var key_str: String = "%d:%s:%s:%s:%d" % [seed, stream_name, domain, entity_id, sequence]
	var digest: PackedByteArray = _sha256_digest(key_str)
	var raw_derived: int = _digest_prefix_to_int64(digest)
	var derived_seed: int = splitmix64_scramble(raw_derived)
	var derived_rec: MasterSeedRecord = MasterSeedRecord.new(
		derived_seed,
		"",
		0,
		digest.hex_encode(),
		false
	)
	return SeededRandom.new(derived_seed, mode, "%s_%s" % [domain, entity_id], derived_rec)


func get_state() -> int:
	return _state


func set_state(p_state: int) -> void:
	_state = p_state


func to_dict() -> Dictionary:
	## Serializes the PRNG state with string-encoded 64-bit integers to survive JSON parsing.
	return {
		"stream_name": stream_name,
		"seed": seed,
		"seed_str": str(seed),
		"mode": "STOCHASTIC" if mode == RandomnessMode.STOCHASTIC else "DETERMINISTIC",
		"draw_count": draw_count,
		"state": _state,
		"state_str": str(_state),
		"iso_timestamp": seed_record.iso_timestamp if seed_record != null else "",
		"seed_record": seed_record.to_dict() if seed_record != null else {},
	}


static func from_dict(data: Dictionary) -> SeededRandom:
	## Restores a SeededRandom instance with exact 64-bit seed, state, and draw_count.
	var mode_str: String = str(data.get("mode", "DETERMINISTIC"))
	var parsed_mode: RandomnessMode = _resolve_mode(mode_str)

	var parsed_seed: int = 0
	var has_seed: bool = false
	if data.has("seed_str") and data["seed_str"] is String:
		parsed_seed = (data["seed_str"] as String).to_int()
		has_seed = true
	elif data.has("seed") and data["seed"] != null:
		parsed_seed = int(data["seed"])
		has_seed = true

	var parsed_record: MasterSeedRecord = null
	var rec_data: Variant = data.get("seed_record", null)
	if rec_data is Dictionary and not (rec_data as Dictionary).is_empty():
		parsed_record = MasterSeedRecord.from_dict(rec_data as Dictionary)

	var stream_nm: Variant = data.get("stream_name", null)
	var obj: SeededRandom = SeededRandom.new(
		parsed_seed if has_seed else null,
		parsed_mode,
		stream_nm,
		parsed_record
	)

	if data.has("state_str") and data["state_str"] is String:
		obj._state = (data["state_str"] as String).to_int()
	elif data.has("state") and data["state"] != null:
		obj._state = int(data["state"])

	if data.has("draw_count") and data["draw_count"] != null:
		obj.draw_count = int(data["draw_count"])

	return obj
