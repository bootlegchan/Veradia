# ADR-001: Closed-Loop Currency & Commodity Accounting Invariants

* **Status**: Accepted
* **Date**: 2026-11-14
* **Authors**: Simulation Kernel Core Team

## Context
In complex multi-agent social simulations, unbacked currency minting or un-tracked material creation leads to hyper-inflation, commodity surplus glitches, or ungrounded agent wealth accumulation.

## Decision
1. **Currency Invariant**: The total gold across all living citizens, trade vendors, and the Municipal Treasury must obey strict closed-loop accounting. Gold can only transfer between entities or be injected via legitimate external trade caravans or dungeon artifact sales.
2. **Commodity Accounting**: Physical recipes consume raw inputs from local room containers and deposit output yields into physical stocks. Perishable commodities decay continuously via rate equations (`process_commodity_spoilage`).

## Consequences
* Prevents unbacked currency minting or arbitrary wealth generation.
* Ensures macroeconomic indicators (Gini coefficient, price elasticity) reflect real supply/demand mechanics.
