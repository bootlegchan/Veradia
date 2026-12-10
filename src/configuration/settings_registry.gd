class_name SettingsRegistry
extends RefCounted
## Central Settings Registry and Declarative Configuration Cache.
##
## Provides thread-safe, cached, deterministic access to all
## `res://data/settings/*.json` manifests with zero scene-tree dependencies.
## Note: `get_setting()` is used instead of `get()` to avoid shadowing native
## `Object.get(property: StringName) -> Variant`.

const DEFAULT_SETTINGS_DIR: String = "res://data/settings"

static var _instance: SettingsRegistry = null
static var _singleton_mutex: Mutex = Mutex.new()

var _settings_dir: String = DEFAULT_SETTINGS_DIR
var _cache: Dictionary = {}
var _cache_mutex: Mutex = Mutex.new()


class HydrationResult extends RefCounted:
	## Typed return payload for entity schema hydration.
	var hydrated: Dictionary = {}
	var missing_fields: Array[String] = []

	func _init(p_hydrated: Variant = null, p_missing_fields: Variant = null) -> void:
		hydrated = (p_hydrated as Dictionary) if p_hydrated is Dictionary else {}
		if p_missing_fields is Array:
			for item: Variant in p_missing_fields as Array:
				missing_fields.append(str(item))

	func to_dict() -> Dictionary:
		return {
			"hydrated": hydrated,
			"missing_fields": missing_fields,
		}


static func get_instance() -> SettingsRegistry:
	## Returns the thread-safe singleton SettingsRegistry instance.
	_singleton_mutex.lock()
	if _instance == null:
		_instance = SettingsRegistry.new()
	var inst: SettingsRegistry = _instance
	_singleton_mutex.unlock()
	return inst


static func reset_instance() -> void:
	## Clears the singleton instance (primarily for isolated test runs).
	_singleton_mutex.lock()
	_instance = null
	_singleton_mutex.unlock()


func _init(p_settings_dir: Variant = null) -> void:
	if p_settings_dir is String and not (p_settings_dir as String).is_empty():
		_settings_dir = (p_settings_dir as String).trim_suffix("/")
	else:
		_settings_dir = DEFAULT_SETTINGS_DIR
	reload_all()


func get_settings_dir() -> String:
	return _settings_dir


func reload_all() -> void:
	## Clears cache and reloads all `*.json` manifests in deterministic sorted order.
	var loaded: Dictionary = {}
	var dir: DirAccess = DirAccess.open(_settings_dir)
	if dir != null:
		var filenames: Array[String] = []
		dir.list_dir_begin()
		var fname: String = dir.get_next()
		while not fname.is_empty():
			if not dir.current_is_dir() and fname.ends_with(".json") and not fname.begins_with("."):
				filenames.append(fname)
			fname = dir.get_next()
		dir.list_dir_end()

		filenames.sort()
		for file_name: String in filenames:
			var stem: String = file_name.get_basename()
			var full_path: String = _settings_dir.path_join(file_name)
			var parsed: Variant = _read_json_dict(full_path)
			if parsed is Dictionary:
				loaded[stem] = parsed
	else:
		push_warning("SettingsRegistry: settings directory not accessible: %s" % _settings_dir)

	_cache_mutex.lock()
	_cache = loaded
	_cache_mutex.unlock()


func reload(setting_name: String) -> Dictionary:
	## Evicts a manifest from cache and reloads it from disk.
	_cache_mutex.lock()
	_cache.erase(setting_name)
	_cache_mutex.unlock()
	return get_setting(setting_name)


func get_setting(setting_name: String, p_default: Variant = null) -> Dictionary:
	## Retrieves a cached settings manifest by stem name, loading from disk on cache miss.
	var fallback: Dictionary = (p_default as Dictionary) if p_default is Dictionary else {}

	_cache_mutex.lock()
	if _cache.has(setting_name):
		var cached: Variant = _cache[setting_name]
		_cache_mutex.unlock()
		if cached is Dictionary:
			return cached as Dictionary
		return fallback
	_cache_mutex.unlock()

	var file_path: String = _settings_dir.path_join(setting_name + ".json")
	if not FileAccess.file_exists(file_path):
		return fallback

	var parsed: Variant = _read_json_dict(file_path)
	if parsed is Dictionary:
		var manifest: Dictionary = parsed as Dictionary
		_cache_mutex.lock()
		# Preserve an override if another thread inserted one while we read from disk.
		if not _cache.has(setting_name):
			_cache[setting_name] = manifest
		var result: Dictionary = _cache[setting_name] as Dictionary
		_cache_mutex.unlock()
		return result

	return fallback


