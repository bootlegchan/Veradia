# ADR-010: Property Upkeep Investment Rewards & Habitability Scaling

## Status
Accepted / Implemented (v352)

## Context
Property maintenance previously lacked positive status/stamina rewards, while house dilapidation did not physically impair sleep energy recovery or increase stress.

## Decision
1. **Upkeep Investment Rewards**: Maintaining building structural integrity at >=90% provides a 1.35x sleep energy recovery multiplier, a 1.40x dynamic rental yield boost, and +15.0 pride/status satisfaction to occupants.
2. **Property Tier Escalation for Low-Wealth Households**: When modest dwellings (crofter cottages, pauper lofts) reach >=95% integrity and feature upgrades (`fixture_count >= 2`), their effective valuation escalates (1.75x multiplier), allowing poor households who maintain their homes to own property equivalent in habitability to higher-tier manors.
3. **Dilapidation Penalties**: Dwellings falling below 40% structural integrity inflict a 0.55x sleep recovery penalty (45% energy loss from damp/drafts), +4.5 daily stress, and a 0.25x market valuation drop.

## Consequences
- Incentivizes low-wealth households to invest in homestead maintenance for habitability and economic mobility.
- Creates physical somatic penalties for property neglect without hardcoded finite state machines.
