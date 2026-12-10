# ADR-014: Dormant Deceased Citizenship & Legacy Memory Preservation

## Status
Accepted / Implemented (v352)

## Context
When characters passed away, lingering entity ID references in active opinion maps, romance bonds, and faction rosters created stale iteration overhead, while complete entity purging threatened to erase deceased characters from living NPCs' memories.

## Decision
1. **Dormant Active Citizenship**: Deceased NPCs (`current_state = "DECEASED"`, `is_alive = False`) are flagged dormant for active citizenship—excluding them from daily tick deliberation, physical spatial transit, voting, and workplace shifts. Active job claims and civic offices held by the deceased are vacated.
2. **Epistemic Memory Preservation**: All epistemic memory atoms, shared event traces, directional opinions, spousal bonds, and lineage trees involving the deceased remain fully intact in living NPCs' memories.
3. **Sensory Priming & Sleep Reflection**: When living NPCs visit locations associated with the deceased, associative sensory priming retrieves memory traces of the deceased into their working memory spotlight. During sleep consolidation, living characters digest these memories, triggering organic grief, nostalgia, or emotional reflections.
4. **System-Wide Demise Cleanup**: `DemiseEngine.execute_post_demise_system_cleanup` deactivates active claimed jobs, escheat loans, and temporal queues while preserving all memory traces, directional opinion affinities, and heirloom inheritances.

## Consequences
- Eliminates active CPU processing overhead for deceased NPCs while preserving 100% of their historical and emotional presence in the minds of living citizens.
- Supports multi-generational lineage, trade secret inheritance, and organic bereavement kinetics.
