# VicusVerisimilis — Godot 4.7.2 Port Progress

Tracking the migration of the Microkernel v352 simulation engine from `_python_source/` to statically typed GDScript (`res://src/`) on Godot 4.7.2 stable.

---

## Module Status

| Domain | Module | Python Reference | Godot 4.7.2 Target | Status | Notes |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `configuration` | `SettingsRegistry` | `src/configuration/settings.py` | [settings_registry.gd](file:///Users/zaki/Desktop/Zaki/GodotProject/vicus-verisimilis/src/configuration/settings_registry.gd) | **Ported** | Thread-safe `Mutex`, `get_setting()`, recursive hydration, `HydrationResult` |
| `configuration` | `ContentLoader` / `VirtualTypeRegistries` / `DefensiveDataGuard` | `src/configuration/loader.py` | — | Pending | Audit completed (see findings below) |
| `configuration` | `SchemaValidator` | `src/configuration/validator.py` | — | Pending | Minimal stub in Python |
| `configuration` | `PackHotReloader` | `src/configuration/hot_reload.py` | — | Pending | Audit completed |
| `configuration` | `AssetCacheManager` | `src/configuration/cache.py` | — | Pending | Legacy `pickle` cache must be replaced with Godot-safe format |
| `core` | `MasterSeedRecord` | `src/core/randomness.py` | [master_seed_record.gd](file:///Users/zaki/Desktop/Zaki/GodotProject/vicus-verisimilis/src/core/master_seed_record.gd) | **Ported** | Typed `RefCounted` seed derivation record + JSON-safe 64-bit serialization |
| `core` | `SeededRandom` (SHA-256 + SplitMix64) | `src/core/randomness.py` | [seeded_random.gd](file:///Users/zaki/Desktop/Zaki/GodotProject/vicus-verisimilis/src/core/seeded_random.gd) | **Ported** | Full 64-bit SplitMix64, SHA-256 entropy & sub-stream isolation |
| `core` | `PRNGDesyncWatchdog` | `src/core/randomness.py` | [prng_desync_watchdog.gd](file:///Users/zaki/Desktop/Zaki/GodotProject/vicus-verisimilis/src/core/prng_desync_watchdog.gd) | **Ported** | Thread-safe singleton, `StreamAuditReport`, baseline comparison |
| `core` | `WorldContext`, `SimulationClock`, `EventBus`, `HierarchicalTemporalScheduler`, `StateSerializationEngine`, etc. | `src/core/*.py` | — | Pending | `WorldContext.get_stream()` audited for PRNG integration |

---

## Audit Findings: Legacy Python Bugs & Anti-Pattern Violations

### 1. `src/configuration/`
- **`settings.py` (`SettingsRegistry`)**:
  - **2-Level Hydration Limit (Bug)**: `hydrate_entity_dict()` only recursed 1 level deep (`key.sub_k`), failing to hydrate 3-level nested schemas such as `social_profile.moral_values.*` and `social_profile.reputation_facets.*` in `res://data/settings/default_npc_reference.json`. **Fixed in GDScript** via `_hydrate_recursive()`.
  - **Partial Thread Safety (Bug)**: `_lock` only guarded `get_instance()`; `reload_all()`, `reload()`, `get()`, and `set_override()` raced on `_cache`. **Fixed in GDScript** with `_cache_mutex`.
  - **Unvalidated JSON Root Type (Bug)**: `json.load()` could cache a JSON array/primitive into `_cache` instead of a dictionary. **Fixed in GDScript** (`parsed is Dictionary` check).
  - **Duplicate `missing_template_fields` Risk (Bug)**: Appended without deduplication when re-hydrating. **Fixed in GDScript** via `seen_fields` set.
  - **Godot API Collision (Port Adaptation)**: `Object.get(property: StringName)` is native in Godot `Object`. Renamed to `get_setting()` (and added `get_setting_copy()`).
  - **Typed Return Payload (Anti-Pattern 8)**: Replaced Python tuple return with typed `SettingsRegistry.HydrationResult`.
- **`loader.py`, `hot_reload.py`, `cache.py` (Pending Port Findings)**:
  - **Anti-Pattern 3**: `ContentLoader.load_content()` hardcodes `scenario_filename: str = "oakwood_baseline.json"`.
  - **Anti-Pattern 4**: `if "oakwood" in scenario_filename:` gates pack mounting on a hardcoded scenario substring.
  - **Anti-Pattern 2**: Hardcoded asset category tuples (`("items", "recipes", "objects")`, etc.).
  - **Anti-Pattern 8**: Ad-hoc dictionary returns in `mount_pack_from_dir()` and `PackHotReloader.poll_and_reload()`.
  - **Non-deterministic Pack Iteration**: `packs_dir.iterdir()` is unsorted prior to Kahn's topological sort, making tie-break ordering filesystem-dependent.
  - **Patch-Before-Load Bug**: `patches.json` settings propagation inserts partial patches directly if a manifest is not yet in `SettingsRegistry._cache`.
  - **Non-portable Cache**: `cache.py` uses Python `pickle`.

### 2. `src/core/randomness.py` & PRNG Usage
- **63-Bit Truncation in `splitmix64_scramble()` (Bug)**: Python returned `(x ^ (x >> 31)) & 0x7FFFFFFFFFFFFFFF`, discarding bit 63 and violating the 64-bit uniform entropy guarantee. **Fixed in GDScript** using full 64-bit arithmetic with logical right shifts (`_lshr`).
- **Missing `draw_count` Increment in `gauss()` (Bug)**: `SeededRandom.gauss()` did not increment `self.draw_count`, hiding Gaussian draws from `PRNGDesyncWatchdog`. **Fixed in GDScript**.
- **Incomplete `from_dict()` / `to_dict()` Restoration (Bug)**: Python omitted `draw_count`, `nanoseconds`, and `sha256_hex`, and regenerated wall-clock timestamps on `from_dict()`. Furthermore, Godot `JSON` parses numbers as 53-bit `float`, which truncates 64-bit seeds/states. **Fixed in GDScript** by restoring all fields and encoding `seed_str`, `state_str`, and `nanoseconds_str`.
- **Wall-Clock Contamination on Explicit Seeds (Bug)**: `SeededRandom(seed=...)` populated `MasterSeedRecord` with `datetime.now()` and `time.time_ns()`, making `to_dict()` non-deterministic across runs with identical seeds. **Fixed in GDScript** (`is_entropy_derived = false`, deterministic metadata).
- **Anti-Pattern 3 (Hardcoded Signature Defaults)**: `mode=RandomnessMode.DETERMINISTIC`, `stream_name="default"`, `entity_id=""`, `sequence=0`. **Fixed in GDScript** using `Variant = null` parameters.
- **Anti-Pattern 8 (Ad-hoc Audit Dict)**: `PRNGDesyncWatchdog.audit_stream_draws()` returned an untyped dict and performed no actual desync comparison. **Fixed in GDScript** via `PRNGDesyncWatchdog.StreamAuditReport` and baseline verification methods.
- **Cross-Module Findings for Upcoming Ports**:
  - `WorldContext.get_stream()` (`context.py`) bypasses `SeededRandom.get_derived_stream()`, omits `splitmix64_scramble()`, truncates to 63 bits, and never registers streams in `context.domain_streams` (leaving `PRNGDesyncWatchdog` blind).
  - `data/settings/simulation_config.json` still contains `"seed": 42` (Anti-Pattern 1).

---

## Verification Notes
- Bitwise 64-bit SplitMix64 signed two's-complement math (`_SPLITMIX_C1`, `_SPLITMIX_C2`, `_lshr`) was cross-verified against unsigned 64-bit SplitMix64 in Python.
- Executed standalone headless Godot 4.7.2 test suite [test_layer1_core.gd](file:///Users/zaki/Desktop/Zaki/GodotProject/vicus-verisimilis/tests/test_layer1_core.gd) via `/Users/zaki/Documents/Godot/Godot.app/Contents/MacOS/Godot --headless --path ... --script res://tests/test_layer1_core.gd`: `ALL LAYER 1 TESTS PASSED` (exit code 0, zero compile or runtime errors).
