# ADR-002: 64-Bit Domain Sub-Stream PRNG Isolation & Determinism

* **Status**: Accepted
* **Date**: 2026-11-14
* **Authors**: Simulation Kernel Core Team

## Context
Multi-subsystem agent simulations often suffer from non-deterministic execution order when random numbers are drawn from a shared global PRNG.

## Decision
1. **Domain Sub-Stream Isolation**: All stochastic decisions (volition, tax audits, crime checks, dungeon delves) must draw from sub-streams generated via `context.get_stream(domain_id, entity_id)`.
2. **SHA-256 Seed Derivation**: Seeds for sub-streams are derived via SHA-256 hashing of the master seed and domain keys, ensuring 100% bitwise cross-platform reproducibility.

## Consequences
* Guarantees bitwise exact multi-run determinism for Monte Carlo audits regardless of thread scheduling.

## Godot 4.7.2 Implementation Notes
* Implemented in `res://src/core/seeded_random.gd` (`SeededRandom`), `res://src/core/master_seed_record.gd` (`MasterSeedRecord`), and `res://src/core/prng_desync_watchdog.gd` (`PRNGDesyncWatchdog`).
* Uses `HashingContext.HASH_SHA256`, `Crypto.generate_random_bytes(16)`, `Time`, and `OS.get_process_id()` with zero scene-tree dependencies.
* Corrects the legacy Python 63-bit mask (`0x7FFFFFFFFFFFFFFF`) in `splitmix64_scramble()` to preserve all 64 bits via logical right-shift (`_lshr`) on signed 64-bit GDScript integers.
* Serializes 64-bit `seed`, `_state`, and `nanoseconds` alongside string-encoded values (`seed_str`, `state_str`, `nanoseconds_str`) to prevent 53-bit IEEE-754 double precision loss during Godot `JSON` save/load round-trips.
