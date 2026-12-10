# ADR-012: Risk-Proportional Night Watch & Private Security Enforcement

## Status
Accepted / Implemented (v352)

## Context
Town watch patrols previously operated on static room schedules regardless of settlement crime rates, while business owners had no mechanism to protect commercial premises against burglary or extortion.

## Decision
1. **Dynamic Night Watch Recruitment**: The town council monitors settlement crime risk based on active illicit job postings, burglaries, and acoustic sound events. When crime risk is high (>=3 illicit postings), the council posts additional **Deputy Night Watch** contracts, increasing nocturnal guard patrols in vice dens and back alleys. When crime is low, guard postings scale down to conserve treasury gold.
2. **Private Security Guard Hiring**: Wealthy citizens or commercial shop proprietors (taverns, bakeries, shops, banks) can hire private security guards (`HIRE_PRIVATE_SECURITY_GUARD`).
3. **Criminal Target Deterrence**: Private security guards accompany the employer or stand watch at commercial premises, applying a -50.0 risk penalty that deters burglars, extorters, and criminals evaluating target rooms.

## Consequences
- Creates an emergent law-enforcement feedback loop where criminal activity naturally triggers guard patrols and private security hiring.
- Restricts burglary and extortion opportunities near guarded premises without hardcoded state triggers.
