# ADR-004: Bounded Epistemic Working Memory & O(1) Decay Compaction

* **Status**: Accepted
* **Date**: 2026-11-14
* **Authors**: Simulation Kernel Core Team

## Context
Longitudinal multi-month simulation runs degrade in frame rate if agent working memory expands without bounds.

## Decision
1. **Exponential Decay**: Epistemic memory salience decays continuously according to Borchert memory half-life equations (`decay_rate = math.log(2.0) / half_life`).
2. **O(1) Capacity Bounds**: Active working memory is bounded per citizen (max 50 epistemic traces, max 30 information items). Cold memories without permanent emotional anchors (`emotional_relevance >= 1.8`) are evicted from hot RAM into `TieredHistoryBuffer` JSONL disk logs.

## Consequences
* Maintains high simulation throughput (600–1000 Ticks/Sec) across 90-day+ simulation runs while preserving dormant cue-driven associative recall.
