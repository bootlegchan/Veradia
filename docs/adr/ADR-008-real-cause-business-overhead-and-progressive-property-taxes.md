# ADR-008: Real-Cause Business Overhead & Progressive Property Tax Brackets

## Status
Accepted / Implemented (v352)

## Context
In earlier simulation builds, commercial shop proprietors accumulated net sales revenues without structural business operating costs or progressive capital levies. Over extended multi-month runs, this created runaway capital concentration (Gini inequality drifting above 0.850).

## Decision
1. **Mandatory Commercial Operating Overhead**: Commercial premises pay daily operating costs (1.80g/day) and building structural maintenance fees out of gross sales revenue to masons and carpenters before calculating net profit.
2. **Progressive Property Tax Brackets**: Real estate and commercial holdings are assessed on progressive valuation tiers (1.0% for <=15g, 2.0% for 15g–35g, 3.5% for 35g–80g, and 5.0% for >80g valuation).
3. **Tax vs Benefit Voter Sentiment**: Taxpayers evaluate 30-day taxes paid versus civic benefits received (indigent relief, public works repairs, legal aid, watch protection). Citizens burdened by high taxes without felt public services form political grievances and vote against incumbent municipal candidates in democratic elections.

## Consequences
- Recycles merchant capital closed-loop back into municipal treasuries and day-laborer wages.
- Stabilizes long-term Gini wealth inequality below 0.550 without generating unbacked currency.
- Connects municipal tax policies directly to democratic election ballot decisions.
