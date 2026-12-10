# API Specification & Telemetry Reference (Microkernel v352)

This document provides a comprehensive technical reference for the **API Layer**, **Event Bus Topics**, **State Serialization Schemas**, and **Spatial Stream Adapter** exposed by the Social Simulation Microkernel (`v352`).

---

## 1. Local Visual API (`LocalVisualAPI`)

Location: `src/api/local_interface.py`

`LocalVisualAPI` is the primary control facade for external runtimes, web servers, or front-end dashboards.

### Endpoints / Methods

#### `step(ticks: Optional[int] = None) -> Dict[str, Any]`
Steps the simulation synchronously for `N` ticks (default = 1).
- **Parameters**: `ticks` (int, default = 1)
- **Returns**: Status dictionary containing current tick, ISO timestamp, virtual hour, season, ambient temperature, and precipitation type.

#### `fast_forward(ticks: Optional[int] = None, max_leap: Optional[int] = None) -> Dict[str, Any]`
Fast-forwards the simulation using Hierarchical Asynchronous Event-Scheduled Time (HAEST). Leaps over dormant intervals while preserving 100% bitwise determinism.
- **Parameters**: `ticks` (int, default = 60), `max_leap` (int, default = 60)
- **Returns**: Status dictionary after fast-forward completion.

#### `pause() -> Dict[str, Any]` / `resume() -> Dict[str, Any]`
Pauses or resumes the simulation clock.

#### `get_simulation_status() -> Dict[str, Any]`
Returns current runtime state.
```json
{
  "tick": 43200,
  "virtual_time_iso": "Year 1, Summer, Day 30, 12:00:00 ISO",
  "hour": 12,
  "season": "SUMMER",
  "ambient_temperature_celsius": 22.5,
  "precipitation": "CLEAR"
}
```

---

## 2. Data Layer Connector (`SimulationConnector`)

Location: `src/api/local_interface.py`

`SimulationConnector` provides direct read-only query interfaces for front-end inspectors and data dashboards.

### Key Methods

#### `get_citizens_summary() -> List[Dict[str, Any]]`
Returns lightweight state summaries for all living and deceased citizens.

#### `get_citizen_detail(npc_id: str) -> Dict[str, Any]`
Returns deep diagnostic state for a specific character, including Big Five personality traits, moral values, PAD mood vector, active conscious thoughts, inventory items, and recent biographical entries.

#### `get_agent_decision_tree(npc_id: str) -> Dict[str, Any]`
Returns an explainable decision breakdown for the character's most recent action, detailing evaluated candidate actions, Softmax utilities, probabilities, and somatic drive levels.

#### `get_spatial_graph() -> Dict[str, Any]`
Returns the physical topological graph, including room nodes, connected portals, surface friction multipliers, and 3D bounding dimensions.

#### `get_settlement_economy_overview() -> Dict[str, Any]`
Returns macro-economic metrics: total gold in circulation, municipal treasury balance, Gini inequality coefficient, commodity stocks, and active loan balances.

---

## 3. Spatial Rendering Adapter (`SpatialAdapter`)

Location: `src/api/spatial_adapter.py`

Translates simulation state into packed 3D Cartesian coordinates (`x`, `y`, `z` in meters), Euler orientation angles (degrees), and velocity vectors for 3D visualizers (Three.js, WebGL, Unity, Unreal Engine 5).

---

## 4. State Serialization Engine (`StateSerializationEngine`)

Location: `src/core/state_serialization.py`

Provides versioned schema migration (Schema Version `2.0.0`) and complete serialization/deserialization of engine state for save/load files.

---

## 5. Event Bus Topics & Payloads

Location: `src/core/events.py`

Components and front-end adapters can subscribe to domain events published to `context.event_bus`:

| Event Topic | Description | Key Payload Fields |
| :--- | :--- | :--- |
| `CITIZEN_ACTION_EXECUTED` | NPC executed an atomic action | `npc_id`, `action`, `location_id`, `tick` |
| `COMMODITY_TRANSACTION` | Commercial buy/sell transaction | `buyer_id`, `seller_id`, `item_def_id`, `price_gold` |
| `PROPERTY_REPAIR_EXECUTED` | Structural building repair | `owner_id`, `artisan_id`, `building_id`, `fee_gold`, `new_integrity` |
| `SCANDAL_WAVE_EMITTED` | Acoustic sound or scandal wave | `origin_room_id`, `category`, `intensity`, `witnesses` |
| `CIVIC_ELECTION_VICTORY` | Democratic election winner sworn in | `office_id`, `winner_id`, `winner_name`, `votes` |
| `MUNICIPAL_DECREE_ENACTED` | Town council ordinance passed | `decree_id`, `name`, `effects`, `expires_tick` |
| `CHARACTER_DEMISE` | Character passed away | `npc_id`, `name`, `cause`, `heir_id`, `location_id` |
