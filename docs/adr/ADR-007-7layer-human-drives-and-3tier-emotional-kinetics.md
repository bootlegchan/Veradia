# ADR-007: 7-Layer Human Drives Taxonomy & 3-Tier Emotional Kinetics Framework

* **Status**: Accepted (Design Architecture Approved for Future Implementation)
* **Date**: 2026-11-21
* **Authors**: Simulation Kernel Architecture Team

## Context
Complex human decision-making requires modeling biological imperatives, sensory/emotional urges, epistemic curiosity, attachment bonds, socio-political status, existential goals, and self-regulatory trade-offs. Standard state machines or rigid priority overrides create binary state jumps and decision flickering, violating core architectural standards.

## Decision
1. **7-Layer Taxonomy Architecture**: Human motivation is structured across 7 progressive layers:
   - **Layer I (Viscerogenic)**: Respiratory, metabolic, thermal, and excretory homeostatic imperatives.
   - **Layer II (Hedonic Vector)**: Sensory comfort, libidinous impulses, and acute affective states (fear, anger, disgust, grief).
   - **Layer III (Cognitive & Mind)**: Epistemic curiosity, flow-state craft mastery, ludic play, and structural order.
   - **Layer IV (Social Fabric)**: Attachment security, succorance, nurturance, romantic pair-bonding, and social affiliation.
   - **Layer V (Hierarchy Vector)**: Public status, reputation, leadership sovereignty, and territorial defense.
   - **Layer VI (Meaning Horizon)**: Self-actualization life goals, narrative identity, and moral alignment.
   - **Layer VII (Metadrives)**: Hedonic calculus and opportunistic means-end volition across conventional, compensatory, and transgressive tiers.
2. **100% Declarative & Zero-Code Coupling**: All drive curves, traits, decay constants, attractors, and life goals reside exclusively in declarative JSON manifests (`data/packs/human_drives_expansion/`) with zero hardcoded `Enum` or `if/elif` additions in `src/`.
3. **3-Tier Emotional Kinetics Engine**:
   - **Tier 1 (Latent Traits)**: Character sensitivity thresholds (`agreeableness`, `volatility`, `emotional_half_life_ticks`).
   - **Tier 2 (Continuous Impulse & Decay)**: Trigger spikes \\(\Delta E = \text{Severity} \times (1.0 - \text{Agreeableness}) \times \text{Volatility}\\), decaying exponentially \\(E(t+\Delta t) = E_{\text{base}} + (E(t) - E_{\text{base}}) \cdot e^{-\lambda \Delta t}\\).
   - **Tier 3 (Softmax Utility Bias)**: Live emotional intensity continuously biases utility curves within the unified Softmax choice distribution \\(P(a_i) = \frac{\exp(U(a_i)/T)}{\sum_j \exp(U(a_j)/T)}\\), permitting acute biological needs (e.g. exhaustion) to naturally supersede emotional impulses when critical.
4. **Continuous Moral Elasticity**: Transgressive actions incur dynamic moral friction penalties \\(\text{Friction} = w_1 \cdot \text{Conscientiousness} + w_2 \cdot \text{Honor} + w_3 \cdot \text{Piety} - w_4 \cdot \text{Desperation} - w_5 \cdot \text{Rage}\\), maintaining full explainability via `SimulationConnector.get_citizen_decision_explanation()`.

## Consequences
* Enables highly nuanced, non-perpetual, and intensity-calibrated NPC behaviors.
* Preserves bitwise determinism (`ADR-002`), closed-loop accounting (`ADR-001`), and schema-driven modding standards (`RFC 7396`).
