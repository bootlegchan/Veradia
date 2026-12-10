# ADR-003: Continuous Softmax Multinomial Logit Volition & Somatic Goal Inertia

* **Status**: Accepted
* **Date**: 2026-11-14
* **Authors**: Simulation Kernel Core Team

## Context
Rigid finite state machines (FSMs) or hard utility overrides cause agent decision flickering and unnatural state jumps.

## Decision
1. **Zero Hard Overrides**: Drive potentials are computed continuously from homeostatic needs, OCEAN personality traits, environmental shift potentials, debt strain, and attentional mindspace biases.
2. **Softmax Logit Sampling**: Action selection uses Softmax multinomial logit sampling (`temperature = 2.0`).
3. **Somatic-Aware Inertia**: Active drive pursuit awards a `+12.0` inertia bonus to preserve commitment, which automatically dampens during acute biological emergencies (hunger > 80, energy < 20, cold < 5°C).

## Consequences
* Eliminates decision flickering while preserving emergent, probabilistic agent behavior.
