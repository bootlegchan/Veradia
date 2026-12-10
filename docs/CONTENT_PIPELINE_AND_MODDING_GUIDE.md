# Content Creation Pipeline & Architectural Modding Guide (v326)

> **TARGET AUDIENCE**: AI Coding Agents, Systems Engineers, Core Developers, and Content Creators.  
> **STANDARD**: 100% Declarative, Self-Contained Content Packs with Zero Python Code Coupling, Pure Continuous Field Dynamics, and Opportunistic Means-End Volition.  
> **MANDATE**: Strict compliance with `ANTI_PATTERNS_AND_IMPLEMENTATION_STANDARDS.md`. Zero hardcoded seeds, zero literal constant arrays in Python, zero hardcoded parameter defaults, zero string comparisons, and zero early-exit array loops.  
> **ENGINE**: Stage-Pipelined Microkernel Social Simulation Engine with Hierarchical Asynchronous Event-Scheduled Time (HAEST).

---

## 1. Core Operating Principles & Invariants

1. **Zero-Code Coupling Principle**:
   - Never add content (new items, recipes, occupations, buildings, diseases, substances, factions, decrees, recreation games, penal sentences, dilemmas, life goals, or problem-solving paths) by writing hardcoded Python `Enum` values or `if/elif` string branches in engine source files (`src/`).
   - All content additions must be expressed purely through declarative JSON files located in `data/settings/` or modular content packs in `data/packs/<pack_id>/`.
   - Refer to `ANTI_PATTERNS_AND_IMPLEMENTATION_STANDARDS.md` for the explicit breakdown of forbidden implementation mistakes.

2. **Strict Prohibition of Legacy Implementation Anti-Patterns**:
   - **No Hardcoded Seed Fallbacks**: Never hardcode integer seeds (`seed=42`, `1337`, `777`, `999`). All seeds must be generated dynamically from high-precision multi-source entropy payloads (`generate_master_seed_record()`) or loaded from `simulation_config.json`.
   - **No Hardcoded List/Tuple Literals in Python**: Never embed string or numeric constant lists (e.g. `['bedroom', 'loft']`, `['priest', 'clergy']`, `['food_bread', 'iron_tools']`) in `.py` source files. All categories must be defined in `data/settings/*.json` and queried via `SettingsRegistry`.
   - **No Hardcoded Function Parameter Defaults**: Never hardcode literal numbers/strings in Python function signatures (`fee_gold=2.0`, `wealth=50.0`, `ticks=60`). Set parameter defaults to `Optional[T] = None` and resolve dynamically via `SettingsRegistry`.
   - **No Hardcoded String Comparisons**: Never compare against hardcoded string literals (`if quality == "MASTERWORK"`). Compare against dynamically loaded JSON schemas from `SettingsRegistry`.
   - **No Hardcoded Early-Exit Array Loops**: Never iterate over static candidate arrays with early `break` statements (e.g. the Memetic Overton Loop bug). Multi-candidate choices must evaluate continuous utility across ALL registered candidates in `data/settings/*.json` followed by Softmax multinomial logit choice sampling.
   - **No Inlined Formula Multipliers**: Store all math weights, decay rates, caps, and multipliers in `data/settings/*.json`.

3. **Hard Invariant: Absolute Prohibition of Implicit Finite State Machines (FSMs)**:
   - **No Discrete Phase State Enums as Decision Controllers**: Do not use discrete phase enums (e.g. `DailyRhythmPhase`, `CitizenState`) to gate or switch agent utilities. Phase and rhythm classifications exist strictly as *diagnostic/read-only observers*, never as utility override switches.
   - **No Artificial Utility Cliffs or Forced Overrides**: Never inject artificial step-function overrides (e.g. `env_mods["rest"] = +90.0`, `chosen_drive = "rest"`). All actions must be sampled via continuous multinomial logit from smooth utility equations.
   - **Pure Continuous Field Dynamics**: Sleep pressure, vocational alignment, hunger urgency, moral resistance, and social interest must emerge from smooth, continuous mathematical gradients (power laws, S-curves, Borbély Process S & Process C models).
   - **Zero Spatial Teleportation**: When an agent accepts a job posting, shifts tasks, or heads home to rest, they must physically navigate room-by-room along the `SpatialGraph`. Instantaneous room reassignment (`npc.location_id = target_room`) without traversal is strictly prohibited.
   - **Smooth Somatic Urgency over Step Preemptions**: Biological safety imperatives must out-compete scheduled labor via exponential somatic utility curves rather than hardcoded `if hunger >= 85: force_action` interrupt switches.

4. **Opportunistic Means-End Volition (No Hardcoded Roadblocks)**:
   - Humans are opportunistic problem solvers. When a conventional path is blocked (e.g. lacking coin for bakery bread, lacking a private bedchamber for courtship, or lacking certified skill for a job posting), agents **must not trigger an arbitrary failure gate or freeze**.
   - Instead, unmet desire tension accumulates, expanding the agent's attentional horizon and activating alternative pathways across three continuous tiers:
     1. **Conventional**: Approved, standard, lawful actions.
     2. **Compensatory**: Resourceful, adaptive compromises (borrowing from trusted friends, foraging, renting an inn room, self-study).
     3. **Transgressive**: Risky, unapproved, or illicit acts (petty shoplifting, trespassing indoors, black market contracts).
   - Transgressive viability scales smoothly via the **Continuous Moral Elasticity Friction Equation**.

