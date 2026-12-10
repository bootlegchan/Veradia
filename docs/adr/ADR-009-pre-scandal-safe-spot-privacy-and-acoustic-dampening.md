# ADR-009: Pre-Scandal Safe Spot Privacy & Acoustic Dampening Kinetics

## Status
Accepted / Implemented (v352)

## Context
Intimate encounters and illicit transactions executed in uninsulated public spaces emitted unhindered acoustic sound waves, causing an artificial 83% scandal propagation rate across the settlement.

## Decision
1. **Pre-Action Safe Spot Evaluation**: Before initiating intimate acts or illicit deals, characters evaluate room privacy (`privacy_level >= 70.0`) and third-party witness counts. If public, characters hesitation-decline and commute to an unobserved home bedchamber first.
2. **Acoustic Wave Dampening**: Private bedchambers apply an 85% acoustic sound dampening factor (`privacy_damp = 0.15`) and portal occlusion flags (`door_closed`), containing sound wave propagation to local spaces unless witnessed directly.
3. **Secluded Outdoor Locations**: Expanded room categories (`kinematics.json`) to register secluded outdoor spaces (`meadow`, `orchard`, `hayloft`, `grove`) for clandestine romantic encounters.

## Consequences
- Eliminates hyper-active settlement-wide scandal mills.
- Restricts scandal wave emissions strictly to uninsulated public spaces or direct physical third-party witnesses.
