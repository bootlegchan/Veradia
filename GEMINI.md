# Project Rules: VicusVerisimilis (Godot 4.7.2 Port of Microkernel v352)

## 1. Engine & Kernel Architecture
- **Target**: Godot 4.7.2 stable using statically typed GDScript.
- **Pure Microkernel**: Keep all simulation logic in pure `RefCounted` classes with zero scene-tree dependencies. Reserve `Node`/`Node3D` strictly for the visual presentation layer.
- **Time & Scheduling**: Preserve discrete tick parity (60 ticks/min, 3,600/hr, 86,400/day) and Hierarchical Asynchronous Event-Scheduled Time (HAEST) for deterministic fast-forwarding over dormant intervals.

## 2. Core Architectural Principles (Enforced Across All Systems)
Full specifications live in `docs/AI_DEVELOPER_MANIFEST.md`, `docs/ANTI_PATTERNS_AND_IMPLEMENTATION_STANDARDS.md`, and `docs/CONTENT_PIPELINE_AND_MODDING_GUIDE.md`. Apply these general principles everywhere:

1. **Zero-Code Coupling**: Never embed domain data, category arrays, string literals, magic numbers, or formula coefficients in code. Load all configurations, schemas, and defaults dynamically from `res://data/settings/*.json` via `SettingsRegistry`.
2. **Dynamic Parameter Resolution**: Avoid literal non-`null` default values in function signatures. Accept `null` for omitted arguments and resolve defaults dynamically from `SettingsRegistry`.
3. **Cryptographic Determinism (ADR-002)**: Never use static seeds or unseeded global RNG. Derive 64-bit master seeds dynamically from multi-source system entropy via SHA-256 and SplitMix64, and derive all domain/entity sub-streams deterministically from that master seed.
4. **Continuous Utility Agency (No FSMs)**: Never control behavior with discrete state machines, hard conditional overrides, or early-exit loops over candidate lists. Evaluate continuous utility across all JSON-registered candidates and sample probabilistically via numerically stable Softmax.
5. **Opportunistic Means-End Volition**: Never lock blocked agents into dead-end failure states. Accumulate unmet desire tension to activate Conventional, Compensatory, and Transgressive pathways governed by continuous moral friction.
6. **Closed-Loop Economic Conservation**: Maintain strict zero-sum currency conservation ($\Delta \text{TotalGold} \equiv 0$). Enforce closed-loop operational expenses (fuel, tool wear, structural maintenance) and two-sided wage elasticity; never create or destroy currency silently.
7. **Topological Spatial Integrity**: Enforce bidirectional portal connections in `SpatialGraph` with guaranteed paths to a public hub. Move entities strictly along valid graph paths in 3D space (`RIGHT_HANDED_Y_UP`, meters) with zero instantaneous teleportation.
8. **Persistent Social Identity**: Deceased entities become inactive for simulation ticks, transit, work, and voting, but remain preserved in living entities' epistemic memories, opinions, genealogies, and histories.
9. **Validated Schemas & Structured Payloads**: Validate settings and packs against schemas at boot, load content packs in Kahn's topological order with RFC 7396 merge patches, and use typed objects or schemas from `storage_and_logs.json` instead of ad-hoc return dictionaries.

## 3. API, Workspace & Living Documentation
- **Contracts**: Preserve `EventBus` domain topics, `StateSerializationEngine` versioning, and explainable decision-tree inspection interfaces defined in `docs/API_SPECIFICATION.md`.
- `docs/`: Active source of truth. Update `docs/` whenever a module is ported to GDScript 4.7.2 or a legacy Python defect is corrected.
- `data/`: Active JSON manifests (`res://data/`).
- `_python_source/`: Untouched Python reference oracle. Only read `_python_source/src/` and `_python_source/tests/` (ignore `_python_source/docs/` and `_python_source/data/` as they are mirrored in root). Never modify `_python_source/`.
