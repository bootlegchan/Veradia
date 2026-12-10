# ADR-013: Risk-Adjusted Micro-Credit Interest & Unrest-Driven Council Decrees

## Status
Accepted / Implemented (v352)

## Context
Micro-credit loans previously applied static daily interest rates, while town council legislative sessions voted on municipal decrees without considering active political faction grievances.

## Decision
1. **Risk-Adjusted Credit Pricing**: Peer-to-peer micro-credit interest rates adjust dynamically based on borrower creditworthiness factors:
   $$\text{Interest Rate} = \text{BaseRate} + 0.04(\text{CrimePropensity}) + 0.03(\text{Stress}) + 0.02(\text{WealthStrain}) - \text{TrustDiscount}$$
   Rates scale smoothly between 2.0% and 20.0% daily based on borrower risk and lender trust.
2. **Unrest-Driven Legislative Decrees**: Town council legislative sessions evaluate decree proposals against active political faction grievances ($\text{Grievance} / 100$). High faction unrest sways council votes toward price ceilings, relief mandates, or sumptuary laws.
3. **Peer Jury Trial Deliberation**: Courtroom trials include a 3-citizen neutral peer jury pool sampled from community townspeople. Jury members evaluate defendant honor and affinity, adding citizen jury bias directly to magistrate verdicts.

## Consequences
- Establishes risk-based interest pricing in peer-to-peer lending markets.
- Makes municipal ordinance enactment responsive to real-time political faction grievances and citizen unrest.
