# Front-End Integration Guide (Simulation Microkernel v352)

This guide provides front-end developers (building Web UI Dashboards, WebGL/Three.js/Canvas visualizers, React/Vue/Svelte applications, and Unity/Unreal Engine render bridges) with everything needed to connect, control, inspect, and render the social simulation engine in real time.

---

## Table of Contents

1. [Architecture Overview](#1-architecture-overview)
2. [Data Layer & API Interfaces](#2-data-layer--api-interfaces)
3. [Connecting to Live Telemetry & Event Streams](#3-connecting-to-live-telemetry--event-streams)
4. [3D/2D Spatial Rendering & SpatialAdapter Integration](#4-3d2d-spatial-rendering--spatialadapter-integration)
5. [Agent Inspection & Causal Decision Trees](#5-agent-inspection--causal-decision-trees)
6. [State Serialization & Save/Load Workflows](#6-state-serialization--saveload-workflows)
7. [Front-End Component Integration Examples](#7-front-end-component-integration-examples)

---

## 1. Architecture Overview

The simulation kernel (`v352`) operates as a **stage-pipelined, closed-loop microkernel** running in discrete virtual ticks (60 ticks = 1 virtual minute; 3,600 ticks = 1 virtual hour; 86,400 ticks = 1 virtual day).

### Key Concepts for Front-End Engineers

- **Zero-Code Coupling**: All assets, items, occupations, settlement layouts, and rules are defined in declarative JSON files (`data/settings/`, `data/settlements/`, `data/packs/`). The UI should render dynamic entity properties directly from settings registries.
- **Physical Spatial Graph**: Characters do not teleport; they navigate along 3D Vector coordinates (`x`, `y`, `z`) and topological room nodes (`SpatialGraph`).
- **Closed-Loop Currency**: Total gold is strictly conserved. Your UI balance widgets can verify economic stability using the closed-loop audit endpoints (`MacroEconomicTracker`).
- **Explainable Agency**: Front-end inspectors can query *why* an NPC made a specific decision, including evaluated Softmax probabilities, candidate runner-up actions, working memory thoughts, and somatic drive levels.

---

## 2. Data Layer & API Interfaces

The primary bridge for front-end applications is the **`SimulationConnector`** and **`LocalVisualAPI`** facades located in `src/api/local_interface.py`.

### Primary Integration Endpoints

```python
from src.api.local_interface import SimulationConnector, LocalVisualAPI
from src.simulation.engine import SimulationEngine

# Initialize core engine with data directory
engine = SimulationEngine(data_dir="data")
engine.initialize(scenario_filename="oakwood_baseline.json")

# Connect visual API facade
api = LocalVisualAPI(engine)
connector = SimulationConnector(engine)
```

### Core API Methods

| Method | Description | Return Data |
| :--- | :--- | :--- |
| `api.step(ticks=1)` | Advance simulation synchronously by `N` ticks | Status payload with tick count, ISO time, ambient weather |
| `api.fast_forward(ticks=60, max_leap=60)` | Fast-forward adaptive event-scheduled time (HAEST) | Status payload after fast-forward |
| `api.pause()` / `api.resume()` | Control simulation clock state | Status payload |
| `connector.get_citizens_summary()` | Fetch all living & deceased citizen profiles | Array of NPC state objects (wealth, needs, action, location) |
| `connector.get_citizen_detail(npc_id)` | Fetch deep inspection data for an individual NPC | Full NPC state (thoughts, feelings, inventory, biography, drives) |
| `connector.get_agent_decision_tree(npc_id)` | Fetch explainable decision tree for last action | Softmax candidate choices, utilities, winning action, runner-ups |
| `connector.get_spatial_graph()` | Fetch 3D room nodes, connected portals, and 3D bounding bounds | Room adjacency list, 3D vectors, surface friction |
| `connector.get_live_telemetry()` | Fetch macro timeseries (population, treasury gold, Gini index) | Real-time metric time series arrays |

---

## 3. Connecting to Live Telemetry & Event Streams

Front-end applications can subscribe to live simulation events using the **`EventBus`** or the **`LiveTelemetryEngine`**.

### Subscribing to Event Bus Topics

```python
event_bus = engine.context.event_bus

def on_citizen_action(event):
    print(f"NPC {event.payload['npc_id']} performed {event.payload['action']}")

# Register listener for specific domain event topics
event_bus.subscribe("CITIZEN_ACTION_EXECUTED", on_citizen_action)
event_bus.subscribe("CRIME_TRANSGRESSION_DETECTED", on_scandal)
event_bus.subscribe("CIVIC_ELECTION_VICTORY", on_election)
```

---

## 4. 3D/2D Spatial Rendering & SpatialAdapter Integration

For 3D graphics (Three.js, WebGL, Unity, Unreal Engine 5), use the **`SpatialAdapter`** in `src/api/spatial_adapter.py`.

```python
from src.api.spatial_adapter import SpatialAdapter, VisualStreamConfig, VisualStreamMode

config = VisualStreamConfig(
    enabled=True,
    mode=VisualStreamMode.CONTINUOUS_REALTIME,
    frequency_hz=60.0,
    coordinate_system="RIGHT_HANDED_Y_UP",
    unit_scale="METERS"
)

adapter = SpatialAdapter(engine, config)
```

---

## 5. Agent Inspection & Causal Decision Trees

When a user clicks on an NPC in the UI, call `connector.get_agent_decision_tree(npc_id)` to render the **Explainable Decision Panel**.

---

## 6. State Serialization & Save/Load Workflows

The front-end can trigger full state snapshots or restore saved scenarios using the `StateSerializationEngine` in `src/core/state_serialization.py`.
