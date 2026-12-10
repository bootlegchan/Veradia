class_name MasterSeedRecord
extends RefCounted
## Stores mathematical derivation metadata for a 64-bit Master Seed (ADR-002).

var master_seed: int = 0
var iso_timestamp: String = ""
var nanoseconds: int = 0
var sha256_hex: String = ""
var is_entropy_derived: bool = false


func _init(
	p_master_seed: Variant = null,
	p_iso_timestamp: Variant = null,
	p_nanoseconds: Variant = null,
	p_sha256_hex: Variant = null,
	p_is_entropy_derived: Variant = null
) -> void:
	master_seed = int(p_master_seed) if p_master_seed != null else 0
	iso_timestamp = str(p_iso_timestamp) if p_iso_timestamp != null else ""
	nanoseconds = int(p_nanoseconds) if p_nanoseconds != null else 0
	sha256_hex = str(p_sha256_hex) if p_sha256_hex != null else ""
	is_entropy_derived = bool(p_is_entropy_derived) if p_is_entropy_derived != null else false


func to_dict() -> Dictionary:
	## Serializes the record, including string-encoded 64-bit values to survive JSON double precision loss.
	return {
		"master_seed": master_seed,
		"master_seed_str": str(master_seed),
		"iso_timestamp": iso_timestamp,
		"nanoseconds": nanoseconds,
		"nanoseconds_str": str(nanoseconds),
		"sha256_hex": sha256_hex,
		"is_entropy_derived": is_entropy_derived,
	}


static func from_dict(data: Dictionary) -> MasterSeedRecord:
	## Restores a MasterSeedRecord from a serialized dictionary with exact 64-bit precision.
	var seed_val: int = 0
	if data.has("master_seed_str") and data["master_seed_str"] is String:
		seed_val = (data["master_seed_str"] as String).to_int()
	elif data.has("master_seed") and data["master_seed"] != null:
		seed_val = int(data["master_seed"])

	var nano_val: int = 0
	if data.has("nanoseconds_str") and data["nanoseconds_str"] is String:
		nano_val = (data["nanoseconds_str"] as String).to_int()
	elif data.has("nanoseconds") and data["nanoseconds"] != null:
		nano_val = int(data["nanoseconds"])

	return MasterSeedRecord.new(
		seed_val,
		data.get("iso_timestamp", ""),
		nano_val,
		data.get("sha256_hex", ""),
		data.get("is_entropy_derived", false)
	)
