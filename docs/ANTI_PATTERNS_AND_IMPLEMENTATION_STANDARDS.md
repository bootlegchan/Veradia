# Anti-Patterns & Strict Implementation Standards Guide (v326)

> **TARGET AUDIENCE**: AI Coding Agents, Systems Engineers, Core Developers, and Code Reviewers.  
> **MANDATE**: Strict prohibition of legacy implementation mistakes, hardcoded constants, inline array literals, static seed fallbacks, parameter default coupling, and early-exit array loops.  
> **ENGINE**: Social Simulation Engine (`v326`).

---

## Executive Overview & Architectural Rule Enforcer

This document codifies the **Forbidden Implementation Anti-Patterns** that were identified and eliminated during system refactoring. Every AI coding agent, engineer, and code reviewer **MUST** inspect this document before implementing any solution, feature, or bug fix in the repository.

If an AI agent or developer attempts to implement a feature using any of the forbidden patterns detailed below, the code review auditor and automated linter will flag it as a **CRITICAL RULE VIOLATION**.

---

## 🚫 The 8 Forbidden Implementation Anti-Patterns

```text
===================================================================================================================
                   FORBIDDEN IMPLEMENTATION ANTI-PATTERNS & MANDATED STANDARDS
===================================================================================================================
Anti-Pattern Classification        | Forbidden Code Pattern Example           | Mandated Architectural Standard
-----------------------------------+------------------------------------------+-------------------------------------
1. Hardcoded Seed Fallbacks        | `seed: Optional[int] = 42`               | Generate dynamic 64-bit Master Seed
   & Integer Literals              | `data.get("random_seed", 42)`            | from high-precision multi-source
                                   | `seeds = [42, 1337, 777, 999]`           | entropy payload via SHA-256 &
                                   |                                          | SplitMix64 scrambling; no default 42!
-----------------------------------+------------------------------------------+-------------------------------------
2. Hardcoded List/Tuple            | `['bedroom', 'loft', 'cellar']`           | Zero-Code Coupling! Define all
   Literals in Python              | `['priest', 'clergy', 'monk']`           | location categories, vocation groups,
                                   | `['food_bread', 'iron_tools']`           | and commodities in `data/settings/*.json`
                                   |                                          | & query via `SettingsRegistry`.
-----------------------------------+------------------------------------------+-------------------------------------
3. Hardcoded Function Default      | `def polish(fee_gold: float = 2.0)`      | Set parameter defaults to `None`.
   Parameters                      | `def __init__(wealth: float = 50.0)`     | Resolve defaults dynamically from
                                   | `def fast_forward(ticks: int = 60)`      | `simulation_config.json` or
                                   |                                          | `civic_governance.json` if `None`.
-----------------------------------+------------------------------------------+-------------------------------------
4. Hardcoded String Literal        | `if quality == "MASTERWORK":`            | Query dynamically loaded JSON
   Comparisons                     | `if location == "room_village_square":`  | schemas or use group membership
                                   | `if tier == "REFINED_PATRICIAN":`        | helpers from `SettingsRegistry`.
-----------------------------------+------------------------------------------+-------------------------------------
5. Hardcoded Logic Short-Circuits  | Static `candidate_memes` loop with       | Continuous multi-attribute utility
   & Early-Exit Array Loops        | early `break` statement bypassing        | calculation followed by Softmax
                                   | lower-indexed candidates!                | multinomial logit sampling across ALL
                                   |                                          | candidates in `memes.json`.
-----------------------------------+------------------------------------------+-------------------------------------
6. Hardcoded Formula Multipliers   | `utility = 5.0 + cons * 18.0`            | Store all formula weights, decay
   & Magic Constants               | `satisfaction = (100 - status) * 0.4`    | rates, and multipliers in
                                   | `pay = max(2.5, min(12.0, w * 0.012))`   | `data/settings/*.json` manifests.
-----------------------------------+------------------------------------------+-------------------------------------
7. Asymmetric Unbalanced           | Proprietors hoarding 100% gross          | Real-cause closed-loop overhead:
   Business Accounting             | sales with zero building maintenance     | proprietors pay structural maintenance fees
                                   | fees or operational expense drains.      | to masons/carpenters out of revenue.
-----------------------------------+------------------------------------------+-------------------------------------
8. Hardcoded Dict Literals for     | `{"success": True, "action": "CRAFT"}`   | Adhere to return schemas defined in
   Return Payloads & Schemas       | `{"status": "MARRIED", "loc": "room_a"}` | `data/settings/storage_and_logs.json`
                                   |                                          | or validated dataclass objects.
===================================+==========================================+=====================================
```

---

## 🔍 Detailed Anti-Pattern Specifications & Required Solutions

### 1. Anti-Pattern 1: Hardcoded Seed Fallbacks & Integer Literals (`seed=42`, `1337`, `777`, `999`)

* ❌ **FORBIDDEN PATTERN**:
  ```python
  # DO NOT DO THIS!
  def __init__(self, seed: Optional[int] = 42): ...
  self.random = random or SeededRandom(seed=42)
  actual_seed = getattr(context.random, "seed", 42)
  seed_val = int(data.get("random_seed", 42))
  seeds = [42, 1337, 777, 999]
  ```

* ✅ **MANDATED STANDARD**:
  All master seeds must be derived dynamically using `generate_master_seed_record()`, which captures multi-source high-precision entropy (UTC ISO timestamp with microsecond precision, nanosecond clock `time.time_ns()`, process ID `os.getpid()`, and hardware entropy `os.urandom(16)`), passes the payload through a SHA-256 hash, and applies a non-linear SplitMix64 bitwise scrambler:

  ```python
  def generate_master_seed_record(dt: Optional[datetime.datetime] = None) -> MasterSeedRecord:
      if dt is None:
          dt = datetime.datetime.now(datetime.timezone.utc)
      iso_str = dt.strftime("%Y-%m-%dT%H:%M:%S.%f") + "Z"
      payload_str = f"{iso_str}:{time.time_ns()}:{time.perf_counter_ns()}:{os.getpid()}:{os.urandom(16).hex()}"
      sha256_obj = hashlib.sha256(payload_str.encode("utf-8"))
      raw_seed_int = int.from_bytes(sha256_obj.digest()[:8], "big") & 0xFFFFFFFFFFFFFFFF
      master_seed = splitmix64_scramble(raw_seed_int)
      return MasterSeedRecord(master_seed=master_seed, iso_timestamp=iso_str, nanoseconds=time.time_ns(), sha256_hex=sha256_obj.hexdigest())
  ```
  - Default parameter values for seeds must be `None`. If `None`, call `generate_master_seed()` or query `simulation_config.json`.
  - Sub-seed derivations must use SHA-256 jump derivation: `hashlib.sha256(f"{master_seed}:{domain}:{entity_id}".encode("utf-8"))`.

---

### 2. Anti-Pattern 2: Hardcoded List/Tuple Literals in Python Code

* ❌ **FORBIDDEN PATTERN**:
  ```python
  # DO NOT DO THIS!
  private_rooms = ['bedroom', 'loft', 'cellar', 'den', 'secluded', 'private', 'chamber']
  orator_roles = ['priest', 'clergy', 'monk', 'mayor', 'bard']
  key_commodities = ['food_bread', 'iron_tools', 'furniture', 'flour']
  roles = ['WHOLESALE_PROCESSOR', 'PRIMARY_PRODUCER', 'RETAIL_VENDOR']
  dirty_tags = ['dirty', 'filthy', 'broken', 'ruined', 'contaminated']
  ```

* ✅ **MANDATED STANDARD**:
  **Zero-Code Coupling!** No category arrays or string lists may be hardcoded in `.py` source files. Define all arrays in declarative JSON manifests in `data/settings/` and query them dynamically through `SettingsRegistry`:

  ```python
  from src.configuration.settings import SettingsRegistry

  # Query room categories from kinematics.json
  kin_cfg = SettingsRegistry.get_instance().get("kinematics").get("kinematics", {}).get("room_categories", {})
  priv_rooms = kin_cfg.get("private_rooms", [])

  # Query vocation groups from occupations.json
  voc_groups = SettingsRegistry.get_instance().get("occupations").get("vocation_groups", {})
  clergy_roles = voc_groups.get("clergy_roles", [])

  # Query commodities from supply_chains.json
  sc_categories = SettingsRegistry.get_instance().get("supply_chains").get("supply_chain_categories", {})
  key_commodities = sc_categories.get("key_commodities", [])
  ```

---

### 3. Anti-Pattern 3: Hardcoded Function Default Parameters

* ❌ **FORBIDDEN PATTERN**:
  ```python
  # DO NOT DO THIS!
  def polish_luxury_ornament(..., fee_gold: float = 2.00): ...
  def __init__(..., occupation: str = "Commoner", wealth: float = 50.0, moral_erosion: float = 10.0): ...
  def fast_forward(self, ticks: int = 60, max_leap: int = 60): ...
  def initialize(self, scenario_filename: str = "oakwood_baseline.json"): ...
  ```

* ✅ **MANDATED STANDARD**:
  Set default parameter values in function signatures to `Optional[T] = None`. Inside the function body, if the argument is `None`, resolve the default value dynamically from `SettingsRegistry`:

  ```python
  def polish_luxury_ornament(
      owner: NPC,
      jeweler: NPC,
      item: ItemInstance,
      fee_gold: Optional[float] = None,
      context: Any = None
  ) -> Dict[str, Any]:
      if fee_gold is None:
          from src.configuration.settings import SettingsRegistry
          fee_gold = float(
              SettingsRegistry.get_instance()
              .get("civic_governance")
              .get("action_defaults", {})
              .get("polish_luxury_ornament_fee", 2.0)
          )
      fee = round(max(1.00, float(fee_gold)), 2)
  ```

---

### 4. Anti-Pattern 4: Hardcoded String Literal Comparisons & Constant Conditionals

* ❌ **FORBIDDEN PATTERN**:
  ```python
  # DO NOT DO THIS!
  if quality_tier == "MASTERWORK": ...
  if location == "room_village_square": ...
  if perceived_status == "REFINED_PATRICIAN": ...
  if skill == "farming" or skill == "smithing": ...
  ```

* ✅ **MANDATED STANDARD**:
  Compare against dynamically loaded JSON configuration schemas or use declarative category helpers from `SettingsRegistry`:

  ```python
  voc_groups = SettingsRegistry.get_instance().get("occupations").get("vocation_groups", {})
  if any(skill in voc_groups.get(group, []) for group in ("agrarian_roles", "artisan_trades")):
      # Executed based on declarative JSON schema definitions
  ```

---

### 5. Anti-Pattern 5: Hardcoded Logic Short-Circuits & Early-Exit Array Loops

* ❌ **FORBIDDEN PATTERN**:
  ```python
  # DO NOT DO THIS! (The Overton Loop Bug)
  candidate_memes = ["MEME_MERCANTILE_CAPITALISM", "MEME_POPULIST_EGALITARIANISM", "MEME_ASCETIC_CHASTITY", "MEME_LIBERAL_SEXUALITY"]
  chosen_dyadic = "MEME_MERCANTILE_CAPITALISM"

  for m_id in candidate_memes:
      if cul_eng.is_meme_taboo(m_id):
          if is_private_setting or is_intimate:
              chosen_dyadic = m_id
              break # <--- BUG! Early break exitted as soon as the first item matched, permanently locking lower candidates at 0%!
      else:
          chosen_dyadic = m_id
          break
  ```

* ✅ **MANDATED STANDARD**:
  **Continuous Multi-Attribute Utility & Softmax Choice Sampling!**
  1. Evaluate continuous utility $U(i)$ across ALL items registered in `data/settings/*.json`.
  2. Sample candidates using Softmax multinomial logit probability distribution:
     $$P(a_i) = \frac{\exp(U(a_i) / \tau)}{\sum_j \exp(U(a_j) / \tau)}$$

  ```python
  def select_dyadic_meme_softmax(self, speaker: Any, listener: Any, context: Optional[Any] = None) -> str:
      candidates = list(self.memes.keys()) # Loaded dynamically from memes.json!
      utilities = [self.calculate_meme_utility(speaker, listener, m_id, context) for m_id in candidates]
      
      temp = 10.0
      max_u = max(utilities)
      exp_vals = [math.exp(max(-10.0, min(10.0, (u - max_u) / temp))) for u in utilities]
      sum_exp = sum(exp_vals)
      probs = [e / sum_exp for e in exp_vals]

      rng = context.get_stream("memetic_choice", f"{speaker.id}_{listener.id}")
      roll = rng.random()
      cumul = 0.0
      for m_id, p in zip(candidates, probs):
          cumul += p
          if roll <= cumul:
              return m_id
      return candidates[0]
  ```

---

### 6. Anti-Pattern 6: Hardcoded Mathematical Constants / Coefficients in Formulae

* ❌ **FORBIDDEN PATTERN**:
  ```python
  # DO NOT DO THIS!
  utility = 5.0 + (consensus * 18.0) + (neuroticism * 12.0)
  satisfaction = ((100.0 - status) * 0.40) + (vanity * 35.0)
  pay = max(2.50, min(12.00, 3.00 + (prop_wealth * 0.012)))
  ```

* ✅ **MANDATED STANDARD**:
  Store all formula weights, decay rates, caps, and multipliers in `data/settings/*.json` manifests (`desire_hierarchy.json`, `culture_and_overton.json`, `civic_governance.json`, `physiology.json`) and query them through `SettingsRegistry`.

---

### 7. Anti-Pattern 7: Asymmetric Unbalanced Business Accounting & Static Wages

* ❌ **FORBIDDEN PATTERN**:
  Allowing commercial proprietors (inns, bakeries, farms, mills) to collect 100% gross sales without operational expenses (hearth fuel, tool wear, building structural maintenance) while paying static flat wages ($3.00g).

* ✅ **MANDATED STANDARD**:
  Real-cause closed-loop business accounting—proprietors must pay continuous operational expenses (firewood, blacksmith tool upkeep, mason/carpenter structural repairs) out of gross revenue before calculating profit. Assistant wages must follow two-sided elasticity (reservation wage floor vs employer marginal revenue product ceiling).

---

### 8. Anti-Pattern 8: Hardcoded Dict Literals for Return Payloads & Schemas

* ❌ **FORBIDDEN PATTERN**:
  Constructing large inline dictionary structures with hardcoded string keys throughout event handlers and API returns:
  ```python
  # DO NOT DO THIS!
  return {"success": True, "action": "CRAFT_ITEM", "circle_size": 3}
  ```

* ✅ **MANDATED STANDARD**:
  Dict structures and return schemas must adhere to templates defined in `data/settings/storage_and_logs.json` or validated dataclass objects.

---

## 📋 Code Review Auditor Checklist

Before approving any pull request or code implementation, the Code Reviewer MUST verify:

- [ ] **Zero Hardcoded Integers in Seeds**: No `seed=42`, `1337`, `777`, or `999` fallbacks exist.
- [ ] **Zero Hardcoded List/Tuple Literals**: All room, vocation, commodity, and thought domain lists are queried from `SettingsRegistry`.
- [ ] **Zero Hardcoded Signature Defaults**: Function parameter defaults use `Optional[T] = None` and resolve dynamically via `SettingsRegistry`.
- [ ] **Zero Hardcoded String Literal Comparisons**: Comparisons use schema lookups or `vocation_groups` / `room_categories` helpers.
- [ ] **Zero Early-Exit Array Loops for Decision Choice**: Multi-candidate selections use continuous utility and Softmax multinomial logit choice sampling across all JSON-registered items.
- [ ] **Zero Inline Formula Constants**: Math weights and multipliers are loaded from `data/settings/*.json`.
- [ ] **Closed-Loop Currency Conservation**: Transactions transfer gold strictly between accounts ($\Delta \text{TotalGold} \equiv \$0.0000g$).
