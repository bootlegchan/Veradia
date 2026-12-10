# ADR-011: Epistemic Route Navigation & Landmark Directions

## Status
Accepted / Implemented (v352)

## Context
Characters commuting across topological room graphs previously auto-calculated shortest paths to unfamiliar locations without epistemic route knowledge.

## Decision
1. **Epistemic Path Knowledge Gaps**: Characters navigating to unknown target locations (`target_room not in known_locations`) cannot compute direct shortest paths. Unreachable or unknown destinations are recorded as memory gaps in `npc.unknown_locations`.
2. **Landmark Routing & Asking Directions**: Unknown destination travel directs characters toward central public landmarks (`room_village_square`). In public spaces, characters execute `ask_directions_from_peer`. The peer imparts spatial directions (`DIRECTIONS_GIVEN`), adding the target route to the seeker's epistemic memory.
3. **In-Transit Moment-to-Moment Volition**: At every transit step along a cached corridor (`_path_cache`), the NPC evaluates perceptual cues and somatic impulses (hunger spike, seeing a shop/friend, spotting a scandal). If a high-priority desire occurs, the character breaks out of transit immediately to act on their choice.

## Consequences
- Restores realistic spatial exploration and social direction-asking interactions.
- Eliminates hardcoded pathing fallbacks or teleports in microkernel logic.
