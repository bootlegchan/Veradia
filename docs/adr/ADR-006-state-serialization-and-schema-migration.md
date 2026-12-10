# ADR-006: State Serialization & Schema Migration Infrastructure

* **Status**: Accepted
* **Date**: 2026-11-14
* **Authors**: Simulation Kernel Core Team

## Context
Long-running simulation state must be persisted deterministically and restored across engine schema updates.

## Decision
1. **Full Graph Serialization**: `StateSerializationEngine` serializes simulation clock, random seed, treasury, stocks, settlements, NPCs, factions, decrees, micro-credit loans, lawsuits, romance bonds, opinions, and epistemic traces into versioned JSON files.
2. **Backward-Compatible Schema Migration**: `SchemaMigrationEngine` applies declarative migration specs to convert legacy save schema files (e.g. `v1.0.0` or `v1.2.0`) into `v2.0.0` format upon loading.

## Consequences
* Enables checkpoint saving/loading with 100% bitwise determinism and seamless backward compatibility.
