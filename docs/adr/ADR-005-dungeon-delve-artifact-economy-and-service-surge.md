# ADR-005: Dungeon Delve Artifact Extraction & Stress Service Surge

* **Status**: Accepted
* **Date**: 2026-11-14
* **Authors**: Simulation Kernel Core Team

## Context
A closed-loop settlement requires external material inputs without breaking currency conservation or introducing unbacked gold.

## Decision
1. **Material Extraction**: Adventurers venturing into dungeon catacombs face high physical risk (-35% to -50% energy, +35 to +50 stress) and extract rare artifacts (`dungeon_ancient_relic`, `dungeon_enchanted_gem`, `rare_mithril_ore`) rather than unbacked fiat gold.
2. **Artifact Trade & Service Surge**: Adventurers trade artifacts to local merchants for gold. High dungeon stress drives adventurers to spend their earnings on local services (taverns, intimacy, smithing repairs, spiritual care), circulating wealth throughout the settlement.

## Consequences
* Integrates high-risk exploration into the settlement economy while preserving closed-loop gold invariants.
