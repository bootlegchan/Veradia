# AI Developer Manifest & Microkernel Architecture Map (v352)

This document provides a machine-readable, comprehensive guide for AI coding agents, agentic workbenches, and developer tools working on or extending the Social Simulation Kernel.

---

## 🏛️ Core Architectural Principles & Invariants

1. **Zero-Code Coupling**: Core Python logic (`src/`) must contain ZERO game balancing rules, hardcoded lists/tuples, function signature default constants, or item/room string comparisons. All game rules and parameters must be loaded declaratively via `SettingsRegistry` from `data/settings/*.json`.
2. **Master Seed Entropy Derivation**: All PRNG streams originate from a 64-bit Master Seed derived dynamically from microsecond timestamps, nanosecond clocks, PIDs, and hardware entropy via SHA-256 + SplitMix64 scrambling. Sub-streams use SHA-256 jump derivation (`master_seed : domain : entity_id`).
3. **Softmax Multinomial Logit Agency**: Character choices operate strictly on Softmax logit sampling over continuous mathematical gradients $U(a_i)$. Rigid finite state machines (FSMs) or early-exit array short-circuits are strictly forbidden.
4. **Closed-Loop Currency Conservation**: Every gold coin is conserved ($\Delta \text{TotalGold} \equiv \$0.0000\text{g}$) across entity wallets, shop ledgers, municipal treasuries, and parish alms boxes.
5. **Epistemic Memory Gaps & Landmark Navigation**: Unreachable target destinations are recorded as epistemic memory gaps (`npc.unknown_locations`) rather than executing hardcoded pathing fallbacks or teleports. Characters ask peers for directions (`ask_directions_from_peer`) to learn spatial routes into memory.
6. **Dormant Deceased Citizenship**: Deceased NPCs (`current_state = "DECEASED"`) are dormant for active citizenship (daily tick loop, transit, workplace shifts, voting) while 100% of their epistemic memories, directional opinions, romantic history, and trade secrets remain preserved in the minds and lineage of living townspeople.

---

## 📚 Complete Architecture Decision Records (ADRs 001–014)

- **ADR-001**: Architectural Invariants & Closed-Loop Accounting
- **ADR-002**: 64-Bit Substream PRNG Isolation
- **ADR-003**: Softmax Multinomial Logit Agency & Volition
- **ADR-004**: Epistemic & Attentional Memory Compaction
- **ADR-005**: Dungeon Delve Artifact Economy & Service Surge
- **ADR-006**: State Serialization & Versioned Schema Migration
- **ADR-007**: 7-Layer Human Drives & 3-Tier Emotional Kinetics
- **ADR-008**: Real-Cause Business Overhead & Progressive Property Taxes
- **ADR-009**: Pre-Scandal Safe Spot Privacy & Acoustic Dampening
- **ADR-010**: Property Upkeep Investment Rewards & Habitability Scaling
- **ADR-011**: Epistemic Route Navigation & Landmark Directions
- **ADR-012**: Risk-Proportional Night Watch & Private Security
- **ADR-013**: Risk-Adjusted Micro-Credit Interest & Unrest-Driven Decrees
- **ADR-014**: Dormant Deceased Citizenship & Legacy Memory Preservation

---

## 🛠️ Microkernel Subsystem Map (`src/`)

- `src/ai/`: Attentional mindspace (`AttentionalMindspaceEngine`), desire hierarchy (`DesireHierarchyEngine`), means-end volition (`MeansEndVolitionEngine`), drive strategies (`DriveStrategyRegistry`), task preemption (`TaskPreemptionEngine`), utility evaluation (`UtilityEvaluator`).
- `src/api/`: Data layer facade (`LocalVisualAPI`), direct bridge (`SimulationConnector`), machine-readable visual stream adapter (`SpatialAdapter`).
- `src/behaviours/`: Atomic action implementations (`ActionRegistry`) and multi-stage action composer (`ActionComposer`).
- `src/configuration/`: JSON loader (`ContentLoader`), defensive data guard (`DefensiveDataGuard`), settings registry (`SettingsRegistry`), virtual type registries (`VirtualTypeRegistries`).
- `src/core/`: World context (`WorldContext`), simulation clock (`SimulationClock`), spatial graph (`SpatialGraph`), event bus (`EventBus`), random stream generator (`SeededRandom`), temporal scheduler (`HierarchicalTemporalScheduler`).
- `src/diagnostics/`: Live telemetry (`LiveTelemetryEngine`), deep reporter (`DeepSimulationReporter`), pack validator (`PackValidator`), preflight linter (`PreflightLinter`), Monte Carlo harness (`MonteCarloHarness`).
- `src/economy/`: Supply chains (`SupplyChainEngine`), job postings (`DynamicJobPostingEngine`), taxation (`MunicipalTaxEngine`), work shifts (`WorkplaceLaborDemandEngine`), intelligent dining (`IntelligentFoodSelector`).
- `src/entities/`: NPC state (`NPC`), interactive objects (`InteractiveObject`), item definitions/instances (`ItemDefinition`, `ItemInstance`), circadian rhythms (`DynamicDailyRhythmEngine`), occupations (`OccupationRegistry`).
- `src/simulation/`: Master simulation engine (`SimulationEngine`), scenario factory (`ScenarioFactory`).
- `src/society/`: Epistemic memory (`EpistemicEngine`), directional opinions (`DirectionalOpinionEngine`), romance & courtship (`RomanceEngine`), municipal decrees (`MunicipalDecreeEngine`), lawsuits (`CourtroomLawsuitEngine`), micro-credit (`MicroCreditEngine`), political factions (`FactionPoliticalEngine`), civic elections (`CivicElectionEngine`).
- `src/subsystems/`: Pipeline manager (`SubsystemPipelineManager`), subsystem interfaces (`ISimulationSubsystem`).
- `src/world/`: Microclimate (`MicroClimateEngine`), spatial kinematics (`SpatialKinematicsEngine`), thermodynamics (`ThermodynamicsEngine`), ecosystem (`EcosystemEngine`).

---

## 🎮 Godot 4.7.2 GDScript Port Notes (`res://src/`)

- **Configuration (`res://src/configuration/settings_registry.gd`)**: `SettingsRegistry` is ported as a thread-safe `RefCounted` singleton. Use `get_setting(name)` instead of `get(name)` to avoid colliding with Godot's native `Object.get(property: StringName)`. `hydrate_entity_dict()` returns a typed `SettingsRegistry.HydrationResult` and performs full recursive hydration across arbitrarily nested schema dictionaries (fixing the legacy Python 2-level recursion limit).
- **Deterministic PRNG (`res://src/core/seeded_random.gd`, `master_seed_record.gd`, `prng_desync_watchdog.gd`)**: Ported as pure `RefCounted` classes with SHA-256 + full 64-bit SplitMix64 scrambling and progression, fixing legacy Python defects (`splitmix64_scramble` 63-bit truncation, `gauss()` missing `draw_count` increment, incomplete `from_dict()` state restoration, and non-deterministic `MasterSeedRecord` timestamps on explicit seeds). `PRNGDesyncWatchdog.audit_stream_draws()` returns a typed `PRNGDesyncWatchdog.StreamAuditReport`.
