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