5. **Self-Contained Content Pack Architecture**:
   - Each gameplay expansion, trade guild, district, or seasonal event lives inside its own isolated folder: `data/packs/<pack_id>/`.
   - Packs are self-describing via `pack.json`. Removing a feature from the game is as simple as deleting or disabling (`"enabled": false`) its pack folder.

6. **Topological Dependency Ordering**:
   - Packs declare explicit dependencies in `pack.json` (e.g. `"dependencies": ["base_oakwood"]`).
   - The engine automatically resolves and loads packs in strict topological order using Kahn's algorithm. Circular dependencies and missing dependencies are caught and reported during initialization.

7. **Non-Destructive Overrides (RFC 7396 JSON Merge Patch)**:
   - When modifying existing game content (adjusting item prices, tuning NPC traits, changing building rooms), packs use `patches.json` or `patches/*.json` using the RFC 7396 merge patch standard.
   - Never edit base scenario files directly when creating modular expansions.

8. **Bidirectional Spatial Integrity**:
   - Doorway connections between rooms are automatically linked reciprocally by `SpatialGraph` and `WeightedNodeTopology`.
   - All rooms in a settlement must possess a navigable path to a public circulation hub (Market Plaza / Town Square).

9. **Pre-Flight Validation & Regression Safety**:
   - Every pack must pass the automated referential linter (`python3 lint_content.py --strict`).
   - Every economic pack must pass the balance regression harness, verifying closed-loop wealth conservation and demographic stability.
   - All automated unit and longitudinal simulation tests (`python3 run_tests.py`) must pass with 100% success rate.

---

## 2. Directory Structure of the Declarative Data Manifests

```text
data/
├── items/items.json                    # Global commodity, tool, and consumable definitions
├── npcs/npcs.json                      # Baseline character sheets, personality, and social profiles
├── objects/objects.json                # Interactive affordance objects, workbenches, and beds
├── scenarios/oakwood_baseline.json     # Scenario orchestrator and initial settlement state
├── settlements/oakwood.json            # Architectural layout, buildings, rooms, and portals
├── settings/                           # Global declarative parameter manifests:
│   ├── action_reactions.json           # Dynamic OCC cognitive appraisals and emotional reactions
│   ├── attentional_mindspace.json      # Miller 7±2 thought streams, saliency weights, and profiles
│   ├── attire_styles.json              # Apparel styles, status multipliers, and work efficiencies
│   ├── civic_governance.json           # Taxes, court fees, building exemptions, living costs, action defaults
│   ├── cognitive_architecture.json     # Thought domains, emotion keys, item conditions, somatic symptoms
│   ├── commitments.json                # Bilateral social commitment contracts and breach penalties
│   ├── courtroom_lawsuits_config.json  # Lawsuit categories, evidence thresholds, and fines
│   ├── culinary_economy.json           # Food preparation, vendor margins, and meal tiers
│   ├── culture_and_overton.json        # Overton window thresholds, sermon frequencies, taboo friction
│   ├── decrees.json                    # Town council ordinances, curfews, and public mandates
│   ├── desire_hierarchy.json           # Maslow 5-tier weights, cohabitation, and overcrowding drag
│   ├── dilemmas.json                   # Moral crises, psychological guilt, and confession mechanics
│   ├── drives.json                     # Behavioral drive definitions and utility parameters
│   ├── epistemic_system.json           # Memory half-life, visibility tiers, and priming weights
│   ├── factions.json                   # Political factions, platforms, and voting thresholds
│   ├── fraternal_aid.json              # Mutual aid lodges, dues, alms box, and sickness relief
│   ├── job_posting_rules.json          # Official and illicit labor posting generation rules
│   ├── kinematics.json                 # Movement velocities, congestion drag, room categories
│   ├── life_goals.json                 # Long-term character aspirations and fulfillment milestones
│   ├── means_end_volition.json         # Conventional, compensatory, and transgressive pathways
│   ├── memes.json                      # Declarative ideological memes, trait affinities, nurture shifts
│   ├── occupations.json                # Vocational profiles, schedules, shifts, vocation groups
│   ├── physiology.json                 # Need decay rates, sleep recovery, and feelings homeostasis
│   ├── recipes.json                    # Production recipes, craft stations, and input/output ratios
│   ├── recreation_games.json           # Leisure games, wagering limits, and victory mechanics
│   ├── romance_and_bonds.json          # Romance stages, chemistry, consent, rentals, and privacy
│   ├── simulation_config.json          # Clock defaults, NPC initialization defaults, simulation ticks
│   ├── supply_chains.json              # Commodity recipes, vendor specs, recipe domains, relics
│   └── weather_and_climate.json        # Seasons, solar curves, thermodynamics, and exposure
└── packs/<pack_id>/                    # Modular, self-contained expansions:
    ├── chandler_and_apiary/            # Chandler & Apiary Guild v1.0.0
    ├── apothecary_and_herbalism/        # Apothecary & Herbalist Guild v1.0.0
    └── brewery_and_distillation/       # Brewery & Distillation Guild v1.0.0
```