func get_setting_copy(setting_name: String, p_default: Variant = null) -> Dictionary:
	## Returns a deep copy of a settings manifest for safe mutation or override preparation.
	return get_setting(setting_name, p_default).duplicate(true)


func has_setting(setting_name: String) -> bool:
	## Returns true if the manifest is cached or exists on disk.
	_cache_mutex.lock()
	var cached: bool = _cache.has(setting_name)
	_cache_mutex.unlock()
	if cached:
		return true
	return FileAccess.file_exists(_settings_dir.path_join(setting_name + ".json"))


func set_override(setting_name: String, data: Dictionary) -> void:
	## Overrides an in-memory settings manifest (deep-copied to isolate caller mutations).
	_cache_mutex.lock()
	_cache[setting_name] = data.duplicate(true)
	_cache_mutex.unlock()


func get_all_manifests() -> Dictionary:
	## Returns a shallow dictionary copy of all cached manifests.
	_cache_mutex.lock()
	var copy: Dictionary = _cache.duplicate(false)
	_cache_mutex.unlock()
	return copy


func get_manifest_names() -> Array[String]:
	## Returns the cached manifest names in deterministic sorted order.
	_cache_mutex.lock()
	var keys: Array = _cache.keys()
	_cache_mutex.unlock()
	var names: Array[String] = []
	for key: Variant in keys:
		names.append(str(key))
	names.sort()
	return names


func get_default_npc_reference() -> Dictionary:
	## Returns the canonical default NPC reference schema manifest.
	return get_setting("default_npc_reference").duplicate(false)


func hydrate_entity_dict(entity_type: String, entity_dict: Dictionary) -> HydrationResult:
	## Generic recursive hydration engine against `default_<entity_type>_reference.json`.
	## Populates omitted or null template fields at any nesting depth and records
	## missing dotted field paths in `missing_template_fields`.
	var manifest_name: String = "default_%s_reference" % entity_type.to_lower()
	var ref: Dictionary = get_setting(manifest_name)
	var hydrated: Dictionary = entity_dict.duplicate(true)
	if ref.is_empty():
		return HydrationResult.new(hydrated, [])

	var missing_fields: Array[String] = []
	var seen_fields: Dictionary = {}
	var existing_missing: Variant = hydrated.get("missing_template_fields", [])
	if existing_missing is Array:
		for item: Variant in existing_missing as Array:
			var field_key: String = str(item)
			if not seen_fields.has(field_key):
				seen_fields[field_key] = true
				missing_fields.append(field_key)

	_hydrate_recursive(hydrated, ref, "", missing_fields, seen_fields)
	hydrated["missing_template_fields"] = missing_fields
	return HydrationResult.new(hydrated, missing_fields)


func hydrate_npc_dict(npc_dict: Dictionary) -> HydrationResult:
	## Hydrates an NPC dictionary against `default_npc_reference.json`.
	return hydrate_entity_dict("npc", npc_dict)


func _hydrate_recursive(
	target: Dictionary,
	template: Dictionary,
	prefix: String,
	missing_fields: Array[String],
	seen_fields: Dictionary
) -> void:
	for key_var: Variant in template.keys():
		var key: String = str(key_var)
		if prefix.is_empty() and key == "missing_template_fields":
			continue
		var full_path: String = key if prefix.is_empty() else "%s.%s" % [prefix, key]
		var template_val: Variant = template[key_var]

		if not target.has(key) or target[key] == null:
			target[key] = _deep_clone_variant(template_val)
			if not seen_fields.has(full_path):
				seen_fields[full_path] = true
				missing_fields.append(full_path)
		elif template_val is Dictionary and target[key] is Dictionary:
			_hydrate_recursive(
				target[key] as Dictionary,
				template_val as Dictionary,
				full_path,
				missing_fields,
				seen_fields
			)


func _deep_clone_variant(value: Variant) -> Variant:
	if value is Dictionary:
		return (value as Dictionary).duplicate(true)
	if value is Array:
		return (value as Array).duplicate(true)
	return value


func _read_json_dict(file_path: String) -> Variant:
	var file: FileAccess = FileAccess.open(file_path, FileAccess.READ)
	if file == null:
		push_warning("SettingsRegistry: failed to open manifest %s (err=%d)" % [file_path, FileAccess.get_open_error()])
		return null
	var content: String = file.get_as_text()
	file.close()

	var parser: JSON = JSON.new()
	var err: Error = parser.parse(content)
	if err != OK:
		push_warning("SettingsRegistry: JSON parse error in %s at line %d: %s" % [file_path, parser.get_error_line(), parser.get_error_message()])
		return null
	if not (parser.data is Dictionary):
		push_warning("SettingsRegistry: manifest %s must have a JSON object root." % file_path)
		return null
	return parser.data
